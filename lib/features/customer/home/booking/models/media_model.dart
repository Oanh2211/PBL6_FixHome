class MediaModel {
  final int id;
  final String mediaType;
  final String fileUrl;
  final String mimeType;
  final int fileSizeBytes;
  final double durationSeconds;

  const MediaModel({
    required this.id,
    required this.mediaType,
    required this.fileUrl,
    required this.mimeType,
    required this.fileSizeBytes,
    this.durationSeconds = 0,
  });

  factory MediaModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['media_id'] ?? json['id'];
    final mediaId = rawId is num
        ? rawId.toInt()
        : int.tryParse(rawId?.toString() ?? '');
    if (mediaId == null || mediaId <= 0) {
      throw const FormatException('Invalid media_id in media response');
    }

    return MediaModel(
      id: mediaId,
      mediaType: json['media_type'] ?? '',
      fileUrl: json['file_url'] ?? '',
      mimeType: json['mime_type'] ?? '',
      fileSizeBytes: (json['file_size_bytes'] as num?)?.toInt() ?? 0,
      durationSeconds: (json['duration_seconds'] as num?)?.toDouble() ?? 0,
    );
  }
}
