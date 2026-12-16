import 'package:intl/intl.dart';

extension IntExtension on int {
  String get thousandsRoundedtoHundredths {
    if (this < 1000) {
      return toString();
    } else {
      return "${(this / 1000).toStringAsFixed(1)}k";
    }
  }

  String get thousandsWithCommas {
    if (this < 1000) return toString();
    NumberFormat formatter = NumberFormat("###,###");
    return formatter.format(this);
  }

  String customMaxRangePlus(int maxRange) {
    if (this < maxRange) return toString();
    return "$maxRange+";
  }
}
