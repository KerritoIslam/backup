import 'package:flutter/material.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/objects/goal.dart';

class CalendarMonth {
  CalendarMonth({required DateTime dateTime, required List<ActionStep> allActionSteps}) {
    month = dateTime.month;
    year = dateTime.year;
    int numDays = dateTime.numDaysInMonth;
    days = List<CalendarDay>.generate(numDays, (index) => CalendarDay());
    for (int x = 1; x <= days!.length; x++) {
      DateTime currDay = DateTime(year!, month!, x);
      days![x - 1].datetime = currDay;
      days![x - 1].actionSteps = allActionSteps.where((eAS) => _showStep(eAS, currDay)).toList();
    }
  }

  bool _showStep(ActionStep actionStep, DateTime calenderDate) {
    if (!actionStep.scheduledXDay(calenderDate)) return false;
    if (actionStep.calendarCompletedDeleted) {
      if (actionStep.deletedDate == null) return false;
      return calenderDate.isBefore(actionStep.deletedDate!) || calenderDate.isSameDay(actionStep.deletedDate!);
    }
    DateTime? asEndDate = actionStep.endDate ?? actionStep.goalCompletedDate; 
    if (asEndDate == null) return true; 

    return calenderDate.isBefore(asEndDate);
  }

  int get actionStepsCount {
    int count = 0;
    for (CalendarDay calDay in days!) {
      count += calDay.actionSteps.length;
    }
    return count;
  }

  int? month;
  int? year;
  List<CalendarDay>? days = [];
  bool expanded = false;

  int get numOfRows => ((days!.length - firstWeekDays) / 7).ceil() + 1;

  static double calRowHeight(BuildContext context) => MediaQuery.of(context).size.height * .05;
  static double expandedCalRowHeight(BuildContext context) =>
      MediaQuery.of(context).size.height * .24;

  int get firstWeekDays {
    int firstWeekday = days![0].datetime!.weekday;
    if (firstWeekday == 7) {
      return 1;
    } else {
      return 7 - firstWeekday + 1;
    }
  }

  int get lastWeekDays => days!.length - firstWeekDays - ((numOfRows - 2) * 7);

  int daysInWeek(int rowNum) {
    if (rowNum == 0) {
      return firstWeekDays;
    } else if (rowNum < numOfRows - 1) {
      return 7;
    } else {
      return lastWeekDays;
    }
  }

  int getDay({required int rowIndex, required int dayIndex}) {
    // First week
    if (rowIndex == 0) {
      int startIndex = dayIndex - (7 - firstWeekDays);
      if (startIndex.isNegative) {
        return -1;
      } else {
        return startIndex + 1;
      }
    }
    // Last week
    else if (rowIndex == numOfRows - 1) {
      int index = firstWeekDays + ((numOfRows - 2) * 7) + dayIndex + 1;
      if (index <= days!.length) return index;
    }
    // Interior weeks
    else {
      return (firstWeekDays + ((rowIndex - 1) * 7) + dayIndex + 1);
    }
    return -1;
  }

  int getRowIndexByDay(int? dayIndex) {
    if (dayIndex == null) return -1;
    int result = 0;
    if (dayIndex <= firstWeekDays) return result;
    for (int x = 1; x < numOfRows; x++) {
      if (dayIndex <= firstWeekDays + (x * 7)) {
        return x;
      }
    }
    return -1;
  }

  int getDayIndexByDay(int? dayIndex) {
    if (dayIndex == null) return -1;
    // int result = 0;
    if (dayIndex <= firstWeekDays) return dayIndex - 1 + (7 - firstWeekDays);
    for (int x = 1; x < numOfRows; x++) {
      int endOfWeekIndex = firstWeekDays + (x * 7);
      if (dayIndex <= endOfWeekIndex) {
        return 6 - (endOfWeekIndex - dayIndex);
      }
    }
    return -1;
  }

  double getHeight(BuildContext context, {int? expandedMonth, int? expandedYear}) {
    // Number of rows * rowHeight. If expanded, 1 row must be expanded height.
    // This includes the month header row, since it will be used in "All" mode.
    if (expandedMonth != null &&
        expandedYear != null &&
        expandedMonth == month &&
        expandedYear == year) {
      expanded = true;
    }
    double rowHeight = calRowHeight(context);
    double result = numOfRows * rowHeight;
    return result += expanded ? expandedCalRowHeight(context) : rowHeight;
  }
}

class CalendarDay {
  DateTime? datetime;
  List<ActionStep> actionSteps = [];
}
