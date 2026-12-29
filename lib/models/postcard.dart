class Postcard {
  final String id;
  final String countryName;
  final String countryEmoji;
  final String imageUrl;
  final String stampTitle;
  final String stickerIcon;
  final String message;
  final String sender;
  final String recipient;
  final int filterIndex;
  final int frameStyle;
  final DateTime date;

  const Postcard({
    required this.id,
    required this.countryName,
    required this.countryEmoji,
    required this.imageUrl,
    required this.stampTitle,
    required this.stickerIcon,
    required this.message,
    required this.sender,
    this.recipient = '',
    this.filterIndex = 0,
    this.frameStyle = 0,
    required this.date,
  });

  Postcard copyWith({
    String? stampTitle,
    String? stickerIcon,
    String? message,
    String? sender,
    String? recipient,
    int? filterIndex,
    int? frameStyle,
  }) {
    return Postcard(
      id: id,
      countryName: countryName,
      countryEmoji: countryEmoji,
      imageUrl: imageUrl,
      stampTitle: stampTitle ?? this.stampTitle,
      stickerIcon: stickerIcon ?? this.stickerIcon,
      message: message ?? this.message,
      sender: sender ?? this.sender,
      recipient: recipient ?? this.recipient,
      filterIndex: filterIndex ?? this.filterIndex,
      frameStyle: frameStyle ?? this.frameStyle,
      date: date,
    );
  }
}
