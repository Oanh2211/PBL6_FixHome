class RepairReportModel {
  final int orderId;
  final String orderCode;
  final String status;
  final int? technicianId;
  final num? finalAmount;
  final String workPerformed;
  final String completionNote;
  final List<RepairReportQuoteItemModel> quoteItems;
  final List<RepairAcceptanceMediaModel> acceptanceMedia;
  final int? warrantyDurationDays;
  final DateTime? pendingAcceptanceAt;
  final DateTime? completedAt;
  final DateTime? warrantyStartAt;
  final DateTime? warrantyEndAt;

  const RepairReportModel({
    required this.orderId,
    required this.orderCode,
    required this.status,
    required this.technicianId,
    required this.finalAmount,
    required this.workPerformed,
    required this.completionNote,
    required this.quoteItems,
    required this.acceptanceMedia,
    required this.warrantyDurationDays,
    required this.pendingAcceptanceAt,
    required this.completedAt,
    required this.warrantyStartAt,
    required this.warrantyEndAt,
  });

  factory RepairReportModel.fromJson(Map<String, dynamic> json) {
    return RepairReportModel(
      orderId: (json['order_id'] as num?)?.toInt() ?? 0,
      orderCode: json['order_code']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      technicianId: (json['technician_id'] as num?)?.toInt(),
      finalAmount: json['final_amount'] as num?,
      workPerformed: json['work_performed']?.toString() ?? '',
      completionNote: json['completion_note']?.toString() ?? '',
      quoteItems:
          (json['quote_items'] as List<dynamic>? ?? const [])
              .map(
                (item) => RepairReportQuoteItemModel.fromJson(
                  item as Map<String, dynamic>,
                ),
              )
              .toList(),
      acceptanceMedia:
          (json['acceptance_media'] as List<dynamic>? ?? const [])
              .map(
                (media) => RepairAcceptanceMediaModel.fromJson(
                  media as Map<String, dynamic>,
                ),
              )
              .toList(),
      warrantyDurationDays: (json['warranty_duration_days'] as num?)?.toInt(),
      pendingAcceptanceAt: _parseDate(json['pending_acceptance_at']),
      completedAt: _parseDate(json['completed_at']),
      warrantyStartAt: _parseDate(json['warranty_start_at']),
      warrantyEndAt: _parseDate(json['warranty_end_at']),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    return value == null ? null : DateTime.tryParse(value.toString());
  }
}

class RepairReportQuoteItemModel {
  final int id;
  final String itemType;
  final String itemName;
  final int quantity;
  final num minUnitPrice;
  final num maxUnitPrice;

  const RepairReportQuoteItemModel({
    required this.id,
    required this.itemType,
    required this.itemName,
    required this.quantity,
    required this.minUnitPrice,
    required this.maxUnitPrice,
  });

  factory RepairReportQuoteItemModel.fromJson(Map<String, dynamic> json) {
    return RepairReportQuoteItemModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      itemType: json['item_type']?.toString() ?? '',
      itemName: json['item_name']?.toString() ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      minUnitPrice: (json['min_unit_price'] as num?) ?? 0,
      maxUnitPrice: (json['max_unit_price'] as num?) ?? 0,
    );
  }
}

class RepairAcceptanceMediaModel {
  final int id;
  final String mediaUrl;
  final String mediaType;

  const RepairAcceptanceMediaModel({
    required this.id,
    required this.mediaUrl,
    required this.mediaType,
  });

  factory RepairAcceptanceMediaModel.fromJson(Map<String, dynamic> json) {
    return RepairAcceptanceMediaModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      mediaUrl: json['media_url']?.toString() ?? '',
      mediaType: json['media_type']?.toString() ?? '',
    );
  }
}
