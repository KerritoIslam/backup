import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/extensions/gregorian_date.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/frequency.dart';
import 'package:mura/objects/occurrence.dart';
import 'package:mura/objects/unit.dart';
import 'package:mura/widgets/text_display.dart';

class Goal {
  Goal(
      {this.steps,
      this.startDate,
      this.endDate,
      this.title,
      this.id,
      this.programId,
      this.programJoinedDate,
      this.deletedDate,
      this.goalCompletedDate});

  List<ActionStep>? steps;
  DateTime? startDate;
  DateTime? endDate;
  String? title;
  String? id;
  int? goalIndex;
  String? programId;
  DateTime? programJoinedDate;
  DateTime? deletedDate;
  DateTime? goalCompletedDate;
  bool calendarDeleted = false;

  factory Goal.fromMap(Map<String, dynamic> json) {
    final step = (json[AppConstants.steps] ?? []) as List;
    return Goal(
      title: json[AppConstants.title] ?? "",
      startDate: DatabaseCleaningMethods.getDateTimeForFromMap(json[AppConstants.startDate]),
      endDate: DatabaseCleaningMethods.getDateTimeForFromMap(json[AppConstants.endDate]),
      steps: step.map((e) => ActionStep.fromMap(e)).toList(),
      id: json[AppConstants.id],
      programId: json[AppConstants.programId],
      programJoinedDate:
          DatabaseCleaningMethods.getDateTimeForFromMap(json[AppConstants.programJoinedDate]),
      deletedDate: DatabaseCleaningMethods.getDateTimeForFromMap(json[AppConstants.deletedDate]),
      goalCompletedDate:
          DatabaseCleaningMethods.getDateTimeForFromMap(json[AppConstants.goalCompletedDate]),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.title: title ?? AppConstants.noTitleValue,
      AppConstants.startDate: startDate,
      AppConstants.endDate: endDate,
      AppConstants.steps: steps?.map((e) => e.toMap()).toList() ?? [],
      AppConstants.id: id,
      AppConstants.programId: programId,
      AppConstants.programJoinedDate: programJoinedDate,
      AppConstants.deletedDate: deletedDate,
      AppConstants.goalCompletedDate: goalCompletedDate
    };
  }

  bool get hasStarted {
    final now = DateTime.now();
    final start = startDate;
    if (start == null) return false;
    if (now.isAfter(start) || now.difference(start).inDays == 0) return true;
    return false;
  }

  bool get hasEnded {
    final now = DateTime.now();
    final end = endDate;
    if (end == null) return false;
    if (now.isAfter(end)) return true;
    return false;
  }

  addActionStep(ActionStep step) {
    step.id = '${DateTime.now().toUtc().forID}${steps != null ? steps!.length : 1}';
    if (steps == null) {
      steps = [step];
    } else {
      steps!.add(step);
    }
  }

  deleteActionStep(ActionStep step) {
    int index = steps != null ? steps!.indexWhere((e) => e.id == step.id) : -1;
    if (index != -1) steps!.removeAt(index);
  }

  updateActionStep(int index, ActionStep step) {
    if (steps == null) {
      steps = [step];
    } else {
      if(steps!.isNotEmpty) {
        debugPrint("updated");
        steps![index] = (step);
      }
    }
  }

  void resetDatesForRepeat() {
    Duration goalLen = endDate!.difference(startDate!);
    DateTime origStartDate = startDate!;
    startDate = DateTime.now().add(Duration(days: 1));
    endDate = startDate!.add(goalLen);
    for (int x = 0; x < (steps?.length ?? 0); x++) {
      Duration stepLen = steps![x].endDate!.difference(steps![x].startDate!);
      Duration stepStartDiffFromGoalStart = steps![x].startDate!.difference(origStartDate);
      steps![x].startDate = startDate!.add(stepStartDiffFromGoalStart);
      steps![x].endDate = steps![x].startDate!.add(stepLen);
    }
  }

  static DateTime defaultGoalStartDate = DateTimeExtension.tomorrow();
  static DateTime defaultGoalEndDate = defaultGoalStartDate.add(Duration(days: 365));
  // Adding an extra day to the non-first action steps so they don't overlap
  static DateTime defaultDateFromWeeks(int weeks, {bool start = false}) =>
      defaultGoalStartDate.add(Duration(days: (7 * weeks) + (weeks == 0 || !start ? 0 : 1)));

