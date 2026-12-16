import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/calendar.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/screens/profile/tab_contents/main_profile_content/widgets/bottom_tabs_section/main_tab_bar_view/widgets/goals_tab_content/widgets/calendar/widgets/action_steps_bubbles.dart';
import 'package:mura/screens/profile/tab_contents/main_profile_content/widgets/bottom_tabs_section/main_tab_bar_view/widgets/goals_tab_content/widgets/calendar/widgets/cal_mon_display.dart';
import 'package:mura/screens/profile/tab_contents/main_profile_content/widgets/bottom_tabs_section/main_tab_bar_view/widgets/goals_tab_content/widgets/calendar/widgets/calendar_day_cell.dart';

class CalendarRows extends StatelessWidget {
  const CalendarRows(
      {super.key,
      required this.calMonth,
      required this.onSelectDay,
      required this.selectedDay,
      required this.selectedMonth,
      required this.monthOnly,
      required this.markStepDone,
      required this.updateActionStep,
      required this.goals});

  final CalendarMonth calMonth;
  final Function(int, int) onSelectDay;
  final int? selectedDay;
  final int? selectedMonth;
  final bool monthOnly;
  final Function(int, int) markStepDone;
  final Function(int, int, ActionStep) updateActionStep;
  final List<Goal> goals;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (!monthOnly)
          SizedBox(
              height: CalendarMonth.calRowHeight(context),
              child: Align(
                  alignment: Alignment.centerLeft,
                  child: CalendarMonthDisplay(calMonth: calMonth, monthOnly: true))),
        ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: calMonth.numOfRows,
          itemBuilder: (context, rowIndex) {
            int? rowIndexOfDay = calMonth.getRowIndexByDay(selectedDay);
            int? dayIndexOfDay = calMonth.getDayIndexByDay(selectedDay);
            bool expanded = rowIndexOfDay == rowIndex && calMonth.month == selectedMonth;
            late CalendarDay currCalDay;
            if (expanded) {
              currCalDay =
                  calMonth.days![calMonth.getDay(rowIndex: rowIndex, dayIndex: dayIndexOfDay) - 1];
            }
            return Container(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(width: 2, color: AppColors.white)),
                color: AppColors.offWhite,
              ),
              width: MediaQuery.of(context).size.width,
              height: expanded
                  ? CalendarMonth.expandedCalRowHeight(context)
                  : CalendarMonth.calRowHeight(context),
              child: Column(
                children: [
                  Expanded(
                    flex: 3,
                    child: Row(
                      children: [
                        Expanded(
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: 7,
                            itemBuilder: (context, dayIndex) {
                              int dayNum = calMonth.getDay(rowIndex: rowIndex, dayIndex: dayIndex);
                              if (dayNum > 0) {
                                CalendarDay calDay = calMonth.days![dayNum - 1];
                                return GestureDetector(
                                  onTap: () {
                                    if (calDay.actionSteps.isNotEmpty) {
                                      onSelectDay(calDay.datetime!.day, calMonth.month!);
                                    }
                                  },
                                  child: CalendarDayCell(
                                    calDay: calDay,
                                    monthonly: monthOnly,
                                    isSelected: expanded && dayIndexOfDay == dayIndex,
                                    goals: goals,
                                  ),
                                );
                              }
                              return Container(width: MediaQuery.of(context).size.width / 7);
                              
                            },
                          ),
                        )
                      ],
                    ),
                  ),
                  if (expanded)
                    Expanded(
                      flex: 12,
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        color: AppColors.white,
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: ActionStepsBubbles(
                            actionSteps: currCalDay.actionSteps,
                            datetime: currCalDay.datetime!,
                            markStepDone: markStepDone,
                            updateActionStep: updateActionStep,
                          ),
                        ),
                      ),
                    )
                ],
              ),
            );
          },
        )
      ],
    );
  }
}
