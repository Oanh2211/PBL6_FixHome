import 'package:fixhome/features/technician/activity/model/technician_order_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('technician may cancel an assigned order before repair starts', () {
    for (final status in ['TECHNICIAN_SELECTED', 'TRAVELLING', 'ARRIVED']) {
      final order = TechnicianOrderModel.fromJson({'status': status});

      expect(order.canBeCancelledByTechnician, isTrue, reason: status);
    }
  });

  test('technician may not cancel after repair has started', () {
    final repairingOrder = TechnicianOrderModel.fromJson({
      'status': 'REPAIRING',
    });
    final startedOrder = TechnicianOrderModel.fromJson({
      'status': 'ARRIVED',
      'repair_started_at': '2026-12-11T11:46:37.672Z',
    });

    expect(repairingOrder.canBeCancelledByTechnician, isFalse);
    expect(startedOrder.canBeCancelledByTechnician, isFalse);
  });
}