  static Goal defaultGoal() {
    return Goal(
        title: AppLanguage.defaultGoal,
        startDate: defaultGoalStartDate,
        endDate: defaultGoalEndDate,
        steps: [
          ActionStep.defaultStep1(),
          ActionStep.defaultStep2(),
          ActionStep.defaultStep3(),
          ActionStep.defaultStep4()
        ],
        id: '${DateTime.now().toUtc().forID}1');
  }

  static Goal default5kGoal() {
    return Goal(
        title: AppLanguage.default5kGoal,
        startDate: defaultGoalStartDate,
        endDate: defaultDateFromWeeks(6),
        steps: List.generate(5, (index) {
          int weeksNum = index + 2; // 2, 3, 4, 5, 6
          return ActionStep.default5kStep(
              startWeeksFromStart: index == 0 ? 0 : weeksNum - 1,
              endWeeksFromStart: weeksNum,
              numMiles: weeksNum / 2);
        }));
  }

  static Goal defaultMarathonGoal() {
    return Goal(
        title: AppLanguage.defaultMarathonGoal,
        startDate: defaultGoalStartDate,
        endDate: defaultDateFromWeeks(10),
        steps: List.generate(5, (index) {
          int weeksNum = (index * 2) + 2; // 2, 4, 6, 8, 10
          return ActionStep.defaultMarathonStep(
              startWeeksFromStart: index == 0 ? 0 : weeksNum - 2,
              endWeeksFromStart: weeksNum,
              numMiles: weeksNum + 2);
        }));
  }

  double? percentComplete() {
    if (endDate != null && startDate != null) {
      DateTime today = DateTime(
          DateTime.now().year, DateTime.now().month, DateTime.now().day);
      DateTime start =
          DateTime(startDate!.year, startDate!.month, startDate!.day);
      DateTime end = DateTime(endDate!.year, endDate!.month, endDate!.day);
      //+1 to include endate in range
      int totalDays = end.difference(start).inDays + 1;
      int elapsedDays = today.difference(start).inDays;
      //ensure elapsedDays is within range [0, totalDays]
      elapsedDays = max(0, min(totalDays, elapsedDays));
      double percent = totalDays > 0 ? elapsedDays / totalDays : 0.0;
      return percent;
    } else {
      return null;
    }
  }
}

class ActionStep {
  ActionStep({
    this.startDate,
    this.endDate,
    this.days,
    this.frequency,
    this.sets,
    this.unit,
    this.amount,
    this.programId,
    this.completed = const [],
    this.id,
    this.action,
    this.lowIntensity = false,
    this.midIntensity = false,
    this.highIntensity = false,
    this.monthlyOccurrenceType,
    this.note,
  });
  DateTime? startDate;
  DateTime? endDate;
  List<int>? days = [];
  Frequency? frequency;
  MonthlyOccurrenceType? monthlyOccurrenceType;
  int? sets;
  Unit? unit;
  double? amount;
  String? programId;
  List<DateTime> completed;
  int? goalIndex;
  int? stepIndex;
  String? id;
  String? action;
  DateTime? deletedDate;
  DateTime? goalCompletedDate;
  bool calendarCompletedDeleted = false;
  bool lowIntensity;
  bool midIntensity;
  bool highIntensity;
  String? note;

