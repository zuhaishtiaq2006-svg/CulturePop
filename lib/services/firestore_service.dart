import 'package:cloud_firestore/cloud_firestore.dart';
import '../data/culture_data.dart';
import '../models/country.dart';
import '../models/country_serializer.dart';
import '../models/postcard.dart';
import '../models/trip_note.dart';

class FirestoreService {
  FirestoreService._();
  static final FirestoreService instance = FirestoreService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _countriesCol =>
      _db.collection('countries');

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  // ============================================================
  // 1. COUNTRIES COLLECTION (Seed, Read & Full CRUD)
  // ============================================================

  /// Seeds any missing or outdated countries from local CultureData into Firestore.
  Future<int> seedCountriesIfNeeded({bool forceOverwrite = false}) async {
    final localCountries = CultureData.getCountries();
    final existingSnap = await _countriesCol.get();
    final existingById = {for (final d in existingSnap.docs) d.id: d.data()};

    final toUpload = forceOverwrite
        ? localCountries
        : localCountries.where((c) {
            final remote = existingById[c.id];
            if (remote == null) return true;
            final rCities = (remote['cities'] as List?)?.length ?? 0;
            final rClothes = (remote['clothes'] as List?)?.length ?? 0;
            final rFoods = (remote['foods'] as List?)?.length ?? 0;
            return rCities < c.cities.length ||
                rClothes < c.clothes.length ||
                rFoods < c.foods.length;
          }).toList();

    if (toUpload.isEmpty) return 0;

    // Firestore batch limit is 500 writes; 25 countries fits easily in one batch.
    final batch = _db.batch();
    for (final country in toUpload) {
      batch.set(
        _countriesCol.doc(country.id),
        CountrySerializer.toMap(country),
        SetOptions(merge: !forceOverwrite),
      );
    }
    await batch.commit();
    return toUpload.length;
  }

  /// Loads all countries from Firestore and overlays the user's saved state.
  /// Falls back cleanly to local seed data if Firestore cannot be reached.
  Future<List<Country>> fetchCountriesWithUserState(String uid) async {
    try {
      await seedCountriesIfNeeded();

      final results = await Future.wait([
        _countriesCol.get(),
        _userDoc(uid).collection('bookmarks').get(),
        _userDoc(uid).collection('stamps').get(),
        _userDoc(uid).collection('favorite_foods').get(),
      ]);

      final countriesSnap = results[0];
      final bookmarksSet = results[1].docs.map((d) => d.id).toSet();
      final stampsSet = results[2].docs.map((d) => d.id).toSet();
      final favFoodsMap = <String, Set<String>>{};

      for (final doc in results[3].docs) {
        final data = doc.data();
        final cid = (data['countryId'] ?? '').toString();
        final foodName = (data['foodName'] ?? '').toString();
        if (cid.isNotEmpty && foodName.isNotEmpty) {
          favFoodsMap.putIfAbsent(cid, () => <String>{}).add(foodName);
        }
      }

      if (countriesSnap.docs.isEmpty) {
        return CultureData.getCountries();
      }

      final loaded = countriesSnap.docs.map((doc) {
        final data = doc.data();
        final cid = (data['id'] ?? doc.id).toString();
        return CountrySerializer.fromMap(
          data,
          isBookmarked: bookmarksSet.contains(cid),
          isStampCollected: stampsSet.contains(cid),
          favoriteFoodNames: favFoodsMap[cid] ?? const {},
        );
      }).toList();

      // Keep canonical display order (existing 10 first, then new 15).
      final order = {
        for (int i = 0; i < CultureData.getCountries().length; i++)
          CultureData.getCountries()[i].id: i,
      };
      loaded.sort((a, b) {
        final ia = order[a.id] ?? 999;
        final ib = order[b.id] ?? 999;
        if (ia != ib) return ia.compareTo(ib);
        return a.name.compareTo(b.name);
      });

      return loaded;
    } catch (_) {
      return CultureData.getCountries();
    }
  }

  Future<void> upsertCountry(Country country) async {
    await _countriesCol
        .doc(country.id)
        .set(CountrySerializer.toMap(country), SetOptions(merge: true));
  }

  Future<void> deleteCountry(String countryId) async {
    await _countriesCol.doc(countryId).delete();
  }

