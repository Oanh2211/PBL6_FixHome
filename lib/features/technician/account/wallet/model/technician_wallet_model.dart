class TechnicianWalletModel {
  final int walletId;
  final int technicianId;
  final double availableBalance;
  final double heldForPayout;
  final double receivableFeeBalance;
  final bool warrantyExposureReady;
  final double activeWarrantyExposure;
  final double requiredWarrantyReserve;
  final double assignmentMinThreshold;
  final double maxWithdrawable;
  final bool eligibleForNewOrders;
  final String? ineligibilityReason;
  final DateTime? updatedAt;

  const TechnicianWalletModel({
    required this.walletId,
    required this.technicianId,
    required this.availableBalance,
    required this.heldForPayout,
    required this.receivableFeeBalance,
    required this.warrantyExposureReady,
    required this.activeWarrantyExposure,
    required this.requiredWarrantyReserve,
    required this.assignmentMinThreshold,
    required this.maxWithdrawable,
    required this.eligibleForNewOrders,
    this.ineligibilityReason,
    this.updatedAt,
  });

  factory TechnicianWalletModel.fromJson(Map<String, dynamic> json) {
    return TechnicianWalletModel(
      walletId: _requiredInt(json, 'wallet_id'),
      technicianId: _optionalInt(json['technician_id']),
      availableBalance: _requiredNumber(json, 'available_balance'),
      heldForPayout: _number(json['held_for_payout']),
      receivableFeeBalance: _number(json['receivable_fee_balance']),
      warrantyExposureReady: json['warranty_exposure_ready'] == true,
      activeWarrantyExposure: _number(json['active_warranty_exposure']),
      requiredWarrantyReserve: _number(json['required_warranty_reserve']),
      assignmentMinThreshold: _number(json['assignment_min_threshold']),
      maxWithdrawable: _number(json['max_withdrawable']),
      eligibleForNewOrders: json['eligible_for_new_orders'] == true,
      ineligibilityReason: json['ineligibility_reason'] as String?,
      updatedAt: _date(json['updated_at']),
    );
  }
}

class TechnicianWalletTransaction {
  final String transactionKey;
  final String sourceType;
  final int? sourceId;
  final String operationType;
  final String transactionType;
  final String status;
  final String statusDetail;
  final String ledgerStatus;
  final double amount;
  final String currency;
  final String description;
  final double? availableDelta;
  final double? heldDelta;
  final DateTime? createdAt;
  final DateTime? completedAt;

  const TechnicianWalletTransaction({
    required this.transactionKey,
    required this.sourceType,
    required this.sourceId,
    required this.operationType,
    required this.transactionType,
    required this.status,
    required this.statusDetail,
    required this.ledgerStatus,
    required this.amount,
    required this.availableDelta,
    required this.heldDelta,
    required this.currency,
    required this.description,
    required this.createdAt,
    required this.completedAt,
  });

  bool get isSuccessful {
    const successfulStatuses = {'SUCCESS', 'SUCCEEDED', 'COMPLETED'};
    if (!successfulStatuses.contains(status.toUpperCase())) return false;

    final normalizedLedgerStatus = ledgerStatus.toUpperCase();
    return normalizedLedgerStatus.isEmpty ||
        successfulStatuses.contains(normalizedLedgerStatus);
  }

  double get displayDelta {
    if (!isSuccessful) return 0;
    if (availableDelta != null && availableDelta != 0) return availableDelta!;
    if (heldDelta != null && heldDelta != 0) return heldDelta!;

    final type = '$sourceType $operationType $transactionType'.toUpperCase();
    if (type.contains('WITHDRAW') ||
        type.contains('COMMISSION') ||
        type.contains('RESERVE') ||
        type.contains('DEBIT')) {
      return -amount;
    }
    if (type.contains('DEPOSIT') ||
        type.contains('EARNING') ||
        type.contains('INCOME') ||
        type.contains('REFUND') ||
        type.contains('CREDIT')) {
      return amount;
    }
    return 0;
  }

  factory TechnicianWalletTransaction.fromJson(Map<String, dynamic> json) {
    return TechnicianWalletTransaction(
      transactionKey: _string(json['transaction_key']).isNotEmpty
          ? _string(json['transaction_key'])
          : _string(json['id']),
      sourceType: _string(json['source_type']),
      sourceId: _nullableInt(json['source_id']),
      operationType: _string(json['operation_type']),
      transactionType: _string(json['transaction_type']),
      status: _string(json['status']),
      statusDetail: _string(json['status_detail']),
      ledgerStatus: _string(json['ledger_status']),
      amount: _requiredNumber(json, 'amount'),
      currency: _string(json['currency']),
      description: _string(json['description']),
      availableDelta: _optionalNumber(json['available_delta']),
      heldDelta: _optionalNumber(json['held_delta']),
      createdAt: _date(json['created_at']),
      completedAt: _date(json['completed_at']),
    );
  }
}

class TechnicianWalletTransactionPage {
  final List<TechnicianWalletTransaction> content;
  final int page;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool isLast;

  const TechnicianWalletTransactionPage({
    required this.content,
    required this.page,
    required this.pageSize,
    required this.totalElements,
    required this.totalPages,
    required this.isLast,
  });

