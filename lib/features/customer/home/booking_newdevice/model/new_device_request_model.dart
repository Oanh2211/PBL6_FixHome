class NewDeviceRequestModel {
  static const String statusPending = 'PENDING';
  static const String statusApproved = 'APPROVED';
  static const String statusRejected = 'REJECTED';

  final int id;
  final int categoryId;
  final String deviceName;
  final String issueDescription;
  final List<int> mediaIds;
  final String requestedTimeType;
  final DateTime? scheduledAt;
  final String? wardCode;
  final String address;
  final double? latitude;
  final double? longitude;
  final String? contactName;
  final String? contactPhone;
  final String? customerNote;
  final String status;
  final int? approvedDeviceTypeId;
  final int? orderId;
  final String? rejectionReason;
  final DateTime? reviewedAt;
  final DateTime? createdAt;

  const NewDeviceRequestModel({
    required this.id,
    required this.categoryId,
    required this.deviceName,
    required this.issueDescription,
    this.mediaIds = const [],
    required this.requestedTimeType,
    this.scheduledAt,
    this.wardCode,
    required this.address,
    this.latitude,
    this.longitude,
    this.contactName,
    this.contactPhone,
    this.customerNote,
    required this.status,
    this.approvedDeviceTypeId,
    this.orderId,
    this.rejectionReason,
    this.reviewedAt,
    this.createdAt,
  });

  factory NewDeviceRequestModel.fromJson(Map<String, dynamic> json) {
    return NewDeviceRequestModel(
      id: _asInt(json['id']) ?? 0,
      categoryId: _asInt(json['category_id']) ?? 0,
      deviceName: json['device_name']?.toString() ?? '',
      issueDescription: json['issue_description']?.toString() ?? '',
      mediaIds: (json['media_ids'] as List<dynamic>? ?? const [])
          .map(_asInt)
          .whereType<int>()
          .toList(),
      requestedTimeType: json['requested_time_type']?.toString() ?? 'NOW',
      scheduledAt: _asDateTime(json['scheduled_at']),
      wardCode: json['ward_code']?.toString(),
      address: json['address']?.toString() ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      contactName: json['contact_name']?.toString(),
      contactPhone: json['contact_phone']?.toString(),
      customerNote: json['customer_note']?.toString(),
      status: normalizeStatus(json['status']),
      approvedDeviceTypeId: _asInt(json['approved_device_type_id']),
      orderId: _asInt(json['order_id']),
      rejectionReason: json['rejection_reason']?.toString(),
      reviewedAt: _asDateTime(json['reviewed_at']),
      createdAt: _asDateTime(json['created_at']),
    );
  }

  bool get isPending => normalizeStatus(status) == statusPending;
  bool get isApproved => normalizeStatus(status) == statusApproved;
  bool get isRejected => normalizeStatus(status) == statusRejected;

  static String normalizeStatus(dynamic value) {
    final status = value?.toString().trim().toUpperCase();
    if (status == statusApproved) return statusApproved;
    if (status == statusRejected) return statusRejected;
    return statusPending;
  }

  static int? _asInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  static DateTime? _asDateTime(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}
