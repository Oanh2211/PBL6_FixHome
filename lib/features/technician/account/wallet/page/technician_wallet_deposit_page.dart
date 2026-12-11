import 'dart:async';

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fixhome/common/constants/app_color.dart';
import 'package:fixhome/features/technician/account/wallet/api/technician_wallet_api.dart';
import 'package:fixhome/features/technician/account/wallet/api/wallet_deposit_notification_socket.dart';
import 'package:fixhome/features/technician/account/wallet/model/technician_wallet_model.dart';
import 'package:fixhome/features/technician/account/wallet/page/wallet_format.dart';
import 'package:fixhome/features/technician/notification/model/technician_notification_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class TechnicianWalletDepositPage extends StatefulWidget {
  const TechnicianWalletDepositPage({super.key});

  @override
  State<TechnicianWalletDepositPage> createState() =>
      _TechnicianWalletDepositPageState();
}

class _TechnicianWalletDepositPageState
    extends State<TechnicianWalletDepositPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _api = TechnicianWalletApi();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _createDeposit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    final amount = int.parse(_amountController.text.trim());
    setState(() => _isSubmitting = true);
    try {
      final deposit = await _api.createDeposit(amount: amount);
      if (!mounted) return;
      final paid = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => _DepositPaymentPage(deposit: deposit, api: _api),
        ),
      );
      if (!mounted) return;
      if (paid == true) Navigator.pop(context, true);
    } on DioException {
      if (!mounted) return;
      _showMessage('technician.account.wallet.deposit_error'.tr());
    } on FormatException {
      if (!mounted) return;
      _showMessage('technician.account.wallet.deposit_error'.tr());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final amount = int.tryParse(_amountController.text.trim());
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: Text(
          'technician.account.wallet.deposit_title'.tr(),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'technician.account.wallet.deposit_amount'.tr(),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _amountController,
                    enabled: !_isSubmitting,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() {}),
                    decoration:
                        _inputDecoration(
                          hint: 'technician.account.wallet.amount_hint'.tr(),
                        ).copyWith(
                          prefixText: '₫ ',
                          prefixStyle: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    validator: (value) {
                      final parsed = int.tryParse(value?.trim() ?? '');
                      if (parsed == null || parsed <= 0) {
                        return 'technician.account.wallet.amount_invalid'.tr();
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.receipt_long_outlined,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'technician.account.wallet.deposit_summary'.tr(),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'technician.account.wallet.deposit_amount'.tr(),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      formatWalletMoney(context, amount ?? 0),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _isSubmitting ? null : _createDeposit,
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.account_balance_wallet_outlined),
              label: Text(
                'technician.account.wallet.deposit_submit'.tr(),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.primaryLight,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({String? hint}) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: AppColors.surfaceMuted,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
    ),
  );
}

class _DepositPaymentPage extends StatefulWidget {
  final TechnicianWalletDeposit deposit;
  final TechnicianWalletApi api;

  const _DepositPaymentPage({required this.deposit, required this.api});

  @override
  State<_DepositPaymentPage> createState() => _DepositPaymentPageState();
}

class _DepositPaymentPageState extends State<_DepositPaymentPage>
    with WidgetsBindingObserver {
  static const _fallbackPollIntervals = [15, 30, 60];

  late TechnicianWalletDeposit _deposit;
  final WalletDepositNotificationSocket _notificationSocket =
      WalletDepositNotificationSocket();
  Timer? _countdownTimer;
  Timer? _fallbackPollTimer;
  Duration? _timeRemaining;
  bool _isChecking = false;
  bool _isFetchingStatus = false;
  bool _statusCheckFailed = false;
  bool _paymentSucceeded = false;
  bool _socketConnected = false;
  bool _socketError = false;
  bool _isForeground = true;
  bool _refreshQueued = false;
  bool _forceStatusPolling = false;
  int _pollAttempt = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _deposit = widget.deposit;
    _updateRemainingTime();
    _startCountdownTimer();
    _requestStatusRefresh();
    _scheduleFallbackPolling();
    unawaited(_connectNotificationSocket());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _countdownTimer?.cancel();
    _fallbackPollTimer?.cancel();
    unawaited(_notificationSocket.disconnect());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _isForeground = true;
      _updateRemainingTime();
      _startCountdownTimer();
      if (_isPaid(_deposit.status)) {
        unawaited(_showPaymentSuccess());
      } else {
        _requestStatusRefresh();
      }
      _scheduleFallbackPolling();
      unawaited(_connectNotificationSocket());
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _isForeground = false;
      _countdownTimer?.cancel();
      _fallbackPollTimer?.cancel();
      _fallbackPollTimer = null;
      if (state == AppLifecycleState.paused ||
          state == AppLifecycleState.hidden ||
          state == AppLifecycleState.detached) {
        _socketConnected = false;
        _socketError = true;
        unawaited(_notificationSocket.disconnect());
      }
    }
  }

  Future<void> _connectNotificationSocket() async {
    if (!mounted ||
        !_isForeground ||
        _paymentSucceeded ||
        _isTerminalStatus(_deposit.status)) {
      return;
    }
    try {
      await _notificationSocket.connect(
        onNotification: _handleNotification,
        onConnectionChanged: _handleSocketConnectionChanged,
        onError: _handleSocketError,
      );
    } catch (error) {
      _handleSocketError(error);
    }
  }

  void _handleNotification(TechnicianNotificationModel notification) {
    if (!_isForeground ||
        notification.type.trim().toUpperCase() !=
            'WALLET_DEPOSIT_SUCCEEDED' ||
        notification.referenceType.trim().toUpperCase() != 'DEPOSIT' ||
        notification.referenceId != _deposit.depositId) {
      return;
    }
    _forceStatusPolling = true;
    _pollAttempt = 0;
    _scheduleFallbackPolling();
    _requestStatusRefresh();
  }

  void _handleSocketConnectionChanged(bool connected) {
    if (!mounted) return;
    setState(() {
      _socketConnected = connected;
      _socketError = !connected;
    });
    if (connected) {
      _pollAttempt = 0;
      _stopFallbackPolling();
      _requestStatusRefresh();
    } else {
      _scheduleFallbackPolling();
    }
  }

  void _handleSocketError(Object _) {
    if (!mounted) return;
    setState(() => _socketError = true);
    _scheduleFallbackPolling();
  }

  void _requestStatusRefresh({bool showFeedback = false}) {
    if (_isFetchingStatus) {
      _refreshQueued = true;
      return;
    }
    unawaited(_refreshPaymentStatus(showFeedback: showFeedback));
  }

  void _startCountdownTimer() {
    if (!_isForeground ||
        _deposit.expiresAt == null ||
        _countdownTimer?.isActive == true ||
        (_timeRemaining?.isNegative ?? false) ||
        _isPaid(_deposit.status)) {
      return;
    }
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(_updateRemainingTime);
    });
  }

  void _scheduleFallbackPolling() {
    if (!mounted ||
        !_isForeground ||
        (_socketConnected &&
            !_statusCheckFailed &&
            !_socketError &&
            !_forceStatusPolling) ||
        _isTerminalStatus(_deposit.status) ||
        _fallbackPollTimer != null) {
      return;
    }
    final intervalIndex = _pollAttempt < _fallbackPollIntervals.length
        ? _pollAttempt
        : _fallbackPollIntervals.length - 1;
    _fallbackPollTimer = Timer(
      Duration(seconds: _fallbackPollIntervals[intervalIndex]),
      _runFallbackPoll,
    );
  }

  Future<void> _runFallbackPoll() async {
    _fallbackPollTimer = null;
    await _refreshPaymentStatus();
    if (!mounted) return;
    _pollAttempt++;
    _scheduleFallbackPolling();
  }

  void _stopFallbackPolling() {
    _fallbackPollTimer?.cancel();
    _fallbackPollTimer = null;
  }

  void _stopNotificationSocket() {
    if (mounted) {
      setState(() {
        _socketConnected = false;
        _socketError = false;
      });
    }
    unawaited(_notificationSocket.disconnect());
  }

  void _updateRemainingTime() {
    final expiresAt = _deposit.expiresAt;
    _timeRemaining = expiresAt?.toLocal().difference(DateTime.now());
    if ((_timeRemaining?.isNegative ?? false) || _isPaid(_deposit.status)) {
      _countdownTimer?.cancel();
      _countdownTimer = null;
    }
  }

  bool _isPaid(String status) {
    return status.trim().toUpperCase() == 'SUCCEEDED';
  }

  bool _isTerminalFailure(String status) {
    const terminalStatuses = {
      'FAILED',
      'EXPIRED',
      'CANCELLED',
      'CANCELED',
      'REJECTED',
    };
    return terminalStatuses.contains(status.trim().toUpperCase());
  }

  bool _isTerminalStatus(String status) {
    return _isPaid(status) || _isTerminalFailure(status);
  }

  bool _isReconciliationRequired(String status) {
    return status.trim().toUpperCase() == 'RECONCILIATION_REQUIRED';
  }

  String get _terminalStatusMessageKey {
    return _deposit.status.trim().toUpperCase() == 'EXPIRED'
        ? 'technician.account.wallet.payment_expired'
        : 'technician.account.wallet.payment_failed';
  }

  Future<void> _checkPayment() async {
    if (_isChecking || _isFetchingStatus) return;
    setState(() => _isChecking = true);
    try {
      await _refreshPaymentStatus(showFeedback: true);
    } finally {
      if (mounted) setState(() => _isChecking = false);
    }
  }

  Future<void> _refreshPaymentStatus({bool showFeedback = false}) async {
    if (_isFetchingStatus || _paymentSucceeded) return;
    _isFetchingStatus = true;
    try {
      final latest = await widget.api.getDeposit(_deposit.depositId);
      if (!mounted) return;
      setState(() {
        _deposit = latest.copyWith(
          checkoutUrl: latest.checkoutUrl.isEmpty
              ? _deposit.checkoutUrl
              : latest.checkoutUrl,
          qrCode: latest.qrCode.isEmpty ? _deposit.qrCode : latest.qrCode,
          expiresAt: latest.expiresAt ?? _deposit.expiresAt,
        );
        _statusCheckFailed = false;
      });
      if (_socketConnected && !_socketError) _stopFallbackPolling();
      _updateRemainingTime();
      if (_isPaid(_deposit.status)) {
        _forceStatusPolling = false;
        _stopFallbackPolling();
        if (_isForeground) await _showPaymentSuccess();
      } else {
        final terminalFailure = _isTerminalFailure(_deposit.status);
        if (terminalFailure) {
          _forceStatusPolling = false;
          _stopFallbackPolling();
          _stopNotificationSocket();
        } else if (_isReconciliationRequired(_deposit.status)) {
          _pollAttempt = _fallbackPollIntervals.length - 1;
          _stopFallbackPolling();
          _scheduleFallbackPolling();
        } else if (_forceStatusPolling) {
          _scheduleFallbackPolling();
        }
        if (showFeedback) {
          _showMessage(
            terminalFailure
                ? _terminalStatusMessageKey.tr()
                : _isReconciliationRequired(_deposit.status)
                ? 'technician.account.wallet.status_reconciliation_required'
                      .tr()
                : 'technician.account.wallet.payment_pending'.tr(),
          );
        }
      }
    } on DioException {
      _handleStatusCheckError(showFeedback);
    } on FormatException {
      _handleStatusCheckError(showFeedback);
    } finally {
      _isFetchingStatus = false;
      final refreshQueued = _refreshQueued;
      _refreshQueued = false;
      if (refreshQueued &&
          mounted &&
          !_paymentSucceeded &&
          !_isTerminalStatus(_deposit.status)) {
        _requestStatusRefresh();
      }
    }
  }

  void _handleStatusCheckError(bool showFeedback) {
    if (!mounted) return;
    setState(() => _statusCheckFailed = true);
    _scheduleFallbackPolling();
    if (showFeedback) {
      _showMessage('technician.account.wallet.payment_check_error'.tr());
    }
  }

  Future<void> _showPaymentSuccess() async {
    if (_paymentSucceeded) return;
    _countdownTimer?.cancel();
    _countdownTimer = null;
    _stopFallbackPolling();
    _stopNotificationSocket();
    if (!mounted) return;
    setState(() => _paymentSucceeded = true);
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _openCheckout() async {
    final uri = Uri.tryParse(_deposit.checkoutUrl);
    if (uri == null || !uri.hasScheme || !await launchUrl(uri)) {
      if (mounted) {
        _showMessage('technician.account.wallet.checkout_open_error'.tr());
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  String _remainingLabel(BuildContext context) {
    if (_deposit.status.trim().toUpperCase() == 'EXPIRED') {
      return 'technician.account.wallet.payment_expired'.tr();
    }
    final remaining = _timeRemaining;
    if (remaining == null) {
      final expiresAt = _deposit.expiresAt;
      return expiresAt == null
          ? 'technician.account.wallet.expiry_unknown'.tr()
          : DateFormat(
              'HH:mm',
              context.locale.toString(),
            ).format(expiresAt.toLocal());
    }
    if (remaining.isNegative) {
      return 'technician.account.wallet.payment_expiry_checking'.tr();
    }
    final minutes = remaining.inMinutes
        .remainder(60)
        .toString()
        .padLeft(2, '0');
    final seconds = remaining.inSeconds
        .remainder(60)
        .toString()
        .padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    if (_paymentSucceeded) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          title: Text(
            'technician.account.wallet.deposit_title'.tr(),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  size: 84,
                  color: AppColors.success,
                ),
                const SizedBox(height: 20),
                Text(
                  'technician.account.wallet.payment_success_title'.tr(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'technician.account.wallet.payment_success_message'.tr(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  formatWalletMoney(context, _deposit.amount),
                  style: const TextStyle(
                    color: AppColors.success,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 24),
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final qrData = _deposit.qrCode.isNotEmpty
        ? _deposit.qrCode
        : _deposit.checkoutUrl;
    final expired = _timeRemaining?.isNegative ?? false;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: Text(
          'technician.account.wallet.deposit_title'.tr(),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Text(
                  'technician.account.wallet.scan_qr'.tr(),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  formatWalletMoney(context, _deposit.amount),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                if (qrData.isNotEmpty)
                  QrImageView(
                    data: qrData,
                    size: 210,
                    backgroundColor: Colors.white,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: AppColors.textPrimary,
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: AppColors.textPrimary,
                    ),
                  )
                else
                  const Icon(
                    Icons.qr_code_2_rounded,
                    size: 190,
                    color: AppColors.textHint,
                  ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 11,
                    horizontal: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E8),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${'technician.account.wallet.expires_in'.tr()} ${_remainingLabel(context)}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFB54708),
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_statusCheckFailed)
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 16,
                        color: AppColors.error,
                      )
                    else if (expired || _isTerminalFailure(_deposit.status))
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: AppColors.textSecondary,
                      )
                    else if (_socketError || !_socketConnected)
                      const Icon(
                        Icons.sync_rounded,
                        size: 16,
                        color: AppColors.primary,
                      )
                    else
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        _statusCheckFailed
                            ? 'technician.account.wallet.payment_check_error'
                                  .tr()
                            : _isTerminalFailure(_deposit.status)
                            ? _terminalStatusMessageKey.tr()
                            : _isReconciliationRequired(_deposit.status)
                            ? 'technician.account.wallet.status_reconciliation_required'
                                  .tr()
                            : _socketError || !_socketConnected
                            ? 'technician.account.wallet.payment_socket_fallback'
                                  .tr()
                            : 'technician.account.wallet.payment_waiting'.tr(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color:
                              _statusCheckFailed ||
                                  _isTerminalFailure(_deposit.status)
                              ? AppColors.error
                              : AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'technician.account.wallet.payment_instructions'.tr(),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          _InstructionLine(
            number: '1',
            text: 'technician.account.wallet.payment_step_one'.tr(),
          ),
          _InstructionLine(
            number: '2',
            text: 'technician.account.wallet.payment_step_two'.tr(),
          ),
          _InstructionLine(
            number: '3',
            text: 'technician.account.wallet.payment_step_three'.tr(),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_deposit.checkoutUrl.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: SizedBox(
                    height: 48,
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: expired || _isTerminalStatus(_deposit.status)
                          ? null
                          : _openCheckout,
                      icon: const Icon(Icons.open_in_new_rounded),
                      label: Text(
                        'technician.account.wallet.open_payment'.tr(),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
              SizedBox(
                height: 50,
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isChecking || _isFetchingStatus
                      ? null
                      : _checkPayment,
                  icon: _isChecking
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.refresh_rounded),
                  label: Text(
                    'technician.account.wallet.check_payment'.tr(),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InstructionLine extends StatelessWidget {
  final String number;
  final String text;

  const _InstructionLine({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Text(
              number,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
