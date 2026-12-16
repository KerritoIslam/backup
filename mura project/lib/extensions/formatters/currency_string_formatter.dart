import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class CurrencyFormatter extends TextInputFormatter {
  CurrencyFormatter({required this.locale});
  final String locale;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    String text = newValue.text.replaceAll(",", "");
    String newText = formatPrice(text);
    return newValue.copyWith(
        text: newText, selection: TextSelection.collapsed(offset: newText.length));
  }

  String formatPrice(String text) {
    if (text.isNotEmpty) {
      bool containsDecimal = text.contains(".");
      bool endDecimal = text[text.length - 1] == ".";
      var parsedNum = containsDecimal ? double.tryParse(text) : int.tryParse(text);
      if (parsedNum != null) {
        dynamic roundedParsed = parsedNum;
        if (containsDecimal) {
          String rounded = parsedNum.toStringAsFixed(2);
          roundedParsed = double.parse(rounded);
        }
        return NumberFormat.decimalPattern(locale).format(roundedParsed) + (endDecimal ? "." : "");
      }
    }
    return "";
  }
}
