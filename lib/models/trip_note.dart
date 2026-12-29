class TripNote {
  final String id;
  final String countryId;
  final String countryName;
  final String countryEmoji;
  final String title;
  final String note;
  final DateTime createdAt;

  const TripNote({
    required this.id,
    required this.countryId,
    required this.countryName,
    required this.countryEmoji,
    required this.title,
    required this.note,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'countryId': countryId,
      'countryName': countryName,
      'countryEmoji': countryEmoji,
      'title': title,
      'note': note,
      'createdAtIso': createdAt.toIso8601String(),
    };
  }

  factory TripNote.fromMap(String docId, Map<String, dynamic> map) {
    return TripNote(
      id: (map['id'] ?? docId).toString(),
      countryId: (map['countryId'] ?? '').toString(),
      countryName: (map['countryName'] ?? '').toString(),
      countryEmoji: (map['countryEmoji'] ?? '🌍').toString(),
      title: (map['title'] ?? '').toString(),
      note: (map['note'] ?? '').toString(),
      createdAt: DateTime.tryParse((map['createdAtIso'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}
