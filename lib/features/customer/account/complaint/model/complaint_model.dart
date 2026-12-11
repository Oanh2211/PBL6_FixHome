class ComplaintMediaModel {
  final int mediaId;
  final String mediaType;
  final String fileUrl;
  final String mimeType;
  final DateTime? createdAt;

  const ComplaintMediaModel({
    required this.mediaId,
    this.mediaType = '',
    this.fileUrl = '',
    this.mimeType = '',
    this.createdAt,
  });

  factory ComplaintMediaModel.fromJson(Map<String, dynamic> json) {
    return ComplaintMediaModel(
      mediaId: (json['media_id'] as num?)?.toInt() ?? 0,
      mediaType: json['media_type']?.toString() ?? '',
      fileUrl: json['file_url']?.toString() ?? '',
      mimeType: json['mime_type']?.toString() ?? '',
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at'].toString())?.toLocal(),
    );
  }
}

class ComplaintHistoryModel {
  final int id;
  final String status;
  final String actorRole;
  final String publicNote;
  final DateTime? createdAt;

  const ComplaintHistoryModel({
    required this.id,
    this.status = '',
    this.actorRole = '',
    this.publicNote = '',
    this.createdAt,
  });

  factory ComplaintHistoryModel.fromJson(Map<String, dynamic> json) {
    return ComplaintHistoryModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      status: json['status']?.toString() ?? '',
      actorRole: json['actor_role']?.toString() ?? '',
      publicNote: json['public_note']?.toString() ?? '',
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at'].toString())?.toLocal(),
    );
  }
}

class ComplaintModel {
  final int id;
  final int orderId;
  final String orderCode;
  final String complaintType;
  final String content;
  final String status;
  final String resolution;
  final List<ComplaintMediaModel> media;
  final List<ComplaintHistoryModel> history;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? resolvedAt;

  const ComplaintModel({
    required this.id,
    required this.orderId,
    this.orderCode = '',
    this.complaintType = '',
    this.content = '',
    this.status = '',
    this.resolution = '',
    this.media = const [],
    this.history = const [],
    this.createdAt,
    this.updatedAt,
    this.resolvedAt,
  });

  factory ComplaintModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(String key) {
      final value = json[key];
      return value == null
          ? null
          : DateTime.tryParse(value.toString())?.toLocal();
    }

    return ComplaintModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      orderId: (json['order_id'] as num?)?.toInt() ?? 0,
      orderCode: json['order_code']?.toString() ?? '',
      complaintType: json['complaint_type']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      resolution: json['resolution']?.toString() ?? '',
      media: (json['media'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ComplaintMediaModel.fromJson)
          .toList(),
      history: (json['history'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ComplaintHistoryModel.fromJson)
          .toList(),
      createdAt: parseDate('created_at'),
      updatedAt: parseDate('updated_at'),
      resolvedAt: parseDate('resolved_at'),
    );
  }
}
