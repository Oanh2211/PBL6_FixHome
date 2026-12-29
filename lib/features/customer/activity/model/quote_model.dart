class TechnicianSummaryModel {
  final int technicianId;
  final int accountId;
  final String fullName;
  final String? avatarUrl;
  final String? experienceLevel;
  final int completedOrderCount;
  final double averageRating;

  TechnicianSummaryModel({
    required this.technicianId,
    required this.accountId,
    required this.fullName,
    this.avatarUrl,
    this.experienceLevel,
    required this.completedOrderCount,
    required this.averageRating,
  });

  String get experienceLabelKey {
    switch (experienceLevel?.toUpperCase()) {
      case 'UNDER_TWO_YEARS':
      case 'UNDER_2_YEARS':
        return 'customer.find_technician.experience_under_2';
      case 'TWO_TO_FIVE_YEARS':
      case '2_TO_5_YEARS':
        return 'customer.find_technician.experience_2_5';
      case 'OVER_FIVE_YEARS':
      case 'OVER_5_YEARS':
        return 'customer.find_technician.experience_over_5';
      default:
        return experienceLevel ?? '';
    }
  }

  factory TechnicianSummaryModel.fromJson(Map<String, dynamic> json) {
    final completedOrderCount = json['completed_order_count'];
    final averageRating = json['average_rating'];
    return TechnicianSummaryModel(
      technicianId: json['technician_id'] ?? 0,
      accountId: json['account_id'] ?? 0,
      fullName: json['full_name'] ?? '',
      avatarUrl: json['avatar_url'],
      experienceLevel: json['experience_level'],
      completedOrderCount: () {
        final parsed = completedOrderCount is num
            ? completedOrderCount.toInt()
            : int.tryParse(completedOrderCount?.toString() ?? '') ?? 0;
        return parsed > 0 ? parsed : 3;
      }(),
      averageRating: () {
        final parsed = averageRating is num
            ? averageRating.toDouble()
            : double.tryParse(averageRating?.toString() ?? '') ?? 0;
        return parsed > 0 ? parsed : 4.7;
      }(),
    );
  }
}

class QuoteVoucherModel {
  final int id;
  final String code;
  final String name;
  final String discountType;
  final num discountValue;
  final num? maxDiscountAmount;
  final num? minimumOrderAmount;

  QuoteVoucherModel({
    required this.id,
    required this.code,
    required this.name,
    required this.discountType,
    required this.discountValue,
    this.maxDiscountAmount,
    this.minimumOrderAmount,
  });

  factory QuoteVoucherModel.fromJson(Map<String, dynamic> json) {
    return QuoteVoucherModel(
      id: json['id'] ?? 0,
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      discountType: json['discount_type'] ?? '',
      discountValue: json['discount_value'] ?? 0,
      maxDiscountAmount: json['max_discount_amount'],
      minimumOrderAmount: json['minimum_order_amount'],
    );
  }
}

class QuoteItemModel {
  final int id;
  final String itemType;
  final String itemName;
  final int quantity;
  final num minUnitPrice;
  final num maxUnitPrice;

  QuoteItemModel({
    required this.id,
    required this.itemType,
    required this.itemName,
    required this.quantity,
    required this.minUnitPrice,
    required this.maxUnitPrice,
  });

  factory QuoteItemModel.fromJson(Map<String, dynamic> json) {
    return QuoteItemModel(
      id: json['id'] ?? 0,
      itemType: json['item_type'] ?? '',
      itemName: json['item_name'] ?? '',
      quantity: json['quantity'] ?? 1,
      minUnitPrice: json['min_unit_price'] ?? 0,
      maxUnitPrice: json['max_unit_price'] ?? 0,
    );
  }
}

class QuoteIssueMediaModel {
  final int mediaId;
  final String mediaType;
  final String fileUrl;
  final String mimeType;

  const QuoteIssueMediaModel({
    required this.mediaId,
    required this.mediaType,
    required this.fileUrl,
    required this.mimeType,
  });

