import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../data/culture_data.dart';
import '../models/country.dart';
import '../models/passport_stamp.dart';
import '../models/postcard.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

/// Root MVVM ViewModel managing shared app state:
/// countries, passport stamps, badges, postcards CRUD, bookmarks & user profile.
class AppViewModel extends ChangeNotifier {
  int _currentIndex = 0;
  List<Country> _countries = CultureData.getCountries();
  List<ExplorerBadge> _badges = CultureData.getInitialBadges();
  List<Postcard> _postcards = CultureData.getInitialPostcards();
  StreamSubscription<List<Postcard>>? _postcardsSub;
  bool _isSyncing = false;
  bool _initializedForUid = false;
  String? _activeUid;

  String _avatarEmoji = '🧭';
  Uint8List? _avatarBytes;
  String _bio = 'Collecting stories, not miles ✦';

  int get currentIndex => _currentIndex;
  List<Country> get countries => _countries;
  List<ExplorerBadge> get badges => _badges;
  List<Postcard> get postcards => _postcards;
  bool get isSyncing => _isSyncing;
  String get avatarEmoji => _avatarEmoji;
  Uint8List? get avatarBytes => _avatarBytes;
  String get bio => _bio;

  void ensureInitialized() {
    final uid = AuthService.instance.currentUser?.uid;
    if (_initializedForUid && _activeUid == uid) return;
    _initializedForUid = true;
    _activeUid = uid;
    _countries = CultureData.getCountries();
    _badges = CultureData.getInitialBadges();
    _postcards = CultureData.getInitialPostcards();
    _listenPostcards();
    loadFromFirestore();
  }

  void switchTab(int index) {
    if (_currentIndex == index) return;
    _currentIndex = index;
    notifyListeners();
  }

  void _listenPostcards() {
    final uid = AuthService.instance.currentUser?.uid;
    if (uid == null) return;
    _postcardsSub?.cancel();
    _postcardsSub = FirestoreService.instance.watchPostcards(uid).listen(
      (cards) {
        _postcards = cards;
        _refreshBadges();
        notifyListeners();
      },
      onError: (_) {},
    );
  }

  Future<void> loadFromFirestore() async {
    final uid = AuthService.instance.currentUser?.uid;
    if (uid == null) return;

    _isSyncing = true;
    notifyListeners();
    try {
      final loadedCountries =
          await FirestoreService.instance.fetchCountriesWithUserState(uid);
      final loadedPostcards =
          await FirestoreService.instance.fetchPostcards(uid);
      final profile = await FirestoreService.instance.getUserProfile(uid);

      Uint8List? decodedAvatar;
      final rawB64 = profile?['avatarBase64']?.toString();
      if (rawB64 != null && rawB64.isNotEmpty) {
        try {
          decodedAvatar = base64Decode(rawB64);
        } catch (_) {}
      }
      final savedEmoji = profile?['avatarEmoji']?.toString();
      final savedBio = profile?['bio']?.toString();

      _countries = loadedCountries;
      if (loadedPostcards.isNotEmpty) {
        _postcards = loadedPostcards;
      }
      if (savedEmoji != null && savedEmoji.isNotEmpty) {
        _avatarEmoji = savedEmoji;
      }
      if (savedBio != null && savedBio.isNotEmpty) {
        _bio = savedBio;
      }
      _avatarBytes = decodedAvatar;
      _refreshBadges();
    } catch (_) {
      // Keep local seed fallback visible when offline.
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  void _refreshBadges() {
    final stamps = _countries.where((c) => c.isStampCollected).length;
    final favFoods = _countries.fold<int>(
      0,
      (sum, c) => sum + c.foods.where((f) => f.isFavorite).length,
    );
    const asiaIds = {
      'japan', 'korea', 'china', 'thailand', 'india', 'vietnam', 'indonesia', 'pakistan',
    };
    const europeIds = {
      'italy', 'france', 'spain', 'greece', 'uk', 'germany', 'switzerland', 'portugal',
    };

    final asiaCount = _countries
        .where((c) => asiaIds.contains(c.id) && c.isStampCollected)
        .length;
    final europeCount = _countries
        .where((c) => europeIds.contains(c.id) && c.isStampCollected)
        .length;

    for (final b in _badges) {
      if (b.id == 'b1') b.isUnlocked = stamps >= 1;
      if (b.id == 'b2') b.isUnlocked = asiaCount >= 3;
      if (b.id == 'b3') b.isUnlocked = europeCount >= 3;
      if (b.id == 'b4') b.isUnlocked = stamps >= 5;
      if (b.id == 'b5') b.isUnlocked = favFoods >= 5;
      if (b.id == 'b6') b.isUnlocked = _postcards.isNotEmpty;
    }
  }

  Future<void> toggleBookmark(Country country) async {
    final nextValue = !country.isBookmarked;
    country.isBookmarked = nextValue;
    notifyListeners();

    final uid = AuthService.instance.currentUser?.uid;
    if (uid != null) {
      await FirestoreService.instance.setBookmark(uid, country.id, nextValue);
    }
  }

  Future<void> toggleFoodFavorite(Country country, FoodItem food) async {
    final nextValue = !food.isFavorite;
    food.isFavorite = nextValue;
    _refreshBadges();
    notifyListeners();

    final uid = AuthService.instance.currentUser?.uid;
    if (uid != null) {
      await FirestoreService.instance
          .setFavoriteFood(uid, country.id, food.name, nextValue);
    }
  }

  Future<void> addPostcard(Postcard postcard) async {
    _postcards.insert(0, postcard);
    _refreshBadges();
    notifyListeners();

    final uid = AuthService.instance.currentUser?.uid;
    if (uid != null) {
      await FirestoreService.instance.createPostcard(uid, postcard);
    }
  }

  Future<void> updatePostcard(
    Postcard postcard, {
    required String newMessage,
    String? newSticker,
    String? newRecipient,
  }) async {
    final updated = postcard.copyWith(
      message: newMessage,
      stickerIcon: newSticker,
      recipient: newRecipient,
    );
    final idx = _postcards.indexWhere((p) => p.id == postcard.id);
    if (idx != -1) _postcards[idx] = updated;
    notifyListeners();

    final uid = AuthService.instance.currentUser?.uid;
    if (uid != null) {
      await FirestoreService.instance.updatePostcard(
        uid,
        postcard.id,
        message: newMessage,
        stickerIcon: newSticker,
        recipient: newRecipient,
      );
    }
  }

  Future<void> deletePostcard(String postcardId) async {
    _postcards.removeWhere((p) => p.id == postcardId);
    _refreshBadges();
    notifyListeners();

    final uid = AuthService.instance.currentUser?.uid;
    if (uid != null) {
      await FirestoreService.instance.deletePostcard(uid, postcardId);
    }
  }

  Future<void> unlockPassportStamp(String countryId) async {
    for (final c in _countries) {
      if (c.id == countryId) {
        c.isStampCollected = true;
      }
    }
    _refreshBadges();
    notifyListeners();

    final uid = AuthService.instance.currentUser?.uid;
    if (uid != null) {
      await FirestoreService.instance.saveStamp(uid, countryId);
    }
  }

  void updateProfileAvatar(String avatarEmoji, Uint8List? avatarBytes) {
    _avatarEmoji = avatarEmoji;
    _avatarBytes = avatarBytes;
    notifyListeners();
  }

  @override
  void dispose() {
    _postcardsSub?.cancel();
    super.dispose();
  }
}
