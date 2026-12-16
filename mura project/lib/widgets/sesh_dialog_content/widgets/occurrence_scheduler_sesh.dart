// import 'package:flutter/material.dart';
// import 'package:mura/extensions/time_of_day.dart';
// import 'package:mura/miscellaneous/constants/app_language.dart';
// import 'package:mura/miscellaneous/constants/dimensions.dart';
// import 'package:mura/objects/occurrence.dart';
// import 'package:mura/miscellaneous/constants/colors.dart';
// import 'package:mura/objects/sesh_program.dart';
// import 'package:mura/screens/seek/widgets/info_key.dart';
// import 'package:mura/widgets/input_fields/dialog_days_of_the_week_chooser.dart';
// import 'package:mura/widgets/input_fields/dialog_time_of_day_chooser.dart';
// import 'package:mura/widgets/space.dart';
// import 'package:mura/widgets/tappables/tappable_icon.dart';
// import 'package:mura/widgets/text_display.dart';
// import 'package:mura/widgets/time_chooser.dart';

// class OccurrenceSchedulerSesh extends StatefulWidget {

//   OccurrenceSchedulerSesh({
//     super.key,
//     required this.sesh,
//     required this.onSeshChange
//   });

//   Sesh sesh;
//   final Function(Sesh) onSeshChange;

//   @override
//   State<OccurrenceSchedulerSesh> createState() => _OccurrenceSchedulerSeshState();
// }

// class _OccurrenceSchedulerSeshState extends State<OccurrenceSchedulerSesh> {
//   GlobalKey<TimeChooserState> startTimeKey = GlobalKey<TimeChooserState>(debugLabel: "1");
//   GlobalKey<TimeChooserState> endTimeKey = GlobalKey<TimeChooserState>(debugLabel: "2");
//   int _activeDay = 0;

//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: [
//         Column(
//           children: [
//             Align(
//               alignment: Alignment.centerLeft,
//               child: Padding(
//                 padding: EdgeInsets.only(left: Dimensions.NORMAL_MARGIN),
//                 child: InfoKey(AppLanguage.days)
//               )
//             ),
//             Space(spacing: Spacing.xsmall),
//             DialogDaysOfTheWeekChooser(
//               onTap: (int index) {
//                 setState(() => _activeDay = index);
//                 startTimeKey.currentState?.resetSelected();
//                 endTimeKey.currentState?.resetSelected();
//               },
//               days: widget.sesh.occurrences!.bothTimesSetDaysList,
//               activeDay: _activeDay,
//             ),
//             Space(),
//             Stack(
//               children: [
//                 Column(
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         _startTime,
//                         Space(spacing: Spacing.small,),
//                         _dash,
//                         Space(spacing: Spacing.small),
//                         _endTime,
//                       ]
//                     ),
//                     _timeError
//                   ]
//                 ),
//                 Visibility(
//                   // Only show when start and end time are both selected for current day
//                   visible: currTime(start: true) != null && currTime(start: false) != null,
//                   child: Align(
//                     alignment: Alignment.centerRight,
//                     child: Padding(
//                       padding: EdgeInsets.only(
//                         top: Dimensions.SLIM_MARGIN,
//                         right: Dimensions.SLIM_MARGIN
//                       ),
//                       child: TappableIcon(
//                         Icons.cancel,
//                         color: AppColors.stopAccent,
//                         onTap: () => _clearDayTimes(),
//                       ),
//                     )
//                   )
//                 )
//               ]
//             )
//           ]
//         )
//       ]
//     );
//   }

//   Widget get _startTime => 
//     DialogTimeChooser(
//       timeChooserKey: startTimeKey,
//       value: currTime(start: true),
//       hint: AppLanguage.startTime,
//       onSelected: (TimeOfDay startTime) {
//         Sesh updatedSesh = Sesh.fromMap(widget.sesh.toMap());
//         OccurrenceList newOccList = OccurrenceList.fromMap(updatedSesh.occurrences!.toMap());
//         newOccList.setOccurrenceTime(index: _activeDay, time: startTime, start: true);
//         updatedSesh.occurrences = newOccList;
//         widget.onSeshChange(updatedSesh);
//       },
//     );

//   Widget get _endTime => 
//     DialogTimeChooser(
//       timeChooserKey: endTimeKey,
//       value: currTime(start: false),
//       hint: AppLanguage.endTime,
//       onSelected: (TimeOfDay endTime) {
//         Sesh updatedSesh = Sesh.fromMap(widget.sesh.toMap());
//         OccurrenceList newOccList = OccurrenceList.fromMap(widget.sesh.occurrences!.toMap());
//         newOccList.setOccurrenceTime(index: _activeDay, time: endTime, start: false);
//         updatedSesh.occurrences = newOccList;
//         widget.onSeshChange(updatedSesh);
//       },
//     );

//    Widget get _dash =>
//     Container(
//       alignment: Alignment.center,
//       height: MediaQuery.of(context).size.height * Dimensions.PU_TEXTBOX_INPUT_HEIGHT_FACTOR * .9,
//       child: Container(
//         color: AppColors.white,
//         height: MediaQuery.of(context).size.height * .007, 
//         width: MediaQuery.of(context).size.width * .05, 
//       )
//     );

//   Widget get _timeError {
//     TimeOfDay? endTime = currTime(start: false);
//     TimeOfDay? startTime = currTime(start: true);
//     bool endTimeBeforeStart = endTime != null && startTime != null && endTime.isBefore(startTime);
//     bool endWithoutStart = startTime == null && endTime != null;
//     return Visibility(
//       child: TextDisplay(
//         text: endTimeBeforeStart ? AppLanguage.endTimeBeforeStartTimeError
//           : AppLanguage.endTimeWithNoStartTime,
//         fontColor: FontColor.error,
//       ),
//       visible: endTimeBeforeStart || endWithoutStart,
//     );
//   }

//   TimeOfDay? currTime({required bool start}) => 
//     widget.sesh.occurrences!.getOccurrenceTime(index: _activeDay, start: start);

//   void _clearDayTimes() {
//     Sesh updatedSesh = Sesh.fromMap(widget.sesh.toMap());
//     OccurrenceList newOccList = OccurrenceList.fromMap(updatedSesh.occurrences!.toMap());
//     newOccList.clearTimesForDay(_activeDay);
//     updatedSesh.occurrences = newOccList;
//     widget.onSeshChange(updatedSesh);
//     startTimeKey.currentState?.resetSelected();
//     endTimeKey.currentState?.resetSelected();
//   }
// }