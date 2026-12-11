import 'package:fixhome/features/technician/home/quote/model/technician_quote_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'home quote section considers only unanswered invitations as pending',
    () {
      for (final status in ['PENDING', 'INVITED', 'NEW']) {
        final quote = TechnicianQuoteModel.fromJson({'status': status});
        expect(quote.isWaitingForTechnicianResponse, isTrue, reason: status);
      }

      for (final status in ['ACCEPTED', 'RESPONDED', 'DECLINED', 'EXPIRED']) {
        final quote = TechnicianQuoteModel.fromJson({'status': status});
        expect(quote.isWaitingForTechnicianResponse, isFalse, reason: status);
      }
    },
  );
}
