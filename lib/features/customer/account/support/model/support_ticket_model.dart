class SupportTicketMediaModel {
  final int mediaId;
  final String mediaType;
  final String fileUrl;
  final String mimeType;
  final DateTime? createdAt;

  const SupportTicketMediaModel({
    required this.mediaId,
    this.mediaType = '',
    this.fileUrl = '',
    this.mimeType = '',
    this.createdAt,
  });

  factory SupportTicketMediaModel.fromJson(Map<String, dynamic> json) {
    return SupportTicketMediaModel(
      mediaId: (json['media_id'] as num?)?.toInt() ?? 0,
      mediaType: json['media_type']?.toString() ?? '',
      fileUrl: json['file_url']?.toString() ?? '',
      mimeType: json['mime_type']?.toString() ?? '',
      createdAt: _parseDate(json['created_at']),
    );
  }
}

class SupportTicketHistoryModel {
  final int id;
  final String status;
  final String actorRole;
  final String publicNote;
  final DateTime? createdAt;

  const SupportTicketHistoryModel({
    required this.id,
    this.status = '',
    this.actorRole = '',
    this.publicNote = '',
    this.createdAt,
  });

  factory SupportTicketHistoryModel.fromJson(Map<String, dynamic> json) {
    return SupportTicketHistoryModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      status: json['status']?.toString() ?? '',
      actorRole: json['actor_role']?.toString() ?? '',
      publicNote: json['public_note']?.toString() ?? '',
      createdAt: _parseDate(json['created_at']),
    );
  }
}

class SupportTicketModel {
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
  final List<SupportTicketMediaModel> media;
  final List<SupportTicketHistoryModel> history;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? resolvedAt;

  const SupportTicketModel({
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

  factory SupportTicketModel.fromJson(Map<String, dynamic> json) {
    return SupportTicketModel(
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
      media: _parseObjectList(
        json['media'],
      ).map(SupportTicketMediaModel.fromJson).toList(),
      history: _parseObjectList(
        json['history'],
      ).map(SupportTicketHistoryModel.fromJson).toList(),
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
      resolvedAt: _parseDate(json['resolved_at']),
    );
  }
}

DateTime? _parseDate(dynamic value) {
  return value == null ? null : DateTime.tryParse(value.toString())?.toLocal();
}

List<Map<String, dynamic>> _parseObjectList(dynamic value) {
  if (value is! List) return const [];
  return value
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList();
}
