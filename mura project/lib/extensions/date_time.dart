import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/occurrence.dart';

extension DateTimeExtension on DateTime {

  static DateTime tomorrow() => DateTime.now().add(Duration(days: 1));

  static DateTime yesterday() => DateTime.now().subtract(Duration(days: 1));

  static DateTime endOfYear() {
    DateTime now = DateTime.now();
    return DateTime(now.year, DateTime.december, 31).toUtc();
  }

  String get forID =>
      "$day${AppConstants.idDelimeter}$month${AppConstants.idDelimeter}$year${AppConstants.idDelimeter}$hour${AppConstants.idDelimeter}$minute${AppConstants.idDelimeter}$second${AppConstants.idDelimeter}$millisecond${AppConstants.idDelimeter}$microsecond${AppConstants.idDelimeter}";

  int get convertToAge => DateTime.now().difference(this).inDays ~/ 365;

  bool get hasPassed => isBefore(DateTime.now());

  String formattedDate({showDayOfWeek = false}) =>
      DateFormat('${showDayOfWeek ? 'EEEE, ' : ''}MMMM dd, yyyy').format(this);

  String get bnaDate => DateFormat('MMM dd, yy').format(this);

  String get dayName => DateFormat('EEE').format(this);

  String get monthName => DateFormat('MMMM').format(this);

  String get formattedTime => DateFormat('h:mm a').format(this);

  String get fullDateTimeDescription =>
      '${DateFormat('h:mma').format(this).toLowerCase()} ${DateFormat.MMMd().format(this)}';

  String get fullDateDescription => DateFormat('MMM dd, yyyy').format(this);

  String get timeDescription => description(useTime: true);

  String get dateDescription => description(useTime: false);

  TimeOfDay get timeOfDay => TimeOfDay(hour: hour, minute: minute);

  int get numDaysInMonth {
    int month = this.month;
    int year = this.year;
    DateTime startCurrMonth = DateTime(year, month, 0);
    DateTime startNextMonth = DateTime(year, month + 1, 0);
    Duration diff = startNextMonth.difference(startCurrMonth);
    return (diff.inMinutes / 1440).round();
  }

  bool get isInCurrentWeek =>  isAtSameMomentAs(thisWeekMonday)  ||( isAfter(thisWeekMonday) && isBefore(thisWeekSunday));

  bool isSameDay(DateTime date) => year == date.year && month == date.month && day == date.day;

  DateTime get todayEndOfDay {
    DateTime today = DateTime.now();
    return DateTime(today.year, today.month, today.day, 11, 59, 59);
  }

  DateTime get thisWeekMonday => todayEndOfDay.subtract(Duration(days: todayEndOfDay.weekday));

  DateTime get thisWeekSunday => todayEndOfDay.add(Duration(days: 7 - todayEndOfDay.weekday));

  String get countdown {
    final now = isUtc ? DateTime.now().toUtc() : DateTime.now();

    var difference = this.difference(now);
    var differential = 0;
    var unit = "";

    String countdo = "";
    if (difference.isNegative) return "-";
    if (difference.inSeconds < 100) {
      differential = difference.inSeconds;
      unit = AppLanguage.secTimeUnit;
    }
    if (difference.inSeconds >= 60 && difference.inMinutes < 60) {
      if ((difference.inSeconds % 60).isEven) {
        countdo = "${difference.inMinutes.toString()} : ${difference.inSeconds % 60}";
      } else {
        countdo = "${difference.inMinutes.toString()}   ${difference.inSeconds % 60}";
      }
      differential = difference.inMinutes;
      unit = AppLanguage.minTimeUnit;
    }
    if (difference.inMinutes >= 60 && difference.inHours < 24) {
      differential = difference.inHours;
      unit = AppLanguage.hrTimeUnit;
    }
    if (difference.inHours >= 24 && difference.inDays < 7) {
      differential = difference.inDays;
      unit = AppLanguage.dyTimeUnit;
    }
    if (difference.inDays >= 7 && difference.inDays < 28) {
      differential = difference.inDays % 7;
      unit = AppLanguage.wkTimeUnit;
    }
    if (difference.inDays >= 28 && difference.inDays < 365) {
      differential = difference.inDays % 28;
      unit = AppLanguage.moTimeUnit;
    }
    if (difference.inDays >= 365) {
      differential = difference.inDays % 365;
      unit = AppLanguage.yrTimeUnit;
    }
    if (countdo != '') {
      return countdo;
    }
    return "$differential ${differential == 1 ? unit.substring(0, unit.length - 1) : unit}";
  }

  String description({required bool useTime}) {
    final now = isUtc ? DateTime.now().toUtc() : DateTime.now();

    var difference = this.difference(now);
    var differential = 0;
    var unit = "";
    var prefix = "${AppLanguage.inTimeDifferential} ";
    var suffix = "";

    if (difference.isNegative) {
      prefix = "";
      suffix = " ${AppLanguage.agoTimeDifferential}";
      difference = difference.abs();
    }

    if (difference.inHours < 24) {
      if (!useTime) return AppLanguage.todayTimeDifferential;
      if (difference.inSeconds < 60) {
        differential = difference.inSeconds;
        unit = AppLanguage.secsTimeUnit;
      }
      if (difference.inSeconds >= 60 && difference.inMinutes < 60) {
        differential = difference.inMinutes;
        unit = AppLanguage.minsTimeUnit;
      }
      if (difference.inMinutes >= 60 && difference.inHours < 24) {
        differential = difference.inHours;
        unit = AppLanguage.hrsTimeUnit;
      }
    }
    if (difference.inHours >= 24 && difference.inDays < 7) {
      differential = difference.inDays;
      unit = AppLanguage.daysTimeUnit;
    }
    if (difference.inDays >= 7 && difference.inDays < 28) {
      differential = difference.inDays % 7;
      unit = AppLanguage.weeksTimeUnit;
    }
    if (difference.inDays >= 28 && difference.inDays < 365) {
      differential = difference.inDays % 28;
      unit = AppLanguage.monthsTimeUnit;
    }
    if (difference.inDays >= 365) {
      differential = difference.inDays % 365;
      unit = AppLanguage.yearsTimeUnit;
    }
    return "$prefix$differential $unit$suffix";
  }
}

