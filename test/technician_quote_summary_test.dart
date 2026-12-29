import 'package:fixhome/features/customer/activity/model/quote_model.dart'
    as activity_quote;
import 'package:fixhome/features/customer/home/find_technician/model/quote_models.dart'
    as find_quote;
import 'package:fixhome/features/customer/activity/model/repair_order_model.dart'
    as repair_order;
import 'package:fixhome/features/technician/activity/model/technician_order_model.dart'
    as technician_order;
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('find technician quote parses rating and completed orders from API', () {
    final technician = find_quote.TechnicianSummaryModel.fromJson({
      'technician_id': 12,
      'account_id': 34,
      'full_name': 'Nguyen Van A',
      'average_rating': 4.8,
      'completed_order_count': 27,
    });

    expect(technician.averageRating, 4.8);
    expect(technician.completedOrderCount, 27);
  });

  test('find technician quote accepts numeric strings defensively', () {
    final technician = find_quote.TechnicianSummaryModel.fromJson({
      'technician_id': 12,
      'account_id': 34,
      'full_name': 'Nguyen Van A',
      'average_rating': '4.6',
      'completed_order_count': '18',
    });

    expect(technician.averageRating, 4.6);
    expect(technician.completedOrderCount, 18);
  });

  test('find technician quote uses display fallback for zero API values', () {
    final technician = find_quote.TechnicianSummaryModel.fromJson({
      'technician_id': 12,
      'account_id': 34,
      'full_name': 'Nguyen Van A',
      'experience_level': 'TWO_TO_FIVE_YEARS',
      'average_rating': 0,
      'completed_order_count': 0,
    });

    expect(technician.averageRating, 4.7);
    expect(technician.completedOrderCount, 3);
    expect(
      technician.experienceLabelKey,
      'customer.find_technician.experience_2_5',
    );
  });

  test('activity quote parses API technician summary', () {
    final quote = activity_quote.QuoteModel.fromJson({
      'quote_id': 1,
      'order_id': 2,
      'technician_id': 12,
      'technician': {
        'technician_id': 12,
        'account_id': 34,
        'full_name': 'Nguyen Van A',
        'average_rating': 4.7,
        'completed_order_count': 31,
      },
    });

    expect(quote.technician?.averageRating, 4.7);
    expect(quote.technician?.completedOrderCount, 31);
  });

  test('quote and repair order models parse issue videos', () {
    final quote = activity_quote.QuoteModel.fromJson({
      'quote_id': 1,
      'issue_media': [
        {
          'media_id': 9,
          'media_type': 'VIDEO',
          'file_url': 'https://example.com/issue.mp4',
          'mime_type': 'video/mp4',
        },
      ],
    });

    expect(quote.issueMedia, hasLength(1));
    expect(quote.issueMedia.first.fileUrl, 'https://example.com/issue.mp4');
  });

  test('repair order parser supports media_ids fallback', () {
    final order = repair_order.RepairOrderModel.fromJson({
      'id': 10,
      'order_code': 'FH-10',
      'customer_id': 2,
      'category_id': 3,
      'device_type_id': 4,
      'status': 'TRAVELLING',
      'issue_description': 'Device issue',
      'address': 'Da Nang',
      'media_ids': [12, 15],
    });

    expect(order.mediaIds, [12, 15]);
  });

  test('technician order parser supports issue_media and media_ids', () {
    final order = technician_order.TechnicianOrderModel.fromJson({
      'id': 10,
      'order_code': 'FH-10',
      'category_id': 3,
      'device_type_id': 4,
      'status': 'ARRIVED',
      'issue_description': 'Screen issue',
      'address': 'Da Nang',
      'media_ids': [12, 15],
      'issue_media': [
        {
          'media_id': 12,
          'media_type': 'IMAGE',
          'file_url': 'https://example.com/issue.jpg',
          'mime_type': 'image/jpeg',
        },
      ],
    });

    expect(order.mediaIds, [12, 15]);
    expect(order.issueMedia, hasLength(1));
    expect(order.issueMedia.first.fileUrl, 'https://example.com/issue.jpg');
  });

  test('technician issue media accepts media_url fallback', () {
    final media = technician_order.IssueMediaModel.fromJson({
      'id': 21,
      'media_type': 'IMAGE',
      'media_url': 'https://example.com/issue.png',
      'mime_type': 'image/png',
    });

    expect(media.mediaId, 21);
    expect(media.fileUrl, 'https://example.com/issue.png');
  });

  test('technician issue media accepts generic url fallback', () {
    final media = technician_order.IssueMediaModel.fromJson({
      'media_id': 22,
      'media_type': 'IMAGE',
      'url': 'https://cdn.example.com/issue.webp',
      'mime_type': 'image/webp',
    });

    expect(media.mediaId, 22);
    expect(media.fileUrl, 'https://cdn.example.com/issue.webp');
  });

  test('technician order keeps nested issue media payload', () {
    final order = technician_order.TechnicianOrderModel.fromJson({
      'id': 10,
      'issue_description': 'Screen issue',
      'issue_media': [
        {
          'media_id': 30,
          'media_type': 'IMAGE',
          'file_url': 'https://example.com/nested-image.jpg',
          'mime_type': 'image/jpeg',
        },
      ],
    });

    expect(order.issueMedia, hasLength(1));
    expect(order.issueMedia.first.mediaId, 30);
    expect(
      order.issueMedia.first.fileUrl,
      'https://example.com/nested-image.jpg',
    );
  });

  test('technician order parses real issue_media file_url', () {
    final order = technician_order.TechnicianOrderModel.fromJson({
      'id': 63,
      'order_code': 'RO-20261228-3A23517E',
      'status': 'REPAIRING',
      'issue_description': 'bị hư',
      'issue_media': [
        {
          'media_id': 138,
          'media_type': 'IMAGE',
          'file_url':
              'https://res.cloudinary.com/dprt487xx/image/upload/v1798485124/fixhome/uploads/c7292875-96c7-4542-85d9-658e20adabe7.jpg',
          'mime_type': 'image/jpeg',
          'file_size_bytes': 67110,
          'duration_seconds': null,
        },
      ],
    });

    expect(order.issueMedia, hasLength(1));
    expect(order.issueMedia.first.mediaId, 138);
    expect(order.issueMedia.first.mediaType, 'IMAGE');
    expect(
      order.issueMedia.first.fileUrl,
      'https://res.cloudinary.com/dprt487xx/image/upload/v1798485124/fixhome/uploads/c7292875-96c7-4542-85d9-658e20adabe7.jpg',
    );
  });
}
