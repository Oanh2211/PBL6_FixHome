import 'package:fixhome/features/technician/account/wallet/model/technician_wallet_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses wallet balance and withdrawal eligibility fields', () {
    final wallet = TechnicianWalletModel.fromJson({
      'wallet_id': 9,
      'technician_id': 21,
      'available_balance': 850000,
      'held_for_payout': 100000,
      'receivable_fee_balance': 0,
      'warranty_exposure_ready': true,
      'active_warranty_exposure': 0,
      'required_warranty_reserve': 200000,
      'assignment_min_threshold': 200000,
      'max_withdrawable': 650000,
      'eligible_for_new_orders': true,
      'updated_at': '2026-12-03T04:51:36.795Z',
    });

    expect(wallet.availableBalance, 850000);
    expect(wallet.maxWithdrawable, 650000);
    expect(wallet.warrantyExposureReady, isTrue);
  });

  test('rejects wallet responses missing the available balance', () {
    expect(
      () => TechnicianWalletModel.fromJson({
        'wallet_id': 9,
        'max_withdrawable': 0,
      }),
      throwsFormatException,
    );
  });

  test('accepts null withdrawal limits for a wallet that is not eligible', () {
    final wallet = TechnicianWalletModel.fromJson({
      'wallet_id': 1,
      'technician_id': 1,
      'available_balance': 580000,
      'held_for_payout': 10000,
      'receivable_fee_balance': 0,
      'warranty_exposure_ready': false,
      'active_warranty_exposure': 0,
      'required_warranty_reserve': null,
      'assignment_min_threshold': null,
      'max_withdrawable': null,
      'eligible_for_new_orders': false,
      'ineligibility_reason': 'WARRANTY_EXPOSURE_NOT_READY',
      'updated_at': '2026-12-01T12:01:57.763524Z',
    });

    expect(wallet.availableBalance, 580000);
    expect(wallet.maxWithdrawable, 0);
    expect(wallet.requiredWarrantyReserve, 0);
    expect(wallet.warrantyExposureReady, isFalse);
  });

  test('parses a succeeded deposit status without payment code fields', () {
    final deposit = TechnicianWalletDeposit.fromJson({
      'deposit_id': 6,
      'amount': 10000,
      'currency': 'VND',
      'status': 'SUCCEEDED',
      'checkout_url': null,
      'qr_code': null,
      'expires_at': '2026-12-03T08:31:08.381739Z',
    });

    expect(deposit.status, 'SUCCEEDED');
    expect(deposit.checkoutUrl, isEmpty);
    expect(deposit.qrCode, isEmpty);
  });

  test('requires a payment code when parsing a newly created deposit', () {
    expect(
      () => TechnicianWalletDeposit.fromJson({
        'deposit_id': 6,
        'amount': 10000,
        'currency': 'VND',
        'status': 'PENDING',
        'checkout_url': null,
        'qr_code': null,
        'expires_at': '2026-12-03T08:31:08.381739Z',
      }, requirePaymentCode: true),
      throwsFormatException,
    );
  });

  test(
    'uses the held delta when a transaction does not change available funds',
    () {
      final transaction = TechnicianWalletTransaction.fromJson({
        'id': 14,
        'wallet_id': 9,
        'status': 'SUCCEEDED',
        'ledger_status': 'SUCCEEDED',
        'amount': 200000,
        'available_delta': 0,
        'held_delta': -200000,
      });

      expect(transaction.displayDelta, -200000);
    },
  );

  test('parses the updated transaction response and classifies deposits', () {
    final transaction = TechnicianWalletTransaction.fromJson({
      'transaction_key': 'DEPOSIT-12',
      'source_type': 'DEPOSIT',
      'source_id': 12,
      'operation_type': 'DEPOSIT',
      'transaction_type': 'DEPOSIT',
      'status': 'SUCCEEDED',
      'status_detail': 'SUCCEEDED',
      'ledger_status': 'SUCCEEDED',
      'amount': 50000,
      'currency': 'VND',
      'description': 'Nạp ví qua payOS',
      'created_at': '2026-12-03T09:00:00+07:00',
      'completed_at': '2026-12-03T09:01:00+07:00',
    });

    expect(transaction.transactionKey, 'DEPOSIT-12');
    expect(transaction.sourceId, 12);
    expect(transaction.statusDetail, 'SUCCEEDED');
    expect(transaction.ledgerStatus, 'SUCCEEDED');
    expect(transaction.isSuccessful, isTrue);
    expect(transaction.displayDelta, 50000);
  });

  test('does not count pending or failed deposits as wallet credits', () {
    final pendingDeposit = TechnicianWalletTransaction.fromJson({
      'transaction_key': 'DEPOSIT-10',
      'source_type': 'DEPOSIT',
      'operation_type': 'DEPOSIT',
      'transaction_type': 'DEPOSIT',
      'status': 'RECONCILIATION_REQUIRED',
      'status_detail': 'RECONCILIATION_REQUIRED',
      'amount': 50000,
      'currency': 'VND',
    });
    final failedDeposit = TechnicianWalletTransaction.fromJson({
      'transaction_key': 'DEPOSIT-11',
      'source_type': 'DEPOSIT',
      'operation_type': 'DEPOSIT',
      'transaction_type': 'DEPOSIT',
      'status': 'EXPIRED',
      'status_detail': 'EXPIRED',
      'amount': 50000,
      'currency': 'VND',
    });

    expect(pendingDeposit.isSuccessful, isFalse);
    expect(pendingDeposit.displayDelta, 0);
    expect(failedDeposit.isSuccessful, isFalse);
    expect(failedDeposit.displayDelta, 0);
  });

  test('parses a wrapped pageable transaction response', () {
    final page = TechnicianWalletTransactionPage.fromResponse(
      {
        'data': {
          'content': [
            {
              'transaction_key': 'WITHDRAWAL-7',
              'source_type': 'WITHDRAWAL',
              'source_id': 7,
              'operation_type': 'WITHDRAWAL',
              'transaction_type': 'WITHDRAWAL',
              'status': 'PENDING',
              'status_detail': 'AWAITING_ADMIN',
              'ledger_status': null,
              'amount': 20000,
              'currency': 'VND',
              'description': 'Yêu cầu rút tiền ví',
              'created_at': '2026-12-03T10:00:00+07:00',
              'completed_at': null,
            },
          ],
          'page': 0,
          'page_size': 20,
          'total_elements': 1,
          'total_pages': 1,
          'first': true,
          'last': true,
        },
      },
      requestedPage: 0,
      requestedPageSize: 20,
    );

    expect(page.content, hasLength(1));
    expect(page.content.single.displayDelta, 0);
    expect(page.isLast, isTrue);
  });
}