  factory ActionStep.fromMap(Map<String, dynamic> json) {
    final dayList = json[AppConstants.daysOfTheWeek] ?? [];
    final completedList = json[AppConstants.completed] ?? [];
    String unitString = json[AppConstants.unit] ?? "";
    String? note = json[AppConstants.note];

    return ActionStep(
      note: note,
      startDate: DatabaseCleaningMethods.getDateTimeForFromMap(json[AppConstants.startDate]),
      endDate: DatabaseCleaningMethods.getDateTimeForFromMap(json[AppConstants.endDate]),
      days: dayList.map((e) => e as int).toList().cast<int>(),
      frequency: Frequency.getFromConstant(json[AppConstants.frequency]),
      sets: json[AppConstants.sets],
      unit: unitString.isNotEmpty ? Unit(unit: Unit.getUnitFromConstant(unitString)) : null,
      amount: json[AppConstants.amount]?.toDouble(),
      programId: json[AppConstants.programId] ?? "",
      completed: completedList.map((e) => (e as Timestamp).toDate()).toList().cast<DateTime>(),
      id: json[AppConstants.id],
      action: json[AppConstants.action],
      lowIntensity: json[AppConstants.lowIntensity] ?? false,
      midIntensity: json[AppConstants.midIntensity] ?? false,
      highIntensity: json[AppConstants.highIntensity] ?? false,
      monthlyOccurrenceType: getMonthlyOccurrenceType(json[AppConstants.monthlyOccurrenceType]),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.note: note,
      AppConstants.startDate: startDate,
      AppConstants.endDate: endDate,
      AppConstants.daysOfTheWeek: days,
      AppConstants.frequency: frequency?.getConstant,
      AppConstants.sets: sets,
      AppConstants.unit: unit?.getConstant,
      AppConstants.amount: amount,
      AppConstants.programId: programId ?? "",
      AppConstants.completed: completed,
      AppConstants.id: id,
      AppConstants.action: action,
      AppConstants.lowIntensity: lowIntensity,
      AppConstants.midIntensity: midIntensity,
      AppConstants.highIntensity: highIntensity,
      AppConstants.monthlyOccurrenceType: monthlyOccurrenceType?.name
    };
  }

  String displayString({bool isList = false}) {
    String unitDisplay = "";
    if (unit != null && unit!.unitShort != UnitType.amount.name) {
      unitDisplay = unit!.unitShort;
    }
    if (isList) {
      return "${days!.length}X ${getFrequencyString(frequency).toLowerCase()} $amountString$unitDisplay $action";
    } else {
      return "$amountString$unitDisplay ${action ?? ""}";
    }
  }

  String get amountString {
    if (amount != null) {
      if (amount! % 1 == 0) {
        return amount!.toInt().toString();
      } else {
        return amount.toString();
      }
    } else {
      return "";
    }
  }

