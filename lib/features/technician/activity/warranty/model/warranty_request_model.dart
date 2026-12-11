class TechnicianWarrantyCustomerModel {
  final String displayName;
  final String phone;

  const TechnicianWarrantyCustomerModel({
    this.displayName = '',
    this.phone = '',
  });

  factory TechnicianWarrantyCustomerModel.fromJson(Map<String, dynamic>? json) {
    return TechnicianWarrantyCustomerModel(
      displayName: json?['display_name']?.toString() ?? '',
      phone: json?['phone']?.toString() ?? '',
    );
  }
}

class TechnicianWarrantyAddressModel {
  final String address;
  final String wardCode;

  const TechnicianWarrantyAddressModel({this.address = '', this.wardCode = ''});

  factory TechnicianWarrantyAddressModel.fromJson(Map<String, dynamic>? json) {
    return TechnicianWarrantyAddressModel(
      address: json?['address']?.toString() ?? '',
      wardCode: json?['ward_code']?.toString() ?? '',
    );
  }
}

class TechnicianWarrantyDeviceModel {
  final int categoryId;
  final String categoryName;
  final int deviceTypeId;
  final String deviceTypeName;

  const TechnicianWarrantyDeviceModel({
    this.categoryId = 0,
    this.categoryName = '',
    this.deviceTypeId = 0,
    this.deviceTypeName = '',
  });

  factory TechnicianWarrantyDeviceModel.fromJson(Map<String, dynamic>? json) {
    return TechnicianWarrantyDeviceModel(
      categoryId: (json?['category_id'] as num?)?.toInt() ?? 0,
      categoryName: json?['category_name']?.toString() ?? '',
      deviceTypeId: (json?['device_type_id'] as num?)?.toInt() ?? 0,
      deviceTypeName: json?['device_type_name']?.toString() ?? '',
    );
  }
}

class TechnicianWarrantyIssueMediaModel {
  final int mediaId;
  final String mediaType;
  final String fileUrl;
  final String mimeType;

  const TechnicianWarrantyIssueMediaModel({
    this.mediaId = 0,
    this.mediaType = 'IMAGE',
    this.fileUrl = '',
    this.mimeType = '',
  });

  factory TechnicianWarrantyIssueMediaModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return TechnicianWarrantyIssueMediaModel(
      mediaId: (json['media_id'] as num?)?.toInt() ?? 0,
      mediaType: json['media_type']?.toString() ?? 'IMAGE',
      fileUrl: json['file_url']?.toString() ?? '',
      mimeType: json['mime_type']?.toString() ?? '',
    );
  }
}

class TechnicianWarrantyAssignmentHistoryModel {
  final int id;
  final int technicianId;
  final String assignmentType;
  final String action;
  final String actorRole;
  final String reason;
  final DateTime? createdAt;

  const TechnicianWarrantyAssignmentHistoryModel({
    this.id = 0,
    this.technicianId = 0,
    this.assignmentType = '',
    this.action = '',
    this.actorRole = '',
    this.reason = '',
    this.createdAt,
  });

  factory TechnicianWarrantyAssignmentHistoryModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return TechnicianWarrantyAssignmentHistoryModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      technicianId: (json['technician_id'] as num?)?.toInt() ?? 0,
      assignmentType: json['assignment_type']?.toString() ?? '',
      action: json['action']?.toString() ?? '',
      actorRole: json['actor_role']?.toString() ?? '',
      reason: json['reason']?.toString() ?? '',
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at'].toString())?.toLocal(),
    );
  }
}

class TechnicianWarrantyOrderSnapshotModel {
  final int orderId;
  final String orderCode;
  final String status;
  final String issueDescription;
  final String customerNote;
  final double? finalAmount;
  final String diagnosis;
  final String workPerformed;
  final String completionNote;
  final DateTime? scheduledAt;
  final DateTime? pendingAcceptanceAt;
  final DateTime? completedAt;
  final DateTime? warrantyStartAt;
  final DateTime? warrantyEndAt;

  const TechnicianWarrantyOrderSnapshotModel({
    this.orderId = 0,
    this.orderCode = '',
    this.status = '',
    this.issueDescription = '',
    this.customerNote = '',
    this.finalAmount,
    this.diagnosis = '',
    this.workPerformed = '',
    this.completionNote = '',
    this.scheduledAt,
    this.pendingAcceptanceAt,
    this.completedAt,
    this.warrantyStartAt,
    this.warrantyEndAt,
  });

  factory TechnicianWarrantyOrderSnapshotModel.fromJson(
    Map<String, dynamic> json,
  ) {
    DateTime? parseDate(String key) {
      final value = json[key];
      return value == null
          ? null
          : DateTime.tryParse(value.toString())?.toLocal();
    }

    return TechnicianWarrantyOrderSnapshotModel(
      orderId: (json['order_id'] as num?)?.toInt() ?? 0,
      orderCode: json['order_code']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      issueDescription: json['issue_description']?.toString() ?? '',
      customerNote: json['customer_note']?.toString() ?? '',
      finalAmount: (json['final_amount'] as num?)?.toDouble(),
      diagnosis: json['diagnosis']?.toString() ?? '',
      workPerformed: json['work_performed']?.toString() ?? '',
      completionNote: json['completion_note']?.toString() ?? '',
      scheduledAt: parseDate('scheduled_at'),
      pendingAcceptanceAt: parseDate('pending_acceptance_at'),
      completedAt: parseDate('completed_at'),
      warrantyStartAt: parseDate('warranty_start_at'),
      warrantyEndAt: parseDate('warranty_end_at'),
    );
  }
}

