import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/calendar.dart';
import 'package:mura/widgets/text_display.dart';

class CalendarMonthDisplay extends StatelessWidget {
  const CalendarMonthDisplay({super.key, required this.calMonth, required this.monthOnly});

  final CalendarMonth calMonth;
  final bool monthOnly;

  @override
  Widget build(BuildContext context) {
    if (monthOnly) {
      return Container(
        color: AppColors.offWhite,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: DateFormat('MMMM').format(DateTime(calMonth.year!, calMonth.month!)).split('')
            .map((e) => Padding(
              padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN),
              child: TextDisplay(
                text: e,
                overflow: TextOverflow.visible,
                fontColor: FontColor.hintText,
                fontWeight: FontWeight.w800,
                fontSize: FontSize.huge),
            )).toList()
            
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.only(left: Dimensions.NORMAL_MARGIN),
      child: TextDisplay(
        text: DateFormat('MMM').format(DateTime(calMonth.year!, calMonth.month!)),
        fontWeight: FontWeight.bold,
        fontSize: FontSize.xlarge,
        textAlign: TextAlign.start,
      )
    );
  }
}