import 'package:fixhome/features/technician/account/support/model/technician_support_ticket_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses technician ticket response, evidence, and history', () {
    final ticket = TechnicianSupportTicketModel.fromJson({
      'id': 42,
      'ticket_code': 'SUP-42',
      'requester_role': 'TECHNICIAN',
      'request_type': 'SUPPORT',
      'category': 'WALLET_ESCROW',
      'subject': 'Commission balance',
      'content': 'The commission balance has not updated.',
      'order_id': 9,
      'order_code': 'ORD-9',
      'status': 'IN_PROGRESS',
      'resolution': 'The transaction was reconciled.',
      'media': [
        {
          'media_id': 11,
          'media_type': 'IMAGE',
          'file_url': 'https://example.test/evidence.jpg',
          'mime_type': 'image/jpeg',
          'created_at': '2026-12-11T11:26:11.032Z',
        },
      ],
      'history': [
        {
          'id': 5,
          'status': 'IN_PROGRESS',
          'actor_role': 'ADMIN',
          'public_note': 'We are checking the transaction.',
          'created_at': '2026-12-11T11:26:11.032Z',
        },
      ],
      'created_at': '2026-12-11T11:26:11.032Z',
      'updated_at': '2026-12-11T11:27:11.032Z',
      'resolved_at': null,
    });

    expect(ticket.id, 42);
    expect(ticket.ticketCode, 'SUP-42');
    expect(ticket.requesterRole, 'TECHNICIAN');
    expect(ticket.requestType, 'SUPPORT');
    expect(ticket.category, 'WALLET_ESCROW');
    expect(ticket.orderId, 9);
    expect(ticket.orderCode, 'ORD-9');
    expect(ticket.media.single.mediaId, 11);
    expect(
      ticket.history.single.publicNote,
      'We are checking the transaction.',
    );
    expect(ticket.createdAt, isNotNull);
    expect(ticket.resolvedAt, isNull);
  });
}
