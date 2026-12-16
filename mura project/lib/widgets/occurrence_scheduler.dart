import 'package:flutter/material.dart';
import 'package:mura/extensions/time_of_day.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/occurrence.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/input_fields/dialog_days_of_the_week_chooser.dart';
import 'package:mura/widgets/input_fields/dialog_time_of_day_chooser.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/time_chooser.dart';
import 'package:mura/widgets/program_dialog_content/widgets/deet_fields/widgets/border_labelled_box.dart';

class OccurrenceScheduler extends StatefulWidget {
  const OccurrenceScheduler({
    super.key,
    required this.seshProgram,
    required this.onSeshProgramChange,
  });

  final dynamic seshProgram;
  final Function(dynamic) onSeshProgramChange;

  @override
  State<OccurrenceScheduler> createState() => _OccurrenceSchedulerState();
}

class _OccurrenceSchedulerState extends State<OccurrenceScheduler> {
  GlobalKey<TimeChooserState> startTimeKey = GlobalKey<TimeChooserState>(debugLabel: "1");
  GlobalKey<TimeChooserState> endTimeKey = GlobalKey<TimeChooserState>(debugLabel: "2");
  int _activeDay = 0;
  bool isSesh = false;

  @override
  Widget build(BuildContext context) {
    isSesh = widget.seshProgram is Sesh;
    return Stack(
      children: [
        BorderLabelledBox(
          title: AppLanguage.days,
          child: Column(
            children: [
              DialogDaysOfTheWeekChooser(
                onTap: (int index) {
                  setState(() => _activeDay = index);
                  startTimeKey.currentState?.resetSelected();
                  endTimeKey.currentState?.resetSelected();
                },
                days: widget.seshProgram.occurrences!.bothTimesSetDaysList,
                activeDay: _activeDay,
              ),
              Space(),
              Stack(
                children: [
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _startTime,
                          Space(spacing: Spacing.small,),
                          _dash,
                          Space(spacing: Spacing.small),
                          _endTime,
                        ]
                      ),
                      _timeError
                    ]
                  ),
                  Transform.translate(
                    offset: Offset(7,0),
                    child: Visibility(
                      // Only show when start and end time are both selected for current day
                      visible: currTime(start: true) != null && currTime(start: false) != null,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: Dimensions.SLIM_MARGIN,
                            right: Dimensions.SLIM_MARGIN,
                          ),
                          child: TappableIcon(
                            Icons.cancel,
                            color: AppColors.stopAccent,
                            onTap: () => _clearDayTimes(),
                          ),
                        )
                      )
                    ),
                  )
                ]
              )
            ]
          ),
        )
      ]
    );
  }

  Widget get _startTime => 
    DialogTimeChooser(
      timeChooserKey: startTimeKey,
      value: currTime(start: true),
      hint: AppLanguage.startTime,
      onSelected: (TimeOfDay startTime) {
        dynamic updatedSeshProgram;
        if(isSesh){
          updatedSeshProgram = Sesh.fromMap(widget.seshProgram.toMap());
        } else {
          updatedSeshProgram = Program.fromMap(widget.seshProgram.toMap());
        }
        OccurrenceList newOccList = OccurrenceList.fromMap(updatedSeshProgram.occurrences!.toMap());
        newOccList.setOccurrenceTime(index: _activeDay, time: startTime, start: true);
        updatedSeshProgram.occurrences = newOccList;
        widget.onSeshProgramChange(updatedSeshProgram);
      },
    );

  Widget get _endTime => 
    DialogTimeChooser(
      timeChooserKey: endTimeKey,
      value: currTime(start: false),
      hint: AppLanguage.endTime,
      onSelected: (TimeOfDay endTime) {
        dynamic updatedSeshProgram;
        if(isSesh){
          updatedSeshProgram = Sesh.fromMap(widget.seshProgram.toMap());
        } else {
          updatedSeshProgram = Program.fromMap(widget.seshProgram.toMap());
        }
        OccurrenceList newOccList = OccurrenceList.fromMap(widget.seshProgram.occurrences!.toMap());
        newOccList.setOccurrenceTime(index: _activeDay, time: endTime, start: false);
        updatedSeshProgram.occurrences = newOccList;
        widget.onSeshProgramChange(updatedSeshProgram);
      },
    );

   Widget get _dash =>
    Container(
      alignment: Alignment.center,
      height: MediaQuery.of(context).size.height * Dimensions.PU_TEXTBOX_INPUT_HEIGHT_FACTOR * .9,
      child: Container(
        color: AppColors.white,
        height: MediaQuery.of(context).size.height * .007, 
        width: MediaQuery.of(context).size.width * .05, 
      )
    );

  Widget get _timeError {
    TimeOfDay? endTime = currTime(start: false);
    TimeOfDay? startTime = currTime(start: true);
    bool endTimeBeforeStart = endTime != null && startTime != null && endTime.isBefore(startTime);
    bool endWithoutStart = startTime == null && endTime != null;
    return Visibility(
      visible: endTimeBeforeStart || endWithoutStart,
      child: TextDisplay(
        text: endTimeBeforeStart ? AppLanguage.endTimeBeforeStartTimeError
          : AppLanguage.endTimeWithNoStartTime,
        fontColor: FontColor.error,
      ),
    );
  }

  TimeOfDay? currTime({required bool start}) => 
    widget.seshProgram.occurrences!.getOccurrenceTime(index: _activeDay, start: start);

  void _clearDayTimes() {
    dynamic updatedSeshProgram;
        if(isSesh){
          updatedSeshProgram = Sesh.fromMap(widget.seshProgram.toMap());
        } else {
          updatedSeshProgram = Program.fromMap(widget.seshProgram.toMap());
        }
    OccurrenceList newOccList = OccurrenceList.fromMap(updatedSeshProgram.occurrences!.toMap());
    newOccList.clearTimesForDay(_activeDay);
    updatedSeshProgram.occurrences = newOccList;
    widget.onSeshProgramChange(updatedSeshProgram);
    startTimeKey.currentState?.resetSelected();
    endTimeKey.currentState?.resetSelected();
  }
}