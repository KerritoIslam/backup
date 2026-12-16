import 'package:mura/extensions/double.dart';
import 'package:mura/extensions/int.dart';

extension NumExtension on num {
  String toFormatString([int maxValue = 1000]) {
    final value = this;
    if (value is double) {
      return value >= maxValue
          ? value.toInt().toFormatString(100 * maxValue)
          : value.toXDecimalPlaces(numDecimals: 2, addThousandsCommas: true);
    } else if (value is int) {
      return value >= maxValue ? '> ${maxValue.thousandsWithCommas}' : value.thousandsWithCommas;
    }
    return value >= maxValue ? '> ${maxValue.thousandsWithCommas}' : value.toString();
  }
}