  // ============================================================
  // 2. USER PROFILE
  // ============================================================

  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    final doc = await _userDoc(uid).get();
    return doc.data();
  }

  Future<void> saveThemePreference(String uid, bool isDark) async {
    await _userDoc(uid).set({
      'themeMode': isDark ? 'dark' : 'light',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> saveProfileCustomization(
    String uid, {
    String? avatarEmoji,
    String? bio,
    String? avatarBase64,
    bool clearAvatarPhoto = false,
  }) async {
    final data = <String, dynamic>{
      'avatarEmoji': ?avatarEmoji,
      'bio': ?bio,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (clearAvatarPhoto) {
      data['avatarBase64'] = FieldValue.delete();
    } else if (avatarBase64 != null) {
      data['avatarBase64'] = avatarBase64;
    }
    await _userDoc(uid).set(data, SetOptions(merge: true));
  }

  // ============================================================
  // 3. BOOKMARKS CRUD
  // ============================================================

  Future<void> setBookmark(String uid, String countryId, bool bookmarked) async {
    final ref = _userDoc(uid).collection('bookmarks').doc(countryId);
    if (bookmarked) {
      await ref.set({
        'countryId': countryId,
        'savedAt': FieldValue.serverTimestamp(),
      });
    } else {
      await ref.delete();
    }
  }

  // ============================================================
  // 4. FAVORITE FOODS CRUD
  // ============================================================

  String _foodDocKey(String countryId, String foodName) {
    final safe = foodName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    return '${countryId}_$safe';
  }

  Future<void> setFavoriteFood(
    String uid,
    String countryId,
    String foodName,
    bool isFavorite,
  ) async {
    final ref = _userDoc(uid)
        .collection('favorite_foods')
        .doc(_foodDocKey(countryId, foodName));
    if (isFavorite) {
      await ref.set({
        'countryId': countryId,
        'foodName': foodName,
        'savedAt': FieldValue.serverTimestamp(),
      });
    } else {
      await ref.delete();
    }
  }

  // ============================================================
  // 5. PASSPORT STAMPS & QUIZ SCORES
  // ============================================================

  Future<void> saveStamp(
    String uid,
    String countryId, {
    int? quizScore,
    int? totalQuestions,
  }) async {
    await _userDoc(uid).collection('stamps').doc(countryId).set({
      'countryId': countryId,
      'quizScore': ?quizScore,
      'totalQuestions': ?totalQuestions,
      'earnedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // ============================================================
  // 6. POSTCARDS FULL CRUD
  // ============================================================

  Stream<List<Postcard>> watchPostcards(String uid) {
    return _userDoc(uid)
        .collection('postcards')
        .orderBy('dateIso', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => PostcardSerializer.fromMap(d.id, d.data()))
            .toList());
  }

  Future<List<Postcard>> fetchPostcards(String uid) async {
    final snap = await _userDoc(uid)
        .collection('postcards')
        .orderBy('dateIso', descending: true)
        .get();
    return snap.docs
        .map((d) => PostcardSerializer.fromMap(d.id, d.data()))
        .toList();
  }

  Future<void> createPostcard(String uid, Postcard postcard) async {
    await _userDoc(uid)
        .collection('postcards')
        .doc(postcard.id)
        .set(PostcardSerializer.toMap(postcard));
  }

  Future<void> updatePostcard(
    String uid,
    String postcardId, {
    required String message,
    String? stickerIcon,
    String? recipient,
  }) async {
    await _userDoc(uid).collection('postcards').doc(postcardId).update({
      'message': message,
      'stickerIcon': ?stickerIcon,
      'recipient': ?recipient,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deletePostcard(String uid, String postcardId) async {
    await _userDoc(uid).collection('postcards').doc(postcardId).delete();
  }

  // ============================================================
  // 7. TRIP NOTES FULL CRUD
  // ============================================================

  Stream<List<TripNote>> watchTripNotes(String uid) {
    return _userDoc(uid)
        .collection('trip_notes')
        .orderBy('createdAtIso', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => TripNote.fromMap(d.id, d.data()))
            .toList());
  }

  Future<void> createTripNote(String uid, TripNote note) async {
    await _userDoc(uid)
        .collection('trip_notes')
        .doc(note.id)
        .set(note.toMap());
  }

  Future<void> updateTripNote(String uid, TripNote note) async {
    await _userDoc(uid).collection('trip_notes').doc(note.id).update({
      'title': note.title,
      'note': note.note,
      'countryId': note.countryId,
      'countryName': note.countryName,
      'countryEmoji': note.countryEmoji,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteTripNote(String uid, String noteId) async {
    await _userDoc(uid).collection('trip_notes').doc(noteId).delete();
  }

  // ============================================================
  // 8. TRIP PLANNER CHECKLIST PERSISTENCE
  // ============================================================

  Future<Set<String>> loadChecklist(String uid, String countryId) async {
    final doc = await _userDoc(uid).collection('itinerary').doc(countryId).get();
    final data = doc.data();
    if (data == null) return <String>{};
    final items = data['completedItems'];
    if (items is List) {
      return items.map((e) => e.toString()).toSet();
    }
    return <String>{};
  }

  Future<void> saveChecklist(
    String uid,
    String countryId,
    Set<String> completedItems,
  ) async {
    await _userDoc(uid).collection('itinerary').doc(countryId).set({
      'countryId': countryId,
      'completedItems': completedItems.toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
