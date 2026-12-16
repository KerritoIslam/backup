import 'package:mura/miscellaneous/constants/app_constants.dart';

enum UnitType {
  mg,
  g,
  kg,
  lb,
  oz,
  l,
  kcal,
  mi,
  cm,
  m,
  km,
  sec,
  min,
  hr,
  year,
  amount,
  step,
  f,
  c,
  ft,
  inch
}

class Unit {
  Unit({required this.unit});

  UnitType unit;

  String get unitShort {
    if (unit == UnitType.inch) return "in";
    if (unit == UnitType.year) {
      return "yr";
    } else {
      return unit.name;
    }
  }

  String get unitConstant => getConstant;
  String unitDescription({bool showAmount = true}) {
    if (!showAmount && unit == UnitType.amount) return "";
    return toString();
  }

  String get unitPluralDesc => "${toString()}s";

  String get getConstant {
    switch (unit) {
      case UnitType.mg:
        return AppConstants.milligram;
      case UnitType.g:
        return AppConstants.gram;
      case UnitType.kg:
        return AppConstants.kilogram;
      case UnitType.lb:
        return AppConstants.pound;
      case UnitType.oz:
        return AppConstants.ounce;
      case UnitType.l:
        return AppConstants.liter;
      case UnitType.kcal:
        return AppConstants.calorie;
      case UnitType.mi:
        return AppConstants.mile;
      case UnitType.cm:
        return AppConstants.centimeter;
      case UnitType.m:
        return AppConstants.meter;
      case UnitType.km:
        return AppConstants.kilometer;
      case UnitType.sec:
        return AppConstants.second;
      case UnitType.min:
        return AppConstants.minute;
      case UnitType.hr:
        return AppConstants.hour;
      case UnitType.year:
        return AppConstants.year;
      case UnitType.amount:
        return AppConstants.amount;
      case UnitType.step:
        return AppConstants.step;
      case UnitType.f:
        return AppConstants.fahrenheit;
      case UnitType.c:
        return AppConstants.celsius;
      case UnitType.ft:
        return AppConstants.feet;
      case UnitType.inch:
        return AppConstants.inch;
    }
  }

  static UnitType getUnitFromConstant(String unitString) {
    switch (unitString) {
      case AppConstants.milligram:
        return UnitType.mg;
      case AppConstants.gram:
        return UnitType.g;
      case AppConstants.kilogram:
        return UnitType.kg;
      case AppConstants.pound:
        return UnitType.lb;
      case AppConstants.ounce:
        return UnitType.oz;
      case AppConstants.liter:
        return UnitType.l;
      case AppConstants.calorie:
        return UnitType.kcal;
      case AppConstants.mile:
        return UnitType.mi;
      case AppConstants.centimeter:
        return UnitType.cm;
      case AppConstants.meter:
        return UnitType.m;
      case AppConstants.kilometer:
        return UnitType.km;
      case AppConstants.second:
        return UnitType.sec;
      case AppConstants.minute:
        return UnitType.min;
      case AppConstants.hour:
        return UnitType.hr;
      case AppConstants.year:
        return UnitType.year;
      case AppConstants.amount:
        return UnitType.amount;
      case AppConstants.step:
        return UnitType.step;
      case AppConstants.fahrenheit:
        return UnitType.f;
      case AppConstants.celsius:
        return UnitType.c;
      case AppConstants.feet:
        return UnitType.ft;
      case AppConstants.inch:
        return UnitType.inch;
    }
    throw Exception("Unable to convert string to UnitType");
  }

  bool equals(UnitType unitType) {
    return unit == unitType;
  }

  @override
  String toString() {
    // Capitalizes the constant
    return unitConstant[0].toUpperCase() + unitConstant.substring(1);
  }

  static List<UnitType> get timeUnits => [UnitType.sec, UnitType.min, UnitType.hr, UnitType.year];
  static List<UnitType> get distanceUnits => [UnitType.mi, UnitType.km, UnitType.m];
  static List<UnitType> get timeDistanceUnits => timeUnits + distanceUnits;
}

class UnitConversions {
  static double conversion(UnitType fromUnit, UnitType toUnit, double value) {
    if (fromUnit == UnitType.km && toUnit == UnitType.mi) {
      return value * UnitConversions.kmToMiConversionRate;
    }
    if (fromUnit == UnitType.mi && toUnit == UnitType.km) {
      return value * UnitConversions.miToKmConversionRate;
    }
    if (fromUnit == UnitType.kg && toUnit == UnitType.lb) {
      return value * UnitConversions.kgToLbsConversionRate;
    }
    if (fromUnit == UnitType.lb && toUnit == UnitType.kg) {
      return value * UnitConversions.lbsToKgConversionRate;
    }
    if (fromUnit == UnitType.km && toUnit == UnitType.step) {
      return value * UnitConversions.kmToStepsConversionRate;
    }
    if (fromUnit == UnitType.ft && toUnit == UnitType.m) {
      return value * UnitConversions.ftToMConversionRate;
    }
    if (fromUnit == UnitType.m && toUnit == UnitType.ft) {
      return value * UnitConversions.mToFtConversionRate;
    }
    throw Exception("Unable to convert $fromUnit to $toUnit");
  }

  static double kmToMiConversionRate = 0.621371;
  static double miToKmConversionRate = 1.60934;
  static double kgToLbsConversionRate = 2.20462;
  static double lbsToKgConversionRate = 0.453592;
  static double kmToStepsConversionRate = 1300;
  static double ftToMConversionRate = 0.3048;
  static double mToFtConversionRate = 3.28084;
}
