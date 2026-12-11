import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fixhome/common/constants/app_color.dart';
import 'package:fixhome/features/technician/account/wallet/api/technician_wallet_api.dart';
import 'package:fixhome/features/technician/account/wallet/model/technician_wallet_model.dart';
import 'package:fixhome/features/technician/account/wallet/page/technician_wallet_deposit_page.dart';
import 'package:fixhome/features/technician/account/wallet/page/technician_wallet_withdrawal_page.dart';
import 'package:fixhome/features/technician/account/wallet/page/wallet_format.dart';
import 'package:flutter/material.dart';

class TechnicianWalletPage extends StatefulWidget {
  const TechnicianWalletPage({super.key});

  @override
  State<TechnicianWalletPage> createState() => _TechnicianWalletPageState();
}

class _TechnicianWalletPageState extends State<TechnicianWalletPage> {
  final TechnicianWalletApi _api = TechnicianWalletApi();
  TechnicianWalletModel? _wallet;
  final List<TechnicianWalletTransaction> _transactions = [];
  int _nextPage = 0;
  bool _isLoading = true;
  bool _hasLoadError = false;
  bool _isLoadingMore = false;
  bool _isLastPage = false;
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _loadWallet();
  }

  Future<void> _loadWallet() async {
    setState(() {
      _isLoading = true;
      _hasLoadError = false;
    });
    try {
      final result = await Future.wait<dynamic>([
        _api.getWallet(),
        _api.getTransactions(),
      ]);
      if (!mounted) return;
      final wallet = result[0] as TechnicianWalletModel;
      final page = result[1] as TechnicianWalletTransactionPage;
      setState(() {
        _wallet = wallet;
        _transactions
          ..clear()
          ..addAll(page.content);
        _nextPage = page.page + 1;
        _isLastPage = page.isLast || page.content.isEmpty;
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

  Future<void> _loadMore() async {
    if (_isLoadingMore || _isLastPage) return;
    setState(() => _isLoadingMore = true);
    try {
      final page = await _api.getTransactions(page: _nextPage);
      if (!mounted) return;
      setState(() {
        _transactions.addAll(page.content);
        _nextPage = page.page + 1;
        _isLastPage = page.isLast || page.content.isEmpty;
        _isLoadingMore = false;
      });
    } on DioException {
      if (!mounted) return;
      setState(() => _isLoadingMore = false);
      _showMessage('technician.account.wallet.transaction_load_error'.tr());
    } on FormatException {
      if (!mounted) return;
      setState(() => _isLoadingMore = false);
      _showMessage('technician.account.wallet.transaction_load_error'.tr());
    }
  }

  Future<void> _openDeposit() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const TechnicianWalletDepositPage()),
    );
    if (changed == true && mounted) await _loadWallet();
  }

  Future<void> _openWithdrawal() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const TechnicianWalletWithdrawalPage()),
    );
    if (changed == true && mounted) await _loadWallet();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  List<TechnicianWalletTransaction> get _visibleTransactions {
    switch (_filter) {
      case 'income':
        return _transactions
            .where((transaction) => transaction.displayDelta > 0)
            .toList();
      case 'expense':
        return _transactions
            .where((transaction) => transaction.displayDelta < 0)
            .toList();
      default:
        return _transactions;
    }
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
          'technician.account.wallet.title'.tr(),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : _hasLoadError
          ? _LoadError(onRetry: _loadWallet)
          : RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _loadWallet,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                children: [
                  _WalletBalanceCard(wallet: _wallet!),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _WalletActionButton(
                          icon: Icons.add_circle_outline_rounded,
                          title: 'technician.account.wallet.deposit'.tr(),
                          onPressed: _openDeposit,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _WalletActionButton(
                          icon: Icons.account_balance_outlined,
                          title: 'technician.account.wallet.withdraw'.tr(),
                          onPressed: _openWithdrawal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      const Icon(
                        Icons.receipt_long_rounded,
                        size: 20,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'technician.account.wallet.transactions'.tr(),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _TransactionFilters(
                    selected: _filter,
                    onChanged: (value) => setState(() => _filter = value),
                  ),
                  const SizedBox(height: 12),
                  if (_visibleTransactions.isEmpty)
                    _EmptyTransactions()
                  else
                    ..._visibleTransactions.map(
                      (transaction) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _TransactionCard(transaction: transaction),
                      ),
                    ),
                  if (!_isLastPage)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: OutlinedButton(
                        onPressed: _isLoadingMore ? null : _loadMore,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          minimumSize: const Size.fromHeight(48),
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isLoadingMore
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary,
                                ),
                              )
                            : Text('technician.account.wallet.load_more'.tr()),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _WalletBalanceCard extends StatelessWidget {
  final TechnicianWalletModel wallet;

  const _WalletBalanceCard({required this.wallet});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'technician.account.wallet.available_balance'.tr(),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.82),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatWalletMoney(context, wallet.availableBalance),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.2,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.2)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _BalanceDetail(
                  label: 'technician.account.wallet.held'.tr(),
                  amount: wallet.heldForPayout,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _BalanceDetail(
                  label: 'technician.account.wallet.withdrawable'.tr(),
                  amount: wallet.maxWithdrawable,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BalanceDetail extends StatelessWidget {
  final String label;
  final double amount;

  const _BalanceDetail({required this.label, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.76),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          formatWalletMoney(context, amount),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _WalletActionButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onPressed;

  const _WalletActionButton({
    required this.icon,
    required this.title,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        backgroundColor: AppColors.surface,
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

class _TransactionFilters extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const _TransactionFilters({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final filters = {
      'all': 'technician.account.wallet.filter_all'.tr(),
      'income': 'technician.account.wallet.filter_income'.tr(),
      'expense': 'technician.account.wallet.filter_expense'.tr(),
    };
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.entries.map((entry) {
          final isSelected = selected == entry.key;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(entry.value),
              selected: isSelected,
              onSelected: (_) => onChanged(entry.key),
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.surface,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              side: BorderSide(
                color: isSelected ? AppColors.primary : AppColors.border,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              showCheckmark: false,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  final TechnicianWalletTransaction transaction;

  const _TransactionCard({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final delta = transaction.displayDelta;
    final isIncome = delta > 0;
    final isExpense = delta < 0;
    final isUnsuccessful =
        transaction.status.toUpperCase() == 'FAILED' ||
        transaction.status.toUpperCase() == 'EXPIRED';
    final amount = transaction.amount;
    final color = isUnsuccessful
        ? AppColors.error
        : !transaction.isSuccessful
        ? AppColors.textSecondary
        : isIncome
        ? AppColors.success
        : isExpense
        ? AppColors.error
        : AppColors.primary;
    final amountPrefix = isIncome
        ? '+'
        : isExpense
        ? '-'
        : '';
    final transactionDate = transaction.createdAt == null
        ? ''
        : DateFormat(
            'dd/MM/yyyy, HH:mm',
            context.locale.toString(),
          ).format(transaction.createdAt!.toLocal());

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isUnsuccessful
                  ? Icons.error_outline_rounded
                  : !transaction.isSuccessful
                  ? Icons.schedule_rounded
                  : isIncome
                  ? Icons.south_west_rounded
                  : isExpense
                  ? Icons.north_east_rounded
                  : Icons.swap_horiz_rounded,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.description.isNotEmpty
                      ? transaction.description
                      : _transactionTypeLabel(context, transaction),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  transactionDate,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _localizedStatus(context, transaction),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isUnsuccessful
                        ? AppColors.error
                        : AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              '$amountPrefix${formatWalletMoney(context, amount)}',
              textAlign: TextAlign.end,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _transactionTypeLabel(
    BuildContext context,
    TechnicianWalletTransaction transaction,
  ) {
    final rawType = transaction.transactionType.isNotEmpty
        ? transaction.transactionType
        : transaction.operationType.isNotEmpty
        ? transaction.operationType
        : transaction.sourceType;
    final type = rawType.toLowerCase();
    if (type.contains('deposit')) {
      return 'technician.account.wallet.transaction_deposit'.tr();
    }
    if (type.contains('withdraw')) {
      return 'technician.account.wallet.transaction_withdrawal'.tr();
    }
    if (type.contains('warranty') || type.contains('reserve')) {
      return 'technician.account.wallet.transaction_reserve'.tr();
    }
    if (type.contains('earning') || type.contains('income')) {
      return 'technician.account.wallet.transaction_income'.tr();
    }
    return rawType.replaceAll('_', ' ');
  }

  String _localizedStatus(
    BuildContext context,
    TechnicianWalletTransaction transaction,
  ) {
    final statuses = [
      transaction.status,
      transaction.statusDetail,
      transaction.ledgerStatus,
    ].where((status) => status.isNotEmpty).toSet();
    return statuses.map((status) {
      switch (status.toUpperCase()) {
        case 'SUCCEEDED':
        case 'SUCCESS':
        case 'COMPLETED':
          return 'technician.account.wallet.status_completed'.tr();
        case 'PENDING':
          return 'technician.account.wallet.status_pending'.tr();
        case 'FAILED':
          return 'technician.account.wallet.status_failed'.tr();
        case 'EXPIRED':
          return 'technician.account.wallet.status_expired'.tr();
        case 'PARTIALLY_COLLECTED':
          return 'technician.account.wallet.status_partially_collected'.tr();
        case 'RECONCILIATION_REQUIRED':
          return 'technician.account.wallet.status_reconciliation_required'
              .tr();
        case 'REVIEW_REQUIRED':
          return 'technician.account.wallet.status_review_required'.tr();
        case 'AWAITING_ADMIN':
          return 'technician.account.wallet.status_awaiting_admin'.tr();
        default:
          return status.replaceAll('_', ' ').toLowerCase();
      }
    }).join(' · ');
  }
}

class _EmptyTransactions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.receipt_long_outlined,
            size: 34,
            color: AppColors.textHint,
          ),
          const SizedBox(height: 10),
          Text(
            'technician.account.wallet.empty_transactions'.tr(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  final VoidCallback onRetry;

  const _LoadError({required this.onRetry});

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
