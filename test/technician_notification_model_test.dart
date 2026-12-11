import 'package:fixhome/features/technician/notification/model/technician_notification_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses wallet deposit success notification references', () {
    final notification = TechnicianNotificationModel.fromJson({
      'id': 9001,
      'account_id': 321,
      'type': 'WALLET_DEPOSIT_SUCCEEDED',
      'title': 'Nạp tiền vào ví thành công',
      'body': 'Giao dịch nạp 100000 VND đã được xác nhận.',
      'reference_type': 'DEPOSIT',
      'reference_id': 123,
      'is_read': false,
      'created_at': '2026-12-03T10:20:30+07:00',
      'read_at': null,
    });

    expect(notification.type, 'WALLET_DEPOSIT_SUCCEEDED');
    expect(notification.referenceType, 'DEPOSIT');
    expect(notification.referenceId, 123);
  });
}
