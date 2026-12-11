import 'package:fixhome/features/customer/account/support/model/support_ticket_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('SupportTicketModel parses ticket, evidence, and public history', () {
    final ticket = SupportTicketModel.fromJson({
      'id': 42,
      'ticket_code': 'SUP-42',
      'requester_role': 'CUSTOMER',
      'request_type': 'SUPPORT',
      'category': 'WALLET_ESCROW',
      'subject': 'Wallet balance',
      'content': 'My escrow balance is missing.',
      'order_id': 9,
      'order_code': 'ORD-9',
      'status': 'IN_PROGRESS',
      'resolution': 'Balance updated.',
      'media': [
        {
          'media_id': 11,
          'media_type': 'IMAGE',
          'file_url': 'https://example.test/evidence.jpg',
          'mime_type': 'image/jpeg',
          'created_at': '2026-12-11T08:55:57.667Z',
        },
      ],
      'history': [
        {
          'id': 5,
          'status': 'IN_PROGRESS',
          'actor_role': 'ADMIN',
          'public_note': 'We are checking the transaction.',
          'created_at': '2026-12-11T08:55:57.667Z',
        },
      ],
      'created_at': '2026-12-11T08:55:57.667Z',
      'updated_at': '2026-12-11T08:56:57.667Z',
      'resolved_at': null,
    });

    expect(ticket.id, 42);
    expect(ticket.ticketCode, 'SUP-42');
    expect(ticket.category, 'WALLET_ESCROW');
    expect(ticket.orderId, 9);
    expect(ticket.media.single.mediaId, 11);
    expect(ticket.media.single.createdAt, isNotNull);
    expect(
      ticket.history.single.publicNote,
      'We are checking the transaction.',
    );
    expect(ticket.history.single.createdAt, isNotNull);
    expect(ticket.createdAt, isNotNull);
    expect(ticket.resolvedAt, isNull);
  });
}