class TechnicianWarrantyRequestModel {
  final int id;
  final int orderId;
  final String orderCode;
  final String status;
  final String assignmentType;
  final String assignmentStatus;
  final int assignmentVersion;
  final int originalTechnicianId;
  final int assignedTechnicianId;
  final TechnicianWarrantyCustomerModel customer;
  final TechnicianWarrantyAddressModel serviceAddress;
  final TechnicianWarrantyDeviceModel device;
  final TechnicianWarrantyOrderSnapshotModel orderSnapshot;
  final String issueDescription;
  final DateTime? scheduledAt;
  final DateTime? assignedAt;
  final DateTime? assignmentUpdatedAt;
  final DateTime? completedAt;
  final DateTime? customerConfirmedAt;
  final DateTime? warrantyStartAt;
  final DateTime? warrantyEndAt;
  final String orderSnapshotStatus;
  final bool? covered;
  final String? result;
  final String? notCoveredReason;
  final DateTime? createdAt;
  final List<TechnicianWarrantyIssueMediaModel> issueMedia;
  final List<TechnicianWarrantyIssueMediaModel> acceptanceMedia;
  final List<TechnicianWarrantyAssignmentHistoryModel> assignmentHistory;

  const TechnicianWarrantyRequestModel({
    required this.id,
    required this.orderId,
    required this.orderCode,
    required this.status,
    required this.assignmentType,
    required this.assignmentStatus,
    required this.assignmentVersion,
    required this.originalTechnicianId,
    required this.assignedTechnicianId,
    required this.customer,
    required this.serviceAddress,
    required this.device,
    this.orderSnapshot = const TechnicianWarrantyOrderSnapshotModel(),
    this.issueDescription = '',
    this.scheduledAt,
    this.assignedAt,
    this.assignmentUpdatedAt,
    this.completedAt,
    this.customerConfirmedAt,
    this.warrantyStartAt,
    this.warrantyEndAt,
    this.orderSnapshotStatus = '',
    this.covered,
    this.result,
    this.notCoveredReason,
    this.createdAt,
    this.issueMedia = const [],
    this.acceptanceMedia = const [],
    this.assignmentHistory = const [],
  });

  bool get isTransferred =>
      originalTechnicianId != 0 &&
      assignedTechnicianId != 0 &&
      originalTechnicianId != assignedTechnicianId;

  bool get requiresAcknowledgement =>
      assignmentStatus == 'ACKNOWLEDGEMENT_REQUIRED';

  factory TechnicianWarrantyRequestModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(String key) {
      final value = json[key];
      return value == null
          ? null
          : DateTime.tryParse(value.toString())?.toLocal();
    }

    final snapshot =
        json['order_snapshot'] as Map<String, dynamic>? ?? const {};
    final orderSnapshot = TechnicianWarrantyOrderSnapshotModel.fromJson(
      snapshot,
    );

    return TechnicianWarrantyRequestModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      orderId:
          (json['order_id'] as num?)?.toInt() ??
          (snapshot['order_id'] as num?)?.toInt() ??
          0,
      orderCode:
          json['order_code']?.toString() ??
          snapshot['order_code']?.toString() ??
          '',
      status:
          json['status']?.toString() ?? snapshot['status']?.toString() ?? '',
      assignmentType: json['assignment_type']?.toString() ?? '',
      assignmentStatus: json['assignment_status']?.toString() ?? '',
      assignmentVersion: (json['assignment_version'] as num?)?.toInt() ?? 0,
      originalTechnicianId:
          (json['original_technician_id'] as num?)?.toInt() ?? 0,
      assignedTechnicianId:
          (json['assigned_technician_id'] as num?)?.toInt() ?? 0,
      customer: TechnicianWarrantyCustomerModel.fromJson(
        json['customer'] as Map<String, dynamic>?,
      ),
      serviceAddress: TechnicianWarrantyAddressModel.fromJson(
        json['service_address'] as Map<String, dynamic>?,
      ),
      device: TechnicianWarrantyDeviceModel.fromJson(
        json['device'] as Map<String, dynamic>?,
      ),
      orderSnapshot: orderSnapshot,
      issueDescription: json['issue_description']?.toString() ?? '',
      scheduledAt: parseDate('scheduled_at'),
      assignedAt: parseDate('assigned_at'),
      assignmentUpdatedAt: parseDate('assignment_updated_at'),
      completedAt:
          parseDate('completed_at') ??
          orderSnapshot.completedAt,
      customerConfirmedAt: parseDate('customer_confirmed_at'),
      warrantyStartAt:
          parseDate('warranty_start_at') ??
          orderSnapshot.warrantyStartAt,
      warrantyEndAt:
          parseDate('warranty_end_at') ?? orderSnapshot.warrantyEndAt,
      orderSnapshotStatus: orderSnapshot.status,
      covered: json['covered'] as bool?,
      result: json['result']?.toString(),
      notCoveredReason: json['not_covered_reason']?.toString(),
      createdAt: parseDate('created_at'),
      issueMedia:
          (json['issue_media'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(TechnicianWarrantyIssueMediaModel.fromJson)
              .toList() ??
          const [],
      acceptanceMedia:
          (json['acceptance_media'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(TechnicianWarrantyIssueMediaModel.fromJson)
              .toList() ??
          const [],
      assignmentHistory:
          (json['assignment_history'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(TechnicianWarrantyAssignmentHistoryModel.fromJson)
              .toList() ??
          const [],
    );
  }
}
