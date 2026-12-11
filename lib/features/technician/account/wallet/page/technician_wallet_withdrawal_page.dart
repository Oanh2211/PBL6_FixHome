import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fixhome/common/constants/app_color.dart';
import 'package:fixhome/features/technician/account/bank_account/api/technician_bank_account_api.dart';
import 'package:fixhome/features/technician/account/bank_account/model/technician_bank_account_model.dart';
import 'package:fixhome/features/technician/account/bank_account/page/technician_bank_accounts_page.dart';
import 'package:fixhome/features/technician/account/wallet/api/technician_wallet_api.dart';
import 'package:fixhome/features/technician/account/wallet/model/technician_wallet_model.dart';
import 'package:fixhome/features/technician/account/wallet/page/wallet_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TechnicianWalletWithdrawalPage extends StatefulWidget {
  const TechnicianWalletWithdrawalPage({super.key});

  @override
  State<TechnicianWalletWithdrawalPage> createState() =>
      _TechnicianWalletWithdrawalPageState();
}

class _TechnicianWalletWithdrawalPageState
    extends State<TechnicianWalletWithdrawalPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _walletApi = TechnicianWalletApi();
  final _bankAccountApi = TechnicianBankAccountApi();
  TechnicianWalletModel? _wallet;
  List<TechnicianBankAccountModel> _verifiedAccounts = const [];
  int? _selectedAccountId;
  bool _isLoading = true;
  bool _hasLoadError = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _hasLoadError = false;
    });
    try {
      final result = await Future.wait<dynamic>([
        _walletApi.getWallet(),
        _bankAccountApi.getBankAccounts(),
      ]);
      if (!mounted) return;
      final wallet = result[0] as TechnicianWalletModel;
      final accounts = (result[1] as List<TechnicianBankAccountModel>)
          .where((account) => account.verified)
          .toList();
      setState(() {
        _wallet = wallet;
        _verifiedAccounts = accounts;
        _selectedAccountId =
            accounts.any((account) => account.id == _selectedAccountId)
            ? _selectedAccountId
            : accounts.isEmpty
            ? null
            : accounts.first.id;
        _isLoading = false;
      });
    } on DioException {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasLoadError = true;
      });
    } on FormatException {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasLoadError = true;
      });
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    final bankAccountId = _selectedAccountId!;
    final amount = int.parse(_amountController.text.trim());
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'technician.account.wallet.withdraw_confirm_title'.tr(),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'technician.account.wallet.withdraw_confirm_message'.tr(
            args: [formatWalletMoney(context, amount)],
          ),
          style: const TextStyle(color: AppColors.textSecondary, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('common.cancel'.tr()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: Text('common.confirm'.tr()),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isSubmitting = true);
    try {
      final withdrawal = await _walletApi.createWithdrawal(
        amount: amount,
        bankAccountId: bankAccountId,
      );
      if (!mounted) return;
      final refreshed = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => _WithdrawalStatusPage(
            withdrawal: withdrawal,
            api: _walletApi,
            account: _verifiedAccounts.firstWhere(
              (account) => account.id == bankAccountId,
            ),
          ),
        ),
      );
      if (!mounted) return;
      Navigator.pop(context, refreshed ?? true);
    } on DioException {
      if (!mounted) return;
      _showMessage('technician.account.wallet.withdraw_error'.tr());
    } on FormatException {
      if (!mounted) return;
      _showMessage('technician.account.wallet.withdraw_error'.tr());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _openBankAccounts() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const TechnicianBankAccountsPage()),
    );
    if (mounted) await _loadData();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: Text(
          'technician.account.wallet.withdraw_title'.tr(),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : _hasLoadError
          ? _WithdrawalLoadError(onRetry: _loadData)
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  _WithdrawalEligibilityCard(wallet: _wallet!),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'technician.account.wallet.withdraw_amount'.tr(),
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
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          textInputAction: TextInputAction.done,
                          decoration: _inputDecoration().copyWith(
                            prefixText: '₫ ',
                            prefixStyle: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          validator: (value) {
                            final amount = int.tryParse(value?.trim() ?? '');
                            if (amount == null || amount <= 0) {
                              return 'technician.account.wallet.amount_invalid'
                                  .tr();
                            }
                            if (amount > _wallet!.maxWithdrawable) {
                              return 'technician.account.wallet.amount_over_limit'
                                  .tr(
                                    args: [
                                      formatWalletMoney(
                                        context,
                                        _wallet!.maxWithdrawable,
                                      ),
                                    ],
                                  );
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceMuted,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.account_balance_wallet_outlined,
                                color: AppColors.primary,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'technician.account.wallet.max_withdrawable'
                                      .tr(),
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Text(
                                formatWalletMoney(
                                  context,
                                  _wallet!.maxWithdrawable,
                                ),
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(16),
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
                              Icons.account_balance_outlined,
                              color: AppColors.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'technician.account.wallet.bank_account'.tr(),
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: _openBankAccounts,
                              child: Text(
                                'technician.account.wallet.manage'.tr(),
                              ),
                            ),
                          ],
                        ),
                        if (_verifiedAccounts.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              'technician.account.wallet.no_verified_bank'.tr(),
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                                height: 1.45,
                              ),
                            ),
                          )
                        else
                          DropdownButtonFormField<int>(
                            initialValue: _selectedAccountId,
                            decoration: _inputDecoration(),
                            items: _verifiedAccounts
                                .map(
                                  (account) => DropdownMenuItem(
                                    value: account.id,
                                    child: Text(
                                      '${TechnicianBankOption.displayNameFor(account.bankCode)} · ${account.maskedAccountNumber}',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: _isSubmitting
                                ? null
                                : (value) => setState(
                                    () => _selectedAccountId = value,
                                  ),
                            validator: (value) => value == null
                                ? 'technician.account.wallet.bank_required'.tr()
                                : null,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: _isLoading || _hasLoadError
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _canSubmit ? _submit : null,
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.south_west_rounded),
                    label: Text(
                      'technician.account.wallet.withdraw_submit'.tr(),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppColors.divider,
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

  bool get _canSubmit =>
      !_isSubmitting &&
      _wallet != null &&
      _wallet!.warrantyExposureReady &&
      _wallet!.maxWithdrawable > 0 &&
      _verifiedAccounts.isNotEmpty;

  InputDecoration _inputDecoration() => InputDecoration(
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

class _WithdrawalEligibilityCard extends StatelessWidget {
  final TechnicianWalletModel wallet;

  const _WithdrawalEligibilityCard({required this.wallet});

  @override
  Widget build(BuildContext context) {
    final eligible = wallet.warrantyExposureReady;
    final stateColor = eligible ? AppColors.success : AppColors.error;
    return Container(
      padding: const EdgeInsets.all(16),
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
              Icon(
                eligible ? Icons.verified_rounded : Icons.warning_rounded,
                color: stateColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  eligible
                      ? 'technician.account.wallet.withdraw_eligible'.tr()
                      : 'technician.account.wallet.withdraw_ineligible'.tr(),
                  style: TextStyle(
                    color: stateColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _EligibilityRow(
            label: 'technician.account.wallet.available_balance'.tr(),
            value: formatWalletMoney(context, wallet.availableBalance),
          ),
          const SizedBox(height: 8),
          _EligibilityRow(
            label: 'technician.account.wallet.warranty_reserve'.tr(),
            value: formatWalletMoney(context, wallet.requiredWarrantyReserve),
          ),
          const SizedBox(height: 8),
          _EligibilityRow(
            label: 'technician.account.wallet.max_withdrawable'.tr(),
            value: formatWalletMoney(context, wallet.maxWithdrawable),
            emphasize: true,
          ),
          if (!eligible) ...[
            const SizedBox(height: 10),
            Text(
              'technician.account.wallet.withdraw_ineligible_help'.tr(),
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EligibilityRow extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasize;

  const _EligibilityRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: emphasize ? AppColors.primary : AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _WithdrawalLoadError extends StatelessWidget {
  final VoidCallback onRetry;

  const _WithdrawalLoadError({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: AppColors.error,
              size: 42,
            ),
            const SizedBox(height: 12),
            Text(
              'technician.account.wallet.load_error'.tr(),
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text('common.retry'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}

class _WithdrawalStatusPage extends StatefulWidget {
  final TechnicianWalletWithdrawal withdrawal;
  final TechnicianWalletApi api;
  final TechnicianBankAccountModel account;

  const _WithdrawalStatusPage({
    required this.withdrawal,
    required this.api,
    required this.account,
  });

  @override
  State<_WithdrawalStatusPage> createState() => _WithdrawalStatusPageState();
}

class _WithdrawalStatusPageState extends State<_WithdrawalStatusPage> {
  late TechnicianWalletWithdrawal _withdrawal;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _withdrawal = widget.withdrawal;
  }

  Future<void> _refreshStatus() async {
    setState(() => _isRefreshing = true);
    try {
      final latest = await widget.api.getWithdrawal(_withdrawal.withdrawalId);
      if (mounted) setState(() => _withdrawal = latest);
    } on DioException {
      if (mounted) _showError();
    } on FormatException {
      if (mounted) _showError();
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  void _showError() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('technician.account.wallet.status_check_error'.tr()),
        backgroundColor: AppColors.error,
      ),
    );
  }

  String _statusLabel(BuildContext context) {
    final status = _withdrawal.status.toLowerCase();
    if (status.contains('complete') || status == 'success') {
      return 'technician.account.wallet.status_completed'.tr();
    }
    if (status.contains('pending') || status.contains('processing')) {
      return 'technician.account.wallet.status_pending'.tr();
    }
    if (status.contains('fail') || status.contains('reject')) {
      return 'technician.account.wallet.status_failed'.tr();
    }
    return _withdrawal.status.replaceAll('_', ' ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: Text(
          'technician.account.wallet.withdraw_title'.tr(),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  color: AppColors.success,
                  size: 54,
                ),
                const SizedBox(height: 12),
                Text(
                  'technician.account.wallet.withdraw_requested'.tr(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  formatWalletMoney(context, _withdrawal.amount),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 18),
                _EligibilityRow(
                  label: 'technician.account.wallet.bank_account'.tr(),
                  value:
                      '${TechnicianBankOption.displayNameFor(widget.account.bankCode)} ${widget.account.maskedAccountNumber}',
                ),
                const SizedBox(height: 10),
                _EligibilityRow(
                  label: 'technician.account.wallet.status'.tr(),
                  value: _statusLabel(context),
                ),
                const SizedBox(height: 10),
                _EligibilityRow(
                  label: 'technician.account.wallet.request_id'.tr(),
                  value: '#${_withdrawal.withdrawalId}',
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 48,
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _isRefreshing ? null : _refreshStatus,
                  icon: _isRefreshing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        )
                      : const Icon(Icons.refresh_rounded),
                  label: Text('technician.account.wallet.check_status'.tr()),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'common.back'.tr(),
                    style: const TextStyle(fontWeight: FontWeight.w700),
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
