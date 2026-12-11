import 'package:fixhome/features/technician/activity/warranty/model/warranty_request_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TechnicianWarrantyRequestModel.fromJson', () {
    test('reads repair and warranty dates from the order snapshot', () {
      final request = TechnicianWarrantyRequestModel.fromJson({
        'id': 42,
        'assignment_type': 'ORIGINAL_TECHNICIAN',
        'assignment_status': 'ACKNOWLEDGED',
        'order_snapshot': {
          'order_id': 17,
          'order_code': 'FH-17',
          'status': 'COMPLETED',
          'issue_description': 'Washer stopped spinning',
          'customer_note': 'Call before arrival',
          'final_amount': 1250000,
          'diagnosis': 'Drain pump failure',
          'work_performed': 'Replaced drain pump',
          'completion_note': 'Test cycle completed',
          'scheduled_at': '2026-12-09T08:30:00Z',
          'pending_acceptance_at': '2026-12-10T08:00:00Z',
          'completed_at': '2026-12-10T08:30:00Z',
          'warranty_start_at': '2026-12-10T08:30:00Z',
          'warranty_end_at': '2027-01-09T08:30:00Z',
        },
        'assignment_history': [
          {
            'id': 3,
            'technician_id': 9,
            'assignment_type': 'ORIGINAL_TECHNICIAN',
            'action': 'ASSIGNED',
            'actor_role': 'SYSTEM',
            'reason': 'Original technician',
            'created_at': '2026-12-11T08:30:00Z',
          },
        ],
        'acceptance_media': [
          {
            'media_id': 88,
            'media_type': 'IMAGE',
            'file_url': 'https://example.com/acceptance.jpg',
            'mime_type': 'image/jpeg',
          },
        ],
      });

      expect(request.orderId, 17);
      expect(request.orderCode, 'FH-17');
      expect(request.orderSnapshotStatus, 'COMPLETED');
      expect(request.orderSnapshot.issueDescription, 'Washer stopped spinning');
      expect(request.orderSnapshot.customerNote, 'Call before arrival');
      expect(request.orderSnapshot.finalAmount, 1250000);
      expect(request.orderSnapshot.diagnosis, 'Drain pump failure');
      expect(request.orderSnapshot.workPerformed, 'Replaced drain pump');
      expect(request.orderSnapshot.completionNote, 'Test cycle completed');
      expect(
        request.orderSnapshot.scheduledAt,
        DateTime.parse('2026-12-09T08:30:00Z').toLocal(),
      );
      expect(
        request.completedAt,
        DateTime.parse('2026-12-10T08:30:00Z').toLocal(),
      );
      expect(
        request.warrantyStartAt,
        DateTime.parse('2026-12-10T08:30:00Z').toLocal(),
      );
      expect(
        request.warrantyEndAt,
        DateTime.parse('2027-01-09T08:30:00Z').toLocal(),
      );
      expect(request.assignmentHistory, hasLength(1));
      expect(request.assignmentHistory.single.action, 'ASSIGNED');
      expect(request.acceptanceMedia, hasLength(1));
      expect(
        request.acceptanceMedia.single.fileUrl,
        'https://example.com/acceptance.jpg',
      );
    });

    test('uses the top-level completion date before snapshot fallback', () {
      final request = TechnicianWarrantyRequestModel.fromJson({
        'id': 42,
        'order_snapshot': {
          'completed_at': '2026-12-10T08:30:00Z',
          'warranty_start_at': '2026-12-10T08:30:00Z',
        },
        'completed_at': '2026-12-12T08:30:00Z',
        'warranty_start_at': '2026-12-12T08:30:00Z',
      });

      expect(
        request.completedAt,
        DateTime.parse('2026-12-12T08:30:00Z').toLocal(),
      );
      expect(
        request.warrantyStartAt,
        DateTime.parse('2026-12-12T08:30:00Z').toLocal(),
      );
    });
  });
}
