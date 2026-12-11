class WarrantyMediaModel {
  final int mediaId;
  final String mediaType;
  final String fileUrl;
  final String mimeType;
  final int fileSizeBytes;
  final double? durationSeconds;
  final DateTime? createdAt;

  const WarrantyMediaModel({
    required this.mediaId,
    required this.mediaType,
    required this.fileUrl,
    required this.mimeType,
    required this.fileSizeBytes,
    this.durationSeconds,
    this.createdAt,
  });

  factory WarrantyMediaModel.fromJson(Map<String, dynamic> json) {
    return WarrantyMediaModel(
      mediaId: (json['media_id'] as num?)?.toInt() ?? 0,
      mediaType: (json['media_type'] ?? '').toString(),
      fileUrl: (json['file_url'] ?? '').toString(),
      mimeType: (json['mime_type'] ?? '').toString(),
      fileSizeBytes: (json['file_size_bytes'] as num?)?.toInt() ?? 0,
      durationSeconds: (json['duration_seconds'] as num?)?.toDouble(),
      createdAt: _parseDate(json['created_at']),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    final raw = value.toString();
    if (raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }
}

class WarrantyCustomerModel {
  final String displayName;
  final String phone;

  const WarrantyCustomerModel({
    required this.displayName,
    required this.phone,
  });

  factory WarrantyCustomerModel.fromJson(Map<String, dynamic> json) {
    return WarrantyCustomerModel(
      displayName: (json['display_name'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
    );
  }
}

class WarrantyAddressModel {
  final String address;
  final String wardCode;

  const WarrantyAddressModel({
    required this.address,
    required this.wardCode,
  });

  factory WarrantyAddressModel.fromJson(Map<String, dynamic> json) {
    return WarrantyAddressModel(
      address: (json['address'] ?? '').toString(),
      wardCode: (json['ward_code'] ?? '').toString(),
    );
  }
}

class WarrantyDeviceModel {
  final int categoryId;
  final String categoryName;
  final int deviceTypeId;
  final String deviceTypeName;

  const WarrantyDeviceModel({
    required this.categoryId,
    required this.categoryName,
    required this.deviceTypeId,
    required this.deviceTypeName,
  });

  factory WarrantyDeviceModel.fromJson(Map<String, dynamic> json) {
    return WarrantyDeviceModel(
      categoryId: (json['category_id'] as num?)?.toInt() ?? 0,
      categoryName: (json['category_name'] ?? '').toString(),
      deviceTypeId: (json['device_type_id'] as num?)?.toInt() ?? 0,
      deviceTypeName: (json['device_type_name'] ?? '').toString(),
    );
  }
}

class WarrantyOrderSnapshotModel {
  final int orderId;
  final String orderCode;
  final String status;
  final DateTime? completedAt;
  final DateTime? warrantyStartAt;
  final DateTime? warrantyEndAt;

  const WarrantyOrderSnapshotModel({
    required this.orderId,
    required this.orderCode,
    required this.status,
    this.completedAt,
    this.warrantyStartAt,
    this.warrantyEndAt,
  });

  factory WarrantyOrderSnapshotModel.fromJson(Map<String, dynamic> json) {
    return WarrantyOrderSnapshotModel(
      orderId: (json['order_id'] as num?)?.toInt() ?? 0,
      orderCode: (json['order_code'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      completedAt: WarrantyMediaModel._parseDate(json['completed_at']),
      warrantyStartAt: WarrantyMediaModel._parseDate(json['warranty_start_at']),
      warrantyEndAt: WarrantyMediaModel._parseDate(json['warranty_end_at']),
    );
  }
}

class WarrantyAssignmentHistoryModel {
  final int id;
  final int technicianId;
  final String assignmentType;
  final String action;
  final int actorAccountId;
  final String actorRole;
  final String reason;
  final DateTime? createdAt;

  const WarrantyAssignmentHistoryModel({
    required this.id,
    required this.technicianId,
    required this.assignmentType,
    required this.action,
    required this.actorAccountId,
    required this.actorRole,
    required this.reason,
    this.createdAt,
  });

  factory WarrantyAssignmentHistoryModel.fromJson(Map<String, dynamic> json) {
    return WarrantyAssignmentHistoryModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      technicianId: (json['technician_id'] as num?)?.toInt() ?? 0,
      assignmentType: (json['assignment_type'] ?? '').toString(),
      action: (json['action'] ?? '').toString(),
      actorAccountId: (json['actor_account_id'] as num?)?.toInt() ?? 0,
      actorRole: (json['actor_role'] ?? '').toString(),
      reason: (json['reason'] ?? '').toString(),
      createdAt: WarrantyMediaModel._parseDate(json['created_at']),
    );
  }
}

class WarrantyRequestModel {
  final int id;
  final int orderId;
  final String orderCode;
  final String status;
  final String assignmentType;
  final String assignmentStatus;
  final int assignmentVersion;
  final int originalTechnicianId;
  final int? assignedTechnicianId;
  final WarrantyCustomerModel? customer;
  final WarrantyAddressModel? serviceAddress;
  final WarrantyDeviceModel? device;
  final WarrantyOrderSnapshotModel? orderSnapshot;
  final String issueDescription;
  final List<WarrantyMediaModel> issueMedia;
  final int scheduleVersion;
  final DateTime? scheduledAt;
  final DateTime? customerConfirmedAt;
  final bool covered;
  final String? result;
  final String? notCoveredReason;
  final List<WarrantyAssignmentHistoryModel> assignmentHistory;
  final DateTime? createdAt;
  final DateTime? completedAt;

  const WarrantyRequestModel({
    required this.id,
    required this.orderId,
    required this.orderCode,
    required this.status,
    required this.assignmentType,
    required this.assignmentStatus,
    required this.assignmentVersion,
    required this.originalTechnicianId,
    this.assignedTechnicianId,
    this.customer,
    this.serviceAddress,
    this.device,
    this.orderSnapshot,
    required this.issueDescription,
    this.issueMedia = const [],
    required this.scheduleVersion,
    this.scheduledAt,
    this.customerConfirmedAt,
    required this.covered,
    this.result,
    this.notCoveredReason,
    this.assignmentHistory = const [],
    this.createdAt,
    this.completedAt,
  });

  factory WarrantyRequestModel.fromJson(Map<String, dynamic> json) {
    return WarrantyRequestModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      orderId: (json['order_id'] as num?)?.toInt() ?? 0,
      orderCode: (json['order_code'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      assignmentType: (json['assignment_type'] ?? '').toString(),
      assignmentStatus: (json['assignment_status'] ?? '').toString(),
      assignmentVersion: (json['assignment_version'] as num?)?.toInt() ?? 0,
      originalTechnicianId:
          (json['original_technician_id'] as num?)?.toInt() ?? 0,
      assignedTechnicianId:
          (json['assigned_technician_id'] as num?)?.toInt(),
      customer: json['customer'] is Map<String, dynamic>
          ? WarrantyCustomerModel.fromJson(
              json['customer'] as Map<String, dynamic>,
            )
          : null,
      serviceAddress: json['service_address'] is Map<String, dynamic>
          ? WarrantyAddressModel.fromJson(
              json['service_address'] as Map<String, dynamic>,
            )
          : null,
      device: json['device'] is Map<String, dynamic>
          ? WarrantyDeviceModel.fromJson(
              json['device'] as Map<String, dynamic>,
            )
          : null,
      orderSnapshot: json['order_snapshot'] is Map<String, dynamic>
          ? WarrantyOrderSnapshotModel.fromJson(
              json['order_snapshot'] as Map<String, dynamic>,
            )
          : null,
      issueDescription: (json['issue_description'] ?? '').toString(),
      issueMedia: (json['issue_media'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(WarrantyMediaModel.fromJson)
          .toList(),
      scheduleVersion: (json['schedule_version'] as num?)?.toInt() ?? 0,
      scheduledAt: WarrantyMediaModel._parseDate(json['scheduled_at']),
      customerConfirmedAt:
          WarrantyMediaModel._parseDate(json['customer_confirmed_at']),
      covered: json['covered'] == true,
      result: json['result']?.toString(),
      notCoveredReason: json['not_covered_reason']?.toString(),
      assignmentHistory: (json['assignment_history'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(WarrantyAssignmentHistoryModel.fromJson)
          .toList(),
      createdAt: WarrantyMediaModel._parseDate(json['created_at']),
      completedAt: WarrantyMediaModel._parseDate(json['completed_at']),
    );
  }

  bool get isCompletedOrClosed {
    final s = status.trim().toUpperCase();
    return s == 'COMPLETED' ||
        s == 'RESOLVED' ||
        s == 'CLOSED' ||
        s == 'REJECTED' ||
        s == 'CANCELLED' ||
        completedAt != null;
  }

  bool get isStillUnderWarranty {
    final end = orderSnapshot?.warrantyEndAt;
    if (end != null) {
      return end.isAfter(DateTime.now());
    }
    return covered;
  }

  int get remainingWarrantyDays {
    final end = orderSnapshot?.warrantyEndAt;
    if (end == null) return 0;
    final diff = end.difference(DateTime.now()).inDays;
    return diff > 0 ? diff : 0;
  }
}

class WarrantyPageResponse {
  final List<WarrantyRequestModel> content;
  final int page;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool first;
  final bool last;

  const WarrantyPageResponse({
    required this.content,
    required this.page,
    required this.pageSize,
    required this.totalElements,
    required this.totalPages,
    required this.first,
    required this.last,
  });

  factory WarrantyPageResponse.fromJson(Map<String, dynamic> json) {
    final rawList = json['content'] as List<dynamic>? ?? [];
    return WarrantyPageResponse(
      content: rawList
          .whereType<Map<String, dynamic>>()
          .map(WarrantyRequestModel.fromJson)
          .toList(),
      page: (json['page'] as num?)?.toInt() ?? 0,
      pageSize: (json['page_size'] as num?)?.toInt() ?? 20,
      totalElements: (json['total_elements'] as num?)?.toInt() ?? 0,
      totalPages: (json['total_pages'] as num?)?.toInt() ?? 1,
      first: json['first'] == true,
      last: json['last'] != false,
    );
  }
}
