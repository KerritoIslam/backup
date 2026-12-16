import 'package:mura/miscellaneous/constants/app_language.dart';

String? rateValidate(double? rate, {required bool isGroup}) {
  double groupCostMin = 10;
  double personalCostMin = 2.50;
  if (isGroup) {
    if (rate != null && rate < groupCostMin) return AppLanguage.minGroupProgramRate;
  } else {
    if (rate != null && rate < personalCostMin) return AppLanguage.minPersonalProgramRate;
  }
  return null;
}