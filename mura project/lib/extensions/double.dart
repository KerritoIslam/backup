import 'package:intl/intl.dart';

extension DoubleExtension on double {
  String oneDecimalPlace() => toXDecimalPlaces(numDecimals: 1);
  String twoDecimalPlace() => toXDecimalPlaces(numDecimals: 2);

  String toXDecimalPlaces(
      {required int numDecimals,
      stripTrailingZeros = true,
      addThousandsCommas = false,
      bool isCurrency = false}) {
    late String resultString;
    if (addThousandsCommas) {
      resultString = NumberFormat('#,##0.0#', 'en_US').format(this);
    } else {
      resultString = toStringAsFixed(numDecimals);
    }
    if (stripTrailingZeros && !isCurrency) {
      // Remove any trailing zeros after the decimal point
      while (resultString.contains('.') &&
          (resultString.endsWith('0') || resultString.endsWith('.'))) {
        resultString = resultString.substring(0, resultString.length - 1);
      }
    }
    // If the resulting string ends with a decimal point, remove it
    if (resultString.endsWith('.')) {
      resultString = resultString.substring(0, resultString.length - 1);
    }
    return resultString;
  }

  String get toStringRemoveTrailingZeros {
    String str = toString();
    if (!str.contains('.')) {
      return str;
    } else {
      str = str.replaceAll(RegExp(r"0*$"), ""); // remove trailing zeros
      str = str.replaceAll(RegExp(r"\.$"), ""); // remove unnecessary decimal point
      return str;
    }
  }

  String toCurrencyFormat(String locale) {
    String rounded = toStringAsFixed(2);
    double roundedParsed = double.parse(rounded);
    return NumberFormat.decimalPattern(locale).format(roundedParsed);
  }
}