extension TimeStamp on DateTime {
  static DateTime now() => DateTime.now().toUtc();

  static DateTime fromDateAndTime({required DateTime dateTime, required TimeOfDay timeOfDay}) =>
      DateTime(dateTime.year, dateTime.month, dateTime.day, timeOfDay.hour, timeOfDay.minute)
          .toUtc();
}

extension DateTimeChatFormatter on DateTime {
  String get chatFormatted {
    final difference = DateTime.now().difference(this);

    if (difference.isNegative) return '-';
    if (difference == Duration.zero) return 'Now';
    if (difference.inSeconds < Duration.secondsPerMinute) {
      final secUnits =
          '${AppLanguage.secTimeUnit}' ' ${AppLanguage.agoTimeDifferential}';
      return '${difference.inSeconds}$secUnits';
    }
    if (difference.inMinutes < Duration.minutesPerHour) {
      final minUnits =
          '${AppLanguage.minTimeUnit}' ' ${AppLanguage.agoTimeDifferential}';
      return '${difference.inMinutes}$minUnits';
    }
    if (difference.inHours < Duration.hoursPerDay) {
      final hourUnits =
          '${AppLanguage.hrTimeUnit}' ' ${AppLanguage.agoTimeDifferential}';
      return '${difference.inHours}$hourUnits';
    }
    if (difference.inDays <= 1) return 'Yesterday';
    if (difference.inDays >= 2 && difference.inDays < 7) {
      return DateFormat.EEEE().format(this);
    }
    if (difference.inDays >= 7 && difference.inDays < 14) {
      return 'Last ${DateFormat.EEEE().format(this)}';
    }
    if (difference.inDays < 365) {
      return '${DateFormat('h:mma').format(this).toLowerCase()} ${DateFormat.MMMd().format(this)}';
    }
    return '${DateFormat('h:mma').format(this).toLowerCase()} ${DateFormat.yMMMd().format(this)}';
  }

    String get chatFormattedWithoutTime {
    final difference = DateTime.now().difference(this);

    if (difference.inDays < 1) return AppLanguage.today;

    if (difference.inDays == 1) return 'Yesterday';
    if (difference.inDays >= 2 && difference.inDays < 7) {
      return DateFormat.EEEE().format(this);
    }
    if (difference.inDays >= 7 && difference.inDays < 14) {
      return 'Last ${DateFormat.EEEE().format(this)}';
    }
    if (difference.inDays < 365) {
      return DateFormat.MMMd().format(this);
    }
    return DateFormat.yMMMd().format(this);
  }
}

extension WeekNumberMonthly on DateTime{
  int get weekNumberMonthly {
    DateTime firstDayOfMonth = DateTime(year, month, 1);
    int diff = 8 - firstDayOfMonth.weekday;
    if(day <= diff) return 1;
    return ((day - diff) / 7).ceil() + 1;
  }

  String get weekNumberString{
    int weekNumber = weekNumberMonthly;

    switch (weekNumber) {
      case 1:
        return AppLanguage.firstWeekOfMonth;
      case 2:
        return AppLanguage.secondWeekOfMonth;
      case 3:
        return AppLanguage.thirdWeekOfMonth;
      default:
        return AppLanguage.lastWeekOfMonth;
    }
  }

  MonthlyOccurrenceType get monthlyOccurrenceType {
    int weekNumber = weekNumberMonthly;

    switch (weekNumber) {
      case 1:
        return MonthlyOccurrenceType.firstFullWeek;
      case 2:
        return MonthlyOccurrenceType.secondWeek;
      case 3:
        return MonthlyOccurrenceType.thirdWeek;
      default:
        return MonthlyOccurrenceType.lastFullWeek;
    }  
  }

  bool isNthWeek(MonthlyOccurrenceType? type){
    int weekNumber = weekNumberMonthly;
    int firstDayOfMonthWeekday = DateTime(year, month, 1).weekday;
    final lastDay = DateTime(year, month, numDaysInMonth);
    int lastFullWeek = lastDay.weekday == 7 ? lastDay.weekNumberMonthly : lastDay.weekNumberMonthly - 1;

    switch (type) {
      case MonthlyOccurrenceType.firstFullWeek:
        return (firstDayOfMonthWeekday == 1 && weekNumber == 1) || (firstDayOfMonthWeekday != 1 && weekNumber == 2);
      case MonthlyOccurrenceType.secondWeek:
        return weekNumber == 2;
      case MonthlyOccurrenceType.thirdWeek:
        return weekNumber == 3;
      default:
        return weekNumber == lastFullWeek;
    }  
  }
}

extension CopyWithAdditional on DateTime {
  DateTime copyWithAdditional({
    required int years,
    int months = 0,
    int days = 0,
    int hours = 0,
    int minutes = 0,
    int seconds = 0,
    int milliseconds = 0,
    int microseconds = 0,
  }) {
    return DateTime(
      year + years,
      month + months,
      day + days,
      hour + hours,
      minute + minutes,
      second + seconds,
      millisecond + milliseconds,
      microsecond + microseconds,
    );
  }
}