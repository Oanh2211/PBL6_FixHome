class TechnicianSupportTicketMedia {
  final int mediaId;
  final String mediaType;
  final String fileUrl;
  final String mimeType;
  final DateTime? createdAt;

  const TechnicianSupportTicketMedia({
    required this.mediaId,
    this.mediaType = '',
    this.fileUrl = '',
    this.mimeType = '',
    this.createdAt,
  });

  factory TechnicianSupportTicketMedia.fromJson(Map<String, dynamic> json) {
    return TechnicianSupportTicketMedia(
      mediaId: (json['media_id'] as num?)?.toInt() ?? 0,
      mediaType: json['media_type']?.toString() ?? '',
      fileUrl: json['file_url']?.toString() ?? '',
      mimeType: json['mime_type']?.toString() ?? '',
      createdAt: _parseDate(json['created_at']),
    );
  }
}

class TechnicianSupportTicketHistory {
  final int id;
  final String status;
  final String actorRole;
  final String publicNote;
  final DateTime? createdAt;

  const TechnicianSupportTicketHistory({
    required this.id,
    this.status = '',
    this.actorRole = '',
    this.publicNote = '',
    this.createdAt,
  });

  factory TechnicianSupportTicketHistory.fromJson(Map<String, dynamic> json) {
    return TechnicianSupportTicketHistory(
      id: (json['id'] as num?)?.toInt() ?? 0,
      status: json['status']?.toString() ?? '',
      actorRole: json['actor_role']?.toString() ?? '',
      publicNote: json['public_note']?.toString() ?? '',
      createdAt: _parseDate(json['created_at']),
    );
  }
}

class TechnicianSupportTicketModel {
  final int id;
  final String ticketCode;
  final String requesterRole;
  final String requestType;
  final String category;
  final String subject;
  final String content;
  final int? orderId;
  final String orderCode;
  final String status;
  final String resolution;
  final List<TechnicianSupportTicketMedia> media;
  final List<TechnicianSupportTicketHistory> history;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? resolvedAt;

  const TechnicianSupportTicketModel({
    required this.id,
    this.ticketCode = '',
    this.requesterRole = '',
    this.requestType = '',
    this.category = '',
    this.subject = '',
    this.content = '',
    this.orderId,
    this.orderCode = '',
    this.status = '',
    this.resolution = '',
    this.media = const [],
    this.history = const [],
    this.createdAt,
    this.updatedAt,
    this.resolvedAt,
  });

  factory TechnicianSupportTicketModel.fromJson(Map<String, dynamic> json) {
    return TechnicianSupportTicketModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      ticketCode: json['ticket_code']?.toString() ?? '',
      requesterRole: json['requester_role']?.toString() ?? '',
      requestType: json['request_type']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      subject: json['subject']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      orderId: (json['order_id'] as num?)?.toInt(),
      orderCode: json['order_code']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      resolution: json['resolution']?.toString() ?? '',
      media: _parseList(json['media'], TechnicianSupportTicketMedia.fromJson),
      history: _parseList(
        json['history'],
        TechnicianSupportTicketHistory.fromJson,
      ),
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
      resolvedAt: _parseDate(json['resolved_at']),
    );
  }
}

DateTime? _parseDate(dynamic value) {
  return value == null ? null : DateTime.tryParse(value.toString())?.toLocal();
}

List<T> _parseList<T>(
  dynamic value,
  T Function(Map<String, dynamic>) fromJson,
) {
  if (value == null) return const [];
  if (value is! List) {
    throw const FormatException('Expected a list in support ticket response');
  }
  return value.map((item) {
    if (item is! Map) {
      throw const FormatException('Invalid item in support ticket response');
    }
    return fromJson(Map<String, dynamic>.from(item));
  }).toList();
}
