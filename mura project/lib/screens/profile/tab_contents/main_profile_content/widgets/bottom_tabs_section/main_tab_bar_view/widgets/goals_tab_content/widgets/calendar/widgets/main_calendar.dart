import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/screens/profile/tab_contents/main_profile_content/widgets/bottom_tabs_section/main_tab_bar_view/widgets/goals_tab_content/widgets/calendar/widgets/calender_lable_tags.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/calendar.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/objects/profile_restriction.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/popups/info_series_popup.dart';

import 'cal_bottom_btns.dart';
import 'cal_mon_display.dart';
import 'cal_year_picker.dart';
import 'calendar_days_of_wk.dart';
import 'calendar_rows.dart';

class MainCalendar extends StatefulWidget {
  const MainCalendar({
    super.key,
    required this.calenderNotifier,
    required this.scrollController,
    required this.userInfo,
    required this.goalActionList,
  });

  final ValueNotifier<CalenderNotifierObject> calenderNotifier;
  final ScrollController scrollController;
  final UserInfo userInfo;
  final GoalActionList goalActionList;

  @override
  State<MainCalendar> createState() => _MainCalendarState();
}

class _MainCalendarState extends State<MainCalendar> {
  final Completer<void> _viewBuiltCompleter = Completer<void>();

  late Database database;
  late UserModel userModel;


  bool _monthOnly = true;
  int _selectedYear = DateTime.now().year;
  int? _selectedDay;
  int? _selectedMonth;
  bool _scrolledToMonth = false;

  final Map<int, double> _yearOffsets = {};
  List<CalendarMonth> calendarMonths = [];

  bool calendarPopUp = false;
  bool calendarCheck = false;
  bool databaseDownloadCheck = false;

