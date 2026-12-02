import 'package:fixhome/features/customer/activity/model/customer_review_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses an existing customer review', () {
    final review = CustomerReviewModel.fromJson({
      'rating': 4,
      'comment': 'Very good service',
      'created_at': '2026-12-02T07:34:21.587Z',
    });

    expect(review.rating, 4);
    expect(review.comment, 'Very good service');
    expect(review.createdAt, DateTime.utc(2026, 12, 2, 7, 34, 21, 587));
  });

  test('rejects a rating outside the supported range', () {
    expect(
      () => CustomerReviewModel.fromJson({'rating': 0, 'comment': ''}),
      throwsFormatException,
    );
  });
}
