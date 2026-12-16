import 'package:flutter/material.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/calendar.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/widgets/text_display.dart';

class CalendarDayCell extends StatelessWidget {
  const CalendarDayCell(
      {super.key, required this.calDay, required this.isSelected, required this.goals, required this.monthonly});

  final CalendarDay calDay;
  final bool isSelected;
  final List<Goal> goals;
  final bool monthonly;

  @override
  Widget build(BuildContext context) {
    return Container(
        margin: EdgeInsets.symmetric(vertical: isSelected ? 0 : Dimensions.THIN_MARGIN),
        padding: EdgeInsets.symmetric(
            horizontal: isSelected ? Dimensions.SLIM_MARGIN : Dimensions.NORMAL_MARGIN),
        width: MediaQuery.of(context).size.width / 7,
        child: Container(
            decoration: _dayStyles,
            child: Stack(
              children: [
                if (calDay.actionSteps.isNotEmpty)
                  Align(
                    alignment: Alignment.topCenter,
                    child: Icon(Icons.circle, size: 10, color: AppColors.calendarDayASDot)),
                Padding(
                  padding: EdgeInsets.only(top: Dimensions.SLIM_MARGIN),
                  child: Align(
                      alignment: Alignment.center,
                      child: TextDisplay(
                        text: calDay.datetime!.day.toString(),
                        fontColor: FontColor.deepBlue,
                      )))
            ])));
  }

  BoxDecoration get _dayStyles {
    bool isToday = calDay.datetime!.isSameDay(DateTime.now());
    bool goalCompletionDate = isGoalCompletionDate;
    return BoxDecoration(
      shape: isToday || isSelected || goalCompletionDate ? BoxShape.rectangle : BoxShape.circle,
      color: _getFillColor(isToday),
      border: _getBorder(isToday: isToday, goalCompletionDate: goalCompletionDate),
    );
  }

  Color? _getFillColor(bool isToday) {
    double opacity = .5;
    if (isSelected) {
      return AppColors.white;
    } else if (calDay.actionSteps.isEmpty) {
      return null;
    } else if (!calDay.datetime!.isAfter(DateTime.now())) {
      if (calDay.actionSteps.every((e) => e.wasDoneOnXDay(calDay.datetime!))) {
        return AppColors.completedActionStep;
      } else if (!calDay.datetime!.isInCurrentWeek) {
        return AppColors.stopAccent.withOpacity(opacity);
      }
    }
    return null;
  }

  BoxBorder? _getBorder({required bool isToday, required bool goalCompletionDate}) {
    if (isToday) {
      return Border.all(width: 1, color: AppColors.deepBlue);
    } else if (goalCompletionDate) {
      return Border.all(width: 3, color: AppColors.goalCompletionDate);
    }
    return null;
  }

  bool get isGoalCompletionDate => goals.where((e) {
        if (e.endDate != null && calDay.datetime != null) {
          return e.endDate!.isSameDay(calDay.datetime!) && !e.calendarDeleted;
        } else {
          return false;
        }
      }).isNotEmpty;
}