  @override
  void initState() {
    widget.calenderNotifier.value = CalenderNotifierObject(scrollToTop: false, isCalender: true, isCurrentMonth: false);
    widget.calenderNotifier.addListener(() {
      if(widget.calenderNotifier.value.scrollToTop) {
        _calculateOffset(calendarMonths).then((value) {
          widget.calenderNotifier.value = CalenderNotifierObject(
            scrollToTop: true, 
            isCalender: true, 
            isCurrentMonth: false
          );
        });
      }
    });
    widget.scrollController.addListener(() {
      double offset = widget.scrollController.offset;
      for (MapEntry<int, double> pair in _yearOffsets.entries) {
        if (_yearOffsets.keys.contains(pair.key)) {
          if (offset >= pair.value && offset < _yearOffsets[pair.key + 1]!) {
            setState(() {
              _selectedYear = pair.key;
            });
          }
        }
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => _viewBuiltCompleter.complete());
    super.initState();
  }

  @override
  void didChangeDependencies() {
    _viewBuiltCompleter.future.then((_) async {
      if (!databaseDownloadCheck) {
        databaseDownloadCheck = true;
        DocumentSnapshot snapshot =
            await database.downloadUserInfo(userId: userModel.userId);
        UserInfo currentUserInfo = UserInfo.fromSnapshot(snapshot);
        Future.delayed(Duration(seconds: 1), () {
          calendarCheck = currentUserInfo.infoSeries?.calendar ?? false;
          if (calendarCheck == false && !calendarPopUp) {
            calendarPopUp = true;

            InfoSeriesPopup.showCalendarPopUp(context, currentUserInfo, database, userModel);
          }
        });
      }
    });
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);

    calendarMonths = [];
    if (_monthOnly) {
      calendarMonths.add(CalendarMonth(dateTime: DateTime.now(), allActionSteps: widget.goalActionList.allActionSteps));
    } else {
      for (int year in _yearsList) {
        for (int x = 1; x <= 12; x++) {
          calendarMonths.add(CalendarMonth(dateTime: DateTime(year, x), allActionSteps: widget.goalActionList.allActionSteps));
        }
      }
      if (!_scrolledToMonth) {
        _calculateOffset(calendarMonths);
      }
    }
    if (calendarMonths.isEmpty) return LoadingIndicator();

    DateTime now = DateTime.now();

    return Column(
      children:[
        SizedBox(
          height: CalendarMonth.calRowHeight(context),
          child: Row(
            mainAxisAlignment: !_monthOnly ? MainAxisAlignment.end : MainAxisAlignment.spaceBetween,
            children: [
              if (_monthOnly)
                CalendarMonthDisplay(calMonth: calendarMonths.firstWhere((e) => e.year == now.year && e.month == now.month), monthOnly: false),
              ...[
                if (userModel.userId == widget.userInfo.userId) ...[
                  CalendarAllMonthButton(
                    onAllMonthClick: _onAllMonthClick,
                    monthOnly: _monthOnly
                  ),
                ],
                if (!_monthOnly)
                  CalendarYearPicker(
                    selectedYear: _selectedYear,
                    userInfo: widget.userInfo,
                    onSelectedYearChange: (int year) => widget.scrollController
                      .animateTo(_yearOffsets[year]!,
                        duration: Duration(milliseconds: 500),
                        curve: Curves.ease),
                  ),
              ]
            ]
          ),
        ),
        CalendarDaysOfWeekRow(),
        Expanded(
          child: ListView.builder(
            controller: widget.scrollController,
            shrinkWrap: true,
            itemCount: calendarMonths.length,
            padding: EdgeInsets.only(bottom: Dimensions.NORMAL_MARGIN),
            itemBuilder: (context, index) {
              if (_monthOnly) {
                return Column(
                  children: [
                    _buildCalendarRow(0),
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: Dimensions.NORMAL_MARGIN),
                      child: CalenderLableTags(calMonth: calendarMonths.first),
                    )
                  ],
                );
              }
              return _buildCalendarRow(index);
            })),
    ]);
  }

  Widget _buildCalendarRow(int index) => CalendarRows(
      calMonth: calendarMonths[index],
      onSelectDay: _onSelectDay,
      selectedDay: _selectedDay,
      selectedMonth: _selectedMonth,
      monthOnly: _monthOnly,
      markStepDone: (int goalIndex, int stepIndex) => setState(() {
            int index = widget.goalActionList.allActionSteps.indexWhere(
                (e) => e.goalIndex == goalIndex && e.stepIndex == stepIndex);
            widget.goalActionList.allActionSteps[index].markDoneXday(context,
                xday: DateTime(_selectedYear, _selectedMonth!, _selectedDay!));
          }),
      updateActionStep: (int goalIndex, int index, ActionStep step) {
        widget.goalActionList.allGoals[goalIndex].updateActionStep(index, step);
        database.updateUserGoals(widget.goalActionList.allGoals
            .where((e) => !e.calendarDeleted)
            .map((goal) => goal.toMap())
            .toList());
      },
      goals: widget.goalActionList.allGoals);

  Future<void> _calculateOffset(List<CalendarMonth> calendarMonths) async {
    double currMonthOffset = 0;
    DateTime now = DateTime.now();
    for (int year in _yearsList) {
      for (int x = 1; x <= 12; x++) {
        if (x == 1) _yearOffsets[year] = currMonthOffset;
        CalendarMonth calMonth = calendarMonths.singleWhere((e) => e.month == x && e.year == year);
        if (calMonth.year == now.year && calMonth.month == now.month) {
          await widget.scrollController.animateTo(currMonthOffset,
              duration: Durations.long2, curve: Curves.ease);
          _scrolledToMonth = true;
          return;
        }
        currMonthOffset +=
            calMonth.getHeight(context, expandedMonth: _selectedMonth, expandedYear: _selectedYear);
      }
    }
  }

  void _onAllMonthClick() {
    setState(() {
      _monthOnly = !_monthOnly;
      if (_monthOnly) {
        widget.scrollController
            .animateTo(0, duration: Duration(milliseconds: 500), curve: Curves.ease);
        _scrolledToMonth = false;
      }
    });
  }

  void _onSelectDay(int selectedDay, int selectedMonth) {
    setState(() {
      if (selectedDay == _selectedDay && selectedMonth == _selectedMonth) {
        _selectedDay = null;
        _selectedMonth = null;
      } else {
        _selectedDay = selectedDay;
        _selectedMonth = selectedMonth;
      }
    });
  }
  
  List<int> get _yearsList {
    int thisYear = DateTime.now().year;
    int startYear = widget.userInfo.dateJoinedMura?.year ?? thisYear;
    return List.generate(thisYear + 10 - startYear, (x) => (x + startYear));
  }
}
