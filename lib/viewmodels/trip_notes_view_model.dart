import 'package:flutter/foundation.dart';
import '../models/trip_note.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

/// MVVM ViewModel managing Firestore CRUD operations for Travel Notes.
class TripNotesViewModel extends ChangeNotifier {
  bool _isBusy = false;
  bool get isBusy => _isBusy;

  String? get currentUid => AuthService.instance.currentUser?.uid;

  Stream<List<TripNote>>? watchNotes() {
    final uid = currentUid;
    if (uid == null) return null;
    return FirestoreService.instance.watchTripNotes(uid);
  }

  Future<void> saveNote({
    TripNote? existing,
    required String countryId,
    required String countryName,
    required String countryEmoji,
    required String title,
    required String noteBody,
  }) async {
    final uid = currentUid;
    if (uid == null) return;

    _isBusy = true;
    notifyListeners();
    try {
      final note = TripNote(
        id: existing?.id ?? 'note_${DateTime.now().millisecondsSinceEpoch}',
        countryId: countryId,
        countryName: countryName,
        countryEmoji: countryEmoji,
        title: title.trim(),
        note: noteBody.trim(),
        createdAt: existing?.createdAt ?? DateTime.now(),
      );

      if (existing == null) {
        await FirestoreService.instance.createTripNote(uid, note);
      } else {
        await FirestoreService.instance.updateTripNote(uid, note);
      }
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<void> deleteNote(String noteId) async {
    final uid = currentUid;
    if (uid == null) return;
    await FirestoreService.instance.deleteTripNote(uid, noteId);
  }
}
