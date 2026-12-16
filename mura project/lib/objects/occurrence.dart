import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/extensions/time_of_day.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';


enum MonthlyOccurrenceType{firstFullWeek, secondWeek, thirdWeek, lastFullWeek}

extension MonthlyOccurrenceExtension on MonthlyOccurrenceType{
  String tostring(){
    switch (this){
      case MonthlyOccurrenceType.firstFullWeek:
        return "1st full week";
      case MonthlyOccurrenceType.secondWeek:
        return "2nd week";
      case MonthlyOccurrenceType.thirdWeek:
        return "3rd week";
      case MonthlyOccurrenceType.lastFullWeek:
        return "last full week";
    }
  }
}

MonthlyOccurrenceType? getMonthlyOccurrenceType(String? name){
  switch (name) {
    case "firstFullWeek":
      return MonthlyOccurrenceType.firstFullWeek;
    case "secondWeek":
      return MonthlyOccurrenceType.secondWeek;
    case "thirdWeek":
      return MonthlyOccurrenceType.thirdWeek;
    case "lastFullWeek":
      return MonthlyOccurrenceType.lastFullWeek;
    default:
      return null;
  }
}

class OccurrenceList {
  OccurrenceList({
    this.occurrenceList,
    this.monthlyOccurrenceType,
  }) {
    occurrenceList = occurrenceList ?? [];
  }
  List<Occurrence>? occurrenceList;
  MonthlyOccurrenceType? monthlyOccurrenceType;

  factory OccurrenceList.fromMap(Map<String, dynamic> json) {
    return OccurrenceList(
      occurrenceList: (json[AppConstants.occurrenceList] as List?)
      ?.map((ocMap) => Occurrence.fromMap(ocMap))
      .toList(),
      monthlyOccurrenceType: getMonthlyOccurrenceType(json[AppConstants.monthlyOccurrenceType]),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.occurrenceList: occurrenceList?.map((occur) => occur.toMap()).toList(),
      AppConstants.monthlyOccurrenceType: monthlyOccurrenceType?.name,
    };
  }

  bool get isEmpty => bothTimesSetDaysList.isEmpty;
  bool get isNotEmpty => !isEmpty;

  void sort() => occurrenceList!.sort((a, b) => a.dayOfWeek.compareTo(b.dayOfWeek));

  Occurrence nearestFutureDayIndex(int weekday) => occurrenceList!
      .firstWhere((occur) => (occur.dayOfWeek + 1) >= weekday, orElse: () => occurrenceList!.first);

  List<int> get daysList => occurrenceList!.map((occur) => occur.dayOfWeek).toList();

  bool isWeekDayScheduled(int weekday) {
    int idx = occurrenceList!.indexWhere((element) => element.dayOfWeek == weekday);
    return idx != -1 && occurrenceList![idx].hasValidStartAndEndtime;
  }

  String get programViewTimeString {
    occurrenceList!.sort();
    occurrenceList!.removeWhere((occur) => !occur.hasValidStartAndEndtime);
    List<String> occurStringList = occurrenceList!
        .map((occur) =>
            "${occur.startTime!.toFormattedString} - ${occur.endTime!.toFormattedString}")
        .toList();
    return occurStringList.join("; ");
  }

  List<int> get bothTimesSetDaysList => occurrenceList!
      .where((occur) => occur.hasValidStartAndEndtime)
      .map((occur) => occur.dayOfWeek)
      .toList();

  TimeOfDay? getOccurrenceTime({required int? index, required bool start}) {
    Iterable<Occurrence> dayInList = occurrenceList!.where((occur) => occur.dayOfWeek == index);
    if (dayInList.isNotEmpty) {
      return start ? dayInList.first.startTime : dayInList.first.endTime;
    } else {
      return null;
    }
  }

  void setOccurrenceTime({required int index, required TimeOfDay time, required bool start}) {
    int dayInListIndex = occurrenceList!.indexWhere((occur) => occur.dayOfWeek == index);
    if (dayInListIndex != -1) {
      if (start) {
        occurrenceList![dayInListIndex].startTime = time;
      } else {
        occurrenceList![dayInListIndex].endTime = time;
      }
    } else {
      Occurrence newOccur = Occurrence(
        dayOfWeek: index,
        startTime: start ? time : null,
        endTime: start ? null : time,
      );
      occurrenceList!.add(newOccur);
      sort();
    }
  }

  void clearTimesForDay(int dayIndex) {
    int dayInListIndex = occurrenceList!.indexWhere((occur) => occur.dayOfWeek == dayIndex);
    if (dayInListIndex != -1) {
      occurrenceList![dayInListIndex].startTime = null;
      occurrenceList![dayInListIndex].endTime = null;
    }
  }

  double get getHrsPerDay {
    if (bothTimesSetDaysList.isNotEmpty) {
      double avgHrsPerDay =
          occurrenceList!.fold<double>(0, (sum, occur) => sum + occur.lengthInHrs) /
              bothTimesSetDaysList.length;
      return avgHrsPerDay;
    } else {
      return 0;
    }
  }

  int get firstScheduledDay => bothTimesSetDaysList.first;
  int get lastScheduledDay => bothTimesSetDaysList.last;
}

class Occurrence implements Comparable<Occurrence> {
  Occurrence({required this.dayOfWeek, required this.startTime, required this.endTime});

  int dayOfWeek;
  TimeOfDay? startTime;
  TimeOfDay? endTime;

  factory Occurrence.fromMap(Map<String, dynamic> json) {
    return Occurrence(
      dayOfWeek: json[AppConstants.dayOfWeek],
      startTime: DatabaseCleaningMethods.getTimeOfDayFromMap(json[AppConstants.startTime]),
      endTime: DatabaseCleaningMethods.getTimeOfDayFromMap(json[AppConstants.endTime]),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.dayOfWeek: dayOfWeek,
      AppConstants.startTime: DatabaseCleaningMethods.formatTimeOfDayForUpload(startTime),
      AppConstants.endTime: DatabaseCleaningMethods.formatTimeOfDayForUpload(endTime),
    };
  }

  bool get hasValidStartAndEndtime =>
      startTime != null && endTime != null && startTime!.isBefore(endTime!);

  @override
  int compareTo(Occurrence other) => dayOfWeek.compareTo(other.dayOfWeek);

  double get lengthInHrs {
    if (endTime != null && startTime != null) {
      return endTime!.lengthInHours - startTime!.lengthInHours;
    } else {
      return 0;
    }
  }
}
