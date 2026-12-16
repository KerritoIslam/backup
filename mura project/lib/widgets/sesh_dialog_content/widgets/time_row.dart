import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/date_chooser.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/time_chooser.dart';
import 'package:mura/widgets/program_dialog_content/widgets/deet_fields/widgets/border_labelled_box.dart';

class TimeRow extends StatelessWidget {
  const TimeRow({
    super.key,
    required this.sesh,
    required this.onChangedSesh,
    required this.setStartDate,
    required this.setStartTime,
    required this.setEndTime,
    required this.startDateFontColor,
    required this.startTimeFontColor,
    required this.endTimeFontColor,
  });

  final Sesh sesh;
  final FontColor startDateFontColor;
  final FontColor startTimeFontColor;
  final FontColor endTimeFontColor;
  final Function(Sesh) onChangedSesh;
  final Function(DateTime) setStartDate;
  final Function(TimeOfDay) setStartTime;
  final Function(TimeOfDay) setEndTime;

  @override
  Widget build(BuildContext context) {
    return BorderLabelledBox(
      title: AppLanguage.date,
      child: Row(
        children: [
          Expanded(
            flex:13,
            child: DateChooser(
              textAlign: TextAlign.center,
              promptText: AppLanguage.select,
              thickWhiteBorder: true,
              onSelected: (DateTime value){
                sesh.startTime = DateTime(
                  value.year, value.month, value.day, 
                  sesh.startTime != null ? sesh.startTime!.hour : value.hour, 
                  sesh.startTime != null ? sesh.startTime!.minute : value.minute
                );
                onChangedSesh(sesh);
                setStartDate(value);
              },
              initialValue: sesh.startTime,
              fontColor: startDateFontColor,
            )
          ),
          sp.Space(spacing: sp.Spacing.normal,),
          Expanded(
            flex:10,
            child: TimeChooser(
              horizontalPadding: Dimensions.THIN_MARGIN,
              hint: AppLanguage.start,
              textAlign: TextAlign.center,
              thickWhiteBorder: true,
              onSelected: (TimeOfDay value){
                sesh.startTime = DateTime(
                  sesh.startTime != null ? sesh.startTime!.year : DateTime.now().year,
                  sesh.startTime != null ? sesh.startTime!.month : DateTime.now().month,
                  sesh.startTime != null ? sesh.startTime!.day : DateTime.now().day,
                  value.hour, value.minute
                );
                onChangedSesh(sesh);
                setStartTime(value);
              },
              initialValue: sesh.startTime != null 
                ? TimeOfDay(hour: sesh.startTime!.hour, minute: sesh.startTime!.minute) 
                : null,
              fontColor: startTimeFontColor,
            ),
          ),
          sp.Space(spacing: sp.Spacing.small,),
          Expanded(
            flex: 2,
            child: Container(
              height: 5,
              color: AppColors.white,
              child: Text(''),
            )
          ),
          sp.Space(spacing: sp.Spacing.small,),
          Expanded(
              flex: 10,
              child: TimeChooser(
                horizontalPadding: Dimensions.THIN_MARGIN,
                textAlign: TextAlign.center,
                hint: AppLanguage.end,
                thickWhiteBorder: true,
                onSelected: (TimeOfDay value) {
                  sesh.endTime = DateTime(
                      sesh.endTime != null ? sesh.endTime!.year : DateTime.now().year,
                      sesh.endTime != null ? sesh.endTime!.month : DateTime.now().month,
                      sesh.endTime != null ? sesh.endTime!.day : DateTime.now().day,
                      value.hour,
                      value.minute);
                  setEndTime(value);
                  onChangedSesh(sesh);
                },
                initialValue: sesh.endTime != null
                    ? TimeOfDay(hour: sesh.endTime!.hour, minute: sesh.endTime!.minute)
                    : null,
                fontColor: endTimeFontColor,
              )),
        ],
      ),
    );
  }
}