  Widget displayStringWidget({bool isList = false, Color textColor = AppColors.black}) {
    return RichText(
        textAlign: isList ? TextAlign.start : TextAlign.center,
        text: TextSpan(style: TextStyle(height: 1.0), children: [
          TextSpan(
              text: displayString(isList: isList),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: textColor,
                fontFamily: FontFamily.primary.name,
                fontSize: isList ? null : _fontSizeForDisplayString(displayString(isList: isList)),
              )),
          if (sets != null && sets! > 1)
            TextSpan(
              text: sets.toString(),
              style: TextStyle(
                color: textColor,
                fontFamily: FontFamily.primary.name,
                fontFeatures: const [
                  FontFeature.enable('sups'),
                ],
              ),
            )
        ]));
  }

  double _fontSizeForDisplayString(String text) {
    int smallTextCutoff = 12;
    int mediumTextCutoff = 30;
    if (text.length <= smallTextCutoff) {
      return FontSize.large.fontSize;
    } else if (text.length <= mediumTextCutoff) {
      return FontSize.normal.fontSize;
    } else {
      return FontSize.small.fontSize;
    }
  }

  bool get wasDoneToday =>
      completed.any((element) => DateUtils.dateOnly(element).compareTo(DateUtils.dateOnly(DateTime.now())) == 0);
  bool wasDoneOnXDay(DateTime xday) =>
      completed.any((element) => DateUtils.dateOnly(element).compareTo(DateUtils.dateOnly(xday)) == 0);
  markDoneToday() => completed.add(DateTime.now());
  markDoneXday(context, {required DateTime xday, bool showMessage = true}) {
    if (xday.isInCurrentWeek) {
      int currIndex = completed.indexWhere((e) => DateUtils.dateOnly(e).compareTo(DateUtils.dateOnly(xday)) == 0);
      if (currIndex != -1) {
        completed.removeAt(currIndex);
      } else {
        completed.add(xday);
      }
    } else {
      if (showMessage) {
        AppMethods.showToast(context,
            message: xday.isAfter(DateTime.now())
                ? AppLanguage.doubleTapFutureStepWarning
                : AppLanguage.doubleTapOldStepWarning);
      }
    }
  }

  bool get hasNote => note != null && note!.isNotEmpty;

  bool hasStarted({DateTime? datetime}) {
    late DateTime now;
    if (datetime != null) {
      now = datetime;
    } else {
      now = DateTime.now();
    }
    final start = startDate;
    if (start == null) return false;
    if (!now.isBefore(start)) return true;
    return false;
  }

  bool hasEnded({DateTime? datetime}) {
    late DateTime now;
    if (datetime != null) {
      now = datetime;
    } else {
      now = DateTime.now();
    }
    final end = endDate;
    if (end == null) return false;
    if (now.isAfter(end)) return true;
    return false;
  }

  bool get scheduledToday {
    if (!hasStarted()) return false;
    if (hasEnded()) return false;
    final now = DateTime.now();
    final todayWkDay = now.weekday;
    if (!(days ?? []).contains(todayWkDay)) return false;
    final start = startDate;
    if(frequency!.isMonthlyOrMore){
      int monthsDiff = GregorianDate.differenceInMonths(start!, now).months;
      return now.isNthWeek(monthlyOccurrenceType!) && monthsDiff % frequency!.occurrenceFrequencyMonthly == 0;
    } else if (now.difference(start!).inDays < 7 ||
        (now.difference(start).inDays ~/ 7) % frequency!.occurrenceFrequency == 0) {
      return true;
    }
    return false;
  }

  bool scheduledXDay(DateTime day) {
    if (!hasStarted(datetime: day)) return false;
    if (hasEnded(datetime: day)) return false;
    final now = day;
    final todayWkDay = now.weekday - 1;
    if (!(days ?? []).contains(todayWkDay)) return false;
    final start = startDate;
    if (frequency!.isMonthlyOrMore && (monthlyOccurrenceType != null)) {
      int monthsDiff = GregorianDate.differenceInMonths(DateTime(start!.year, start.month, 1), now).months;
      
      return now.isNthWeek(monthlyOccurrenceType!) && monthsDiff % frequency!.occurrenceFrequencyMonthly == 0;
    } else if (now.difference(start!).inDays < 7 ||
        (now.difference(start).inDays ~/ 7) % frequency!.occurrenceFrequency == 0) {
      return true;
    }
    return false;
  }

  bool get isThisWeek {
    if (!hasStarted()) return false;
    if (hasEnded()) return false;
    if (sets == null) return false;
    final now = DateTime.now();
    final start = startDate;
    final mondayThisWeek = now.subtract(Duration(days: now.weekday - 1));
    final mondayOfStart = start!.subtract(Duration(days: start.weekday - 1));
    final weeksPassed = mondayThisWeek.difference(mondayOfStart).inDays ~/ 7;
    if (weeksPassed % sets! == 0) return true;
    return false;
  }

  static List<UnitType> actionStepAvailableUnits = [
    UnitType.sec,
    UnitType.min,
    UnitType.hr,
    UnitType.km,
    UnitType.mi,
    UnitType.g,
    UnitType.kg,
    UnitType.lb,
    UnitType.oz,
    UnitType.l,
    UnitType.kcal,
    UnitType.amount
  ];

  String getFrequencyString(Frequency? freq) {
    if (freq == null) {
      return "";
    } else {
      return freq.displayName;
    }
  }

  String? validate(DateTime goalStartDate, {bool isEdit = false}) {
    if (action == null || action!.trim().isEmpty) return AppLanguage.titleError;
    if (frequency == null) return AppLanguage.weeklyError;
    if (unit == null) return AppLanguage.unitError;
    if (amount == null || amount!.toString().trim().isEmpty) return AppLanguage.amountError;
    if (!lowIntensity && !midIntensity && !highIntensity) {
      return AppLanguage.actionStepNoIntensityError;
    }
    if (days == null || days!.isEmpty) return AppLanguage.noDaysError;
    if (startDate == null) return AppLanguage.noStartDateError;
    if (startDate!.isBefore(goalStartDate) && !isEdit) return AppLanguage.startHasPassedError;
    if (endDate == null) return AppLanguage.noEndDateError;
    if (startDate!.compareTo(endDate!) == 1) return AppLanguage.endIsImpossibleError;
    return null;
  }

  static ActionStep defaultStep1() {
    return ActionStep(
        action: AppLanguage.defaultActionStep1,
        startDate: Goal.defaultGoalStartDate,
        endDate: Goal.defaultGoalEndDate,
        days: [0, 1, 2, 3, 4],
        frequency: Frequency(frequencyType: FrequencyType.weekly),
        sets: 0,
        amount: 30,
        unit: Unit(unit: UnitType.min),
        id: '${DateTime.now().toUtc().forID}1',
        lowIntensity: true);
  }

  static ActionStep defaultStep2() {
    return ActionStep(
        action: AppLanguage.defaultActionStep2,
        startDate: Goal.defaultGoalStartDate,
        endDate: Goal.defaultGoalEndDate,
        days: [0, 1, 2, 3, 4, 5, 6],
        frequency: Frequency(frequencyType: FrequencyType.weekly),
        sets: 0,
        amount: 1,
        unit: Unit(unit: UnitType.min),
        id: '${DateTime.now().toUtc().forID}2',
        lowIntensity: true);
  }

  static ActionStep defaultStep3() {
    return ActionStep(
        action: AppLanguage.defaultActionStep3,
        startDate: Goal.defaultGoalStartDate,
        endDate: Goal.defaultGoalEndDate,
        days: [0, 1, 2, 3, 4],
        frequency: Frequency(frequencyType: FrequencyType.weekly),
        sets: 0,
        amount: 10,
        unit: Unit(unit: UnitType.amount),
        id: '${DateTime.now().toUtc().forID}3',
        lowIntensity: true);
  }

  static ActionStep defaultStep4() {
    return ActionStep(
        action: AppLanguage.defaultActionStep4,
        startDate: Goal.defaultGoalStartDate,
        endDate: Goal.defaultGoalEndDate,
        days: [0, 1, 2, 3, 4, 5, 6],
        frequency: Frequency(frequencyType: FrequencyType.weekly),
        sets: 0,
        amount: 3.7,
        unit: Unit(unit: UnitType.l),
        id: '${DateTime.now().toUtc().forID}4',
        lowIntensity: true);
  }

  static ActionStep default5kStep(
      {required int startWeeksFromStart,
      required int endWeeksFromStart,
      required double numMiles}) {
    return ActionStep(
      action: AppLanguage.default5kActionStep,
      startDate: Goal.defaultDateFromWeeks(startWeeksFromStart, start: true),
      endDate: Goal.defaultDateFromWeeks(endWeeksFromStart),
      days: getDayList(4),
      frequency: Frequency(frequencyType: FrequencyType.weekly),
      sets: 1,
      amount: numMiles,
      unit: Unit(unit: UnitType.mi),
      id: '${DateTime.now().toUtc().forID}$numMiles',
      lowIntensity: true,
    );
  }

  static ActionStep defaultMarathonStep(
      {required int startWeeksFromStart,
      required int endWeeksFromStart,
      required double numMiles}) {
    return ActionStep(
        action: AppLanguage.defaultMarathonActionStep,
        startDate: Goal.defaultDateFromWeeks(startWeeksFromStart, start: true),
        endDate: Goal.defaultDateFromWeeks(endWeeksFromStart),
        days: getDayList(5),
        frequency: Frequency(frequencyType: FrequencyType.weekly),
        sets: 0,
        amount: numMiles,
        unit: Unit(unit: UnitType.mi),
        id: '${DateTime.now().toUtc().forID}numMiles',
        highIntensity: true);
  }

  static List<int> getDayList(int length) {
    int tomorrow = DateTimeExtension.tomorrow().weekday - 1;
    return [for (var i = tomorrow; i < tomorrow + length; i += 1) i % 7];
  }
}

enum Intensity { easy, medium, intense }

class GoalActionList {
  final List<Goal> allGoals;
  final List<ActionStep> allActionSteps;

  GoalActionList({required this.allGoals, required this.allActionSteps});
}