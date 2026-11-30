import 'package:flutter_test/flutter_test.dart';
import 'package:fixhome/features/customer/activity/model/repair_report_model.dart';

void main() {
  test('parses repair report fields and nested evidence', () {
    final report = RepairReportModel.fromJson({
      'order_id': 9007199254740991,
      'order_code': 'FP-9921',
      'status': 'COMPLETED',
      'technician_id': 9007199254740991,
      'final_amount': 9007199254740991,
      'work_performed': 'Replaced the drain pump',
      'completion_note': 'Tested a full wash cycle',
      'quote_items': [
        {
          'id': 9007199254740991,
          'item_type': 'PART',
          'item_name': 'Drain pump',
          'quantity': 1073741824,
          'min_unit_price': 9007199254740991,
          'max_unit_price': 9007199254740991,
        },
      ],
      'acceptance_media': [
        {
          'id': 9007199254740991,
          'media_url': 'https://example.com/evidence.jpg',
          'media_type': 'IMAGE',
        },
      ],
      'warranty_duration_days': 1073741824,
      'pending_acceptance_at': '2026-11-30T17:38:27.631Z',
      'completed_at': '2026-11-30T17:38:27.631Z',
      'warranty_start_at': '2026-11-30T17:38:27.631Z',
      'warranty_end_at': '2026-11-30T17:38:27.631Z',
    });

    expect(report.orderId, 9007199254740991);
    expect(report.orderCode, 'FP-9921');
    expect(report.status, 'COMPLETED');
    expect(report.technicianId, 9007199254740991);
    expect(report.finalAmount, 9007199254740991);
    expect(report.workPerformed, 'Replaced the drain pump');
    expect(report.completionNote, 'Tested a full wash cycle');
    expect(report.quoteItems.single.id, 9007199254740991);
    expect(report.quoteItems.single.quantity, 1073741824);
    expect(report.acceptanceMedia.single.mediaUrl, isNotEmpty);
    expect(report.acceptanceMedia.single.mediaType, 'IMAGE');
    expect(report.warrantyDurationDays, 1073741824);
    expect(report.completedAt, DateTime.utc(2026, 11, 30, 17, 38, 27, 631));
  });
}
