import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

String formatWalletMoney(BuildContext context, num amount) {
  return NumberFormat.currency(
    locale: context.locale.toString(),
    symbol: '₫',
    decimalDigits: 0,
  ).format(amount);
}