  factory TechnicianWalletTransactionPage.fromResponse(
    dynamic response, {
    required int requestedPage,
    required int requestedPageSize,
  }) {
    dynamic payload = response;
    Map<String, dynamic> metadata = const {};
    List<dynamic> rawContent;

    if (payload is Map) {
      final responseMap = Map<String, dynamic>.from(payload);
      if (responseMap['content'] is List) {
        metadata = responseMap;
        rawContent = responseMap['content'] as List<dynamic>;
      } else if (responseMap['data'] is List) {
        metadata = responseMap;
        rawContent = responseMap['data'] as List<dynamic>;
      } else if (responseMap['data'] is Map) {
        payload = responseMap['data'];
        if (payload is! Map) {
          throw const FormatException('Invalid wallet transaction response');
        }
        final nested = Map<String, dynamic>.from(payload);
        if (nested['content'] is List) {
          metadata = nested;
          rawContent = nested['content'] as List<dynamic>;
        } else if (nested['data'] is List) {
          metadata = nested;
          rawContent = nested['data'] as List<dynamic>;
        } else if (nested.containsKey('transaction_key') ||
            nested.containsKey('id')) {
          rawContent = [nested];
        } else {
          throw const FormatException('Invalid wallet transaction page');
        }
      } else if (responseMap.containsKey('transaction_key') ||
          responseMap.containsKey('id')) {
        rawContent = [responseMap];
      } else {
        throw const FormatException('Invalid wallet transaction page');
      }
    } else if (payload is List) {
      rawContent = payload;
    } else {
      throw const FormatException('Invalid wallet transaction page');
    }

    final transactions = rawContent.map((item) {
      if (item is! Map) {
        throw const FormatException('Invalid wallet transaction item');
      }
      return TechnicianWalletTransaction.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
    final pageSize = _optionalInt(metadata['page_size'], requestedPageSize);
    final lastValue = metadata['last'] ?? metadata['is_last'];

    return TechnicianWalletTransactionPage(
      content: transactions,
      page: _optionalInt(metadata['page'], requestedPage),
      pageSize: pageSize,
      totalElements: _optionalInt(
        metadata['total_elements'],
        transactions.length,
      ),
      totalPages: _optionalInt(
        metadata['total_pages'],
        transactions.isEmpty ? 0 : requestedPage + 1,
      ),
      isLast: lastValue is bool ? lastValue : transactions.length < pageSize,
    );
  }
}

class TechnicianWalletDeposit {
  final int depositId;
  final double amount;
  final String currency;
  final String status;
  final String checkoutUrl;
  final String qrCode;
  final DateTime? expiresAt;

  const TechnicianWalletDeposit({
    required this.depositId,
    required this.amount,
    required this.currency,
    required this.status,
    required this.checkoutUrl,
    required this.qrCode,
    required this.expiresAt,
  });

  factory TechnicianWalletDeposit.fromJson(
    Map<String, dynamic> json, {
    bool requirePaymentCode = false,
  }) {
    final deposit = TechnicianWalletDeposit(
      depositId: _requiredInt(json, 'deposit_id'),
      amount: _requiredNumber(json, 'amount'),
      currency: _string(json['currency']),
      status: _string(json['status']),
      checkoutUrl: _string(json['checkout_url']),
      qrCode: _string(json['qr_code']),
      expiresAt: _date(json['expires_at']),
    );
    if (requirePaymentCode) deposit._validatePaymentCode(json);
    return deposit;
  }

  TechnicianWalletDeposit copyWith({
    String? status,
    String? checkoutUrl,
    String? qrCode,
    DateTime? expiresAt,
  }) {
    return TechnicianWalletDeposit(
      depositId: depositId,
      amount: amount,
      currency: currency,
      status: status ?? this.status,
      checkoutUrl: checkoutUrl ?? this.checkoutUrl,
      qrCode: qrCode ?? this.qrCode,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  void _validatePaymentCode(Map<String, dynamic> json) {
    if (_string(json['checkout_url']).isEmpty &&
        _string(json['qr_code']).isEmpty) {
      throw const FormatException('Deposit response has no payment code');
    }
  }
}

class TechnicianWalletWithdrawal {
  final int withdrawalId;
  final double amount;
  final String status;
  final String bankCode;
  final String maskedAccountNumber;
  final DateTime? requestedAt;
  final DateTime? completedAt;

  const TechnicianWalletWithdrawal({
    required this.withdrawalId,
    required this.amount,
    required this.status,
    required this.bankCode,
    required this.maskedAccountNumber,
    required this.requestedAt,
    required this.completedAt,
  });

  factory TechnicianWalletWithdrawal.fromJson(Map<String, dynamic> json) {
    return TechnicianWalletWithdrawal(
      withdrawalId: _requiredInt(json, 'withdrawal_id'),
      amount: _requiredNumber(json, 'amount'),
      status: _string(json['status']),
      bankCode: _string(json['bank_code']),
      maskedAccountNumber: _string(json['masked_account_number']),
      requestedAt: _date(json['requested_at']),
      completedAt: _date(json['completed_at']),
    );
  }
}

int _requiredInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is num) return value.toInt();
  throw FormatException('Missing or invalid $key');
}

int _optionalInt(dynamic value, [int fallback = 0]) =>
    value is num ? value.toInt() : fallback;

int? _nullableInt(dynamic value) => value is num ? value.toInt() : null;

double _number(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}

double? _optionalNumber(dynamic value) {
  if (value is num && value.isFinite) return value.toDouble();
  if (value is String) {
    final parsed = double.tryParse(value);
    if (parsed != null && parsed.isFinite) return parsed;
  }
  return null;
}

double _requiredNumber(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is num && value.isFinite) return value.toDouble();
  if (value is String) {
    final parsed = double.tryParse(value);
    if (parsed != null && parsed.isFinite) return parsed;
  }
  throw FormatException('Missing or invalid $key');
}

String _string(dynamic value) => value is String ? value : '';

DateTime? _date(dynamic value) =>
    value is String ? DateTime.tryParse(value) : null;
