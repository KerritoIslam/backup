import 'package:intl/intl.dart';

class Currency {
  static const locale = 'en_US';
  static String get currency => NumberFormat.compactSimpleCurrency(locale: locale).currencySymbol;
}