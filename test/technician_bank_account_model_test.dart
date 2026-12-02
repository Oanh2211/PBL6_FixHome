import 'package:fixhome/features/technician/account/bank_account/model/technician_bank_account_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses a masked linked bank account', () {
    final account = TechnicianBankAccountModel.fromJson({
      'id': 12,
      'bank_code': 'MB',
      'masked_account_number': '0388 **** 8826',
      'account_holder': 'TRAN DINH TOAN',
      'verified': true,
      'created_at': '2026-12-02T08:23:01.641Z',
    });

    expect(account.id, 12);
    expect(account.bankCode, 'MB');
    expect(account.maskedAccountNumber, '0388 **** 8826');
    expect(account.accountHolder, 'TRAN DINH TOAN');
    expect(account.verified, isTrue);
    expect(account.createdAt, DateTime.utc(2026, 12, 2, 8, 23, 1, 641));
  });

  test('resolves known bank names and preserves unknown bank codes', () {
    expect(TechnicianBankOption.displayNameFor('TCB'), 'Techcombank');
    expect(TechnicianBankOption.displayNameFor('CUSTOM'), 'CUSTOM');
  });

  test('rejects invalid bank account records', () {
    expect(
      () => TechnicianBankAccountModel.fromJson({'id': 'invalid'}),
      throwsFormatException,
    );
  });
}