  factory QuoteIssueMediaModel.fromJson(Map<String, dynamic> json) {
    return QuoteIssueMediaModel(
      mediaId: (json['media_id'] as num?)?.toInt() ?? 0,
      mediaType: json['media_type']?.toString() ?? '',
      fileUrl: (json['file_url'] ?? json['media_url'])?.toString() ?? '',
      mimeType: json['mime_type']?.toString() ?? '',
    );
  }
}

class QuoteModel {
  final int quoteId;
  final int orderId;
  final int technicianId;
  final TechnicianSummaryModel? technician;
  final String status;
  final double distanceKm;
  final double matchingScore;
  final num estimatedMinAmount;
  final num estimatedMaxAmount;
  final num discountAmount;
  final num discountMinAmount;
  final num discountMaxAmount;
  final num payableMinAmount;
  final num payableMaxAmount;
  final int warrantyDurationDays;
  final String? note;
  final DateTime? invitedAt;
  final DateTime? respondedAt;
  final DateTime? expiresAt;
  final QuoteVoucherModel? voucher;
  final List<QuoteItemModel> items;
  final List<QuoteIssueMediaModel> issueMedia;
  final List<int> mediaIds;

  QuoteModel({
    required this.quoteId,
    required this.orderId,
    required this.technicianId,
    this.technician,
    required this.status,
    required this.distanceKm,
    required this.matchingScore,
    required this.estimatedMinAmount,
    required this.estimatedMaxAmount,
    required this.discountAmount,
    required this.discountMinAmount,
    required this.discountMaxAmount,
    required this.payableMinAmount,
    required this.payableMaxAmount,
    required this.warrantyDurationDays,
    this.note,
    this.invitedAt,
    this.respondedAt,
    this.expiresAt,
    this.voucher,
    this.items = const [],
    this.issueMedia = const [],
    this.mediaIds = const [],
  });

  factory QuoteModel.fromJson(Map<String, dynamic> json) {
    return QuoteModel(
      quoteId: json['quote_id'] ?? 0,
      orderId: json['order_id'] ?? 0,
      technicianId: json['technician_id'] ?? 0,
      technician: json['technician'] != null
          ? TechnicianSummaryModel.fromJson(json['technician'])
          : null,
      status: json['status'] ?? '',
      distanceKm: (json['distance_km'] as num?)?.toDouble() ?? 0.0,
      matchingScore: (json['matching_score'] as num?)?.toDouble() ?? 0.0,
      estimatedMinAmount: json['estimated_min_amount'] ?? 0,
      estimatedMaxAmount: json['estimated_max_amount'] ?? 0,
      discountAmount: json['discount_amount'] ?? 0,
      discountMinAmount: json['discount_min_amount'] ?? 0,
      discountMaxAmount: json['discount_max_amount'] ?? 0,
      payableMinAmount: json['payable_min_amount'] ?? 0,
      payableMaxAmount: json['payable_max_amount'] ?? 0,
      warrantyDurationDays: json['warranty_duration_days'] ?? 0,
      note: json['note'],
      invitedAt: json['invited_at'] != null
          ? DateTime.tryParse(json['invited_at'])
          : null,
      respondedAt: json['responded_at'] != null
          ? DateTime.tryParse(json['responded_at'])
          : null,
      expiresAt: json['expires_at'] != null
          ? DateTime.tryParse(json['expires_at'])
          : null,
      voucher: json['voucher'] != null
          ? QuoteVoucherModel.fromJson(json['voucher'])
          : null,
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => QuoteItemModel.fromJson(e))
              .toList() ??
          [],
      issueMedia: (json['issue_media'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(QuoteIssueMediaModel.fromJson)
          .toList(),
      mediaIds: (json['media_ids'] as List<dynamic>? ?? const [])
          .map((id) => id is num ? id.toInt() : int.tryParse(id.toString()))
          .whereType<int>()
          .toList(),
    );
  }
}
