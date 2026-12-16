import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/occurrence.dart';

enum FrequencyType {
  weekly,
  biweekly,
  triweekly,
  monthly,
  biMonthly,
  triMonthly,
  hexaMonthly,
  dodecaMonthly
}

class Frequency implements Comparable<Frequency> {
  Frequency({required this.frequencyType});

  FrequencyType frequencyType;

  String get displayName => _getDisplayName;

  String get _getDisplayName {
    switch (frequencyType) {
      case FrequencyType.weekly:
        return AppLanguage.weekly;
      case FrequencyType.biweekly:
        return AppLanguage.biweekly;
      case FrequencyType.triweekly:
        return AppLanguage.triweekly;
      case FrequencyType.monthly:
        return AppLanguage.monthly;
      case FrequencyType.biMonthly:
        return AppLanguage.biMonthly;
      case FrequencyType.triMonthly:
        return AppLanguage.triMonthly;
      case FrequencyType.hexaMonthly:
        return AppLanguage.hexaMonthly;
      case FrequencyType.dodecaMonthly:
        return AppLanguage.dodecaMonthly;
    }
  }

  String displayNameWithOccurrenceWeekNumber(DateTime? date) {
    if (date == null || !isMonthlyOrMore) {
      return displayName;
    } else {
      return '$displayName-${date.weekNumberString}';
    }
  }

  String displayNameWithMonthlyOccurrence(
      MonthlyOccurrenceType? monthlyOccurrenceType) {
    if (monthlyOccurrenceType == null || !isMonthlyOrMore) return displayName;
    return '$displayName-${monthlyOccurrenceType.tostring()}';
  }

  bool get isMonthlyOrMore =>
      frequencyType.index >= FrequencyType.monthly.index;

  int get occurrenceFrequency {
    switch (frequencyType) {
      case FrequencyType.weekly:
        return 1;
      case FrequencyType.biweekly:
        return 2;
      case FrequencyType.triweekly:
        return 3;
      case FrequencyType.monthly:
        return 4;
      case FrequencyType.biMonthly:
        return 8;
      case FrequencyType.triMonthly:
        return 12;
      case FrequencyType.hexaMonthly:
        return 26;
      case FrequencyType.dodecaMonthly:
        return 52;
    }
  }

  int get occurrenceFrequencyMonthly {
    switch (frequencyType) {
      case FrequencyType.monthly:
        return 1;
      case FrequencyType.biMonthly:
        return 2;
      case FrequencyType.triMonthly:
        return 3;
      case FrequencyType.hexaMonthly:
        return 6;
      case FrequencyType.dodecaMonthly:
        return 12;
      default:
        return 1;
    }
  }

  int get occurrencesInAYear {
    switch (frequencyType) {
      case FrequencyType.weekly:
        return 52;
      case FrequencyType.biweekly:
        return 26;
      case FrequencyType.triweekly:
        return 18;
      case FrequencyType.monthly:
        return 12;
      case FrequencyType.biMonthly:
        return 6;
      case FrequencyType.triMonthly:
        return 4;
      case FrequencyType.hexaMonthly:
        return 2;
      case FrequencyType.dodecaMonthly:
        return 1;
    }
  }

  static Frequency? getFromConstant(String? constant) {
    Iterable<FrequencyType> match =
        FrequencyType.values.where((type) => type.name == constant);
    if (match.isNotEmpty) {
      return Frequency(frequencyType: match.first);
    } else {
      return null;
    }
  }

  String? get getConstant => frequencyType.name;

  @override
  int compareTo(Frequency other) =>
      occurrenceFrequency.compareTo(other.occurrenceFrequency);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Frequency &&
          runtimeType == other.runtimeType &&
          getConstant == other.getConstant;

  @override
  int get hashCode => getConstant.hashCode;

  static List<Frequency> weeklyToMonthly = [
    Frequency(frequencyType: FrequencyType.weekly),
    Frequency(frequencyType: FrequencyType.biweekly),
    Frequency(frequencyType: FrequencyType.triweekly),
    Frequency(frequencyType: FrequencyType.monthly),
  ];

  static List<Frequency> bimonthlyToDodecaMonthly = [
    Frequency(frequencyType: FrequencyType.biMonthly),
    Frequency(frequencyType: FrequencyType.triMonthly),
    Frequency(frequencyType: FrequencyType.hexaMonthly),
    Frequency(frequencyType: FrequencyType.dodecaMonthly),
  ];

  static List<Frequency> allFrequencies =
      weeklyToMonthly + bimonthlyToDodecaMonthly;

  static Frequency weekly = Frequency(frequencyType: FrequencyType.weekly);
}
