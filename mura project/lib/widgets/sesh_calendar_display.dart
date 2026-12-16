import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';

class CalendarDisplay extends StatelessWidget {
  const CalendarDisplay({super.key, required this.date});

  final DateTime? date;
  final double borderThickness = 2;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      child: Container(
        width: 50,
        padding: EdgeInsets.symmetric(vertical: Dimensions.NORMAL_MARGIN),
        child: Stack(
          children: [
            _mainCalendarContent,
            _calendarHeader
          ],
        )
      ),
    );
  }

  Widget get _mainCalendarContent =>
    Positioned.fill(
      child: Container(
        decoration: _mainCalendarStyles,
        child: date != null
          ? Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround, 
            children: [
              _calendarDay,
              _calendarMonth
            ]
          )
          : Container()
      )
    );
  
  BoxDecoration get _mainCalendarStyles => 
    BoxDecoration(
      border: Border.all(
        color: AppColors.calendarDisplayBorder, width: borderThickness),
      color: AppColors.white,
      borderRadius:
        BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING))
    );
  
  Widget get _calendarDay =>
    Padding(
      padding: EdgeInsets.fromLTRB(0, Dimensions.NORMAL_MARGIN + 2, 0, 0),
      child: TextDisplay(
        text: date != null ? date!.day.toString() : "",
        fontSize: FontSize.xxlarge,
        fontWeight: FontWeight.w600,
        fontColor: FontColor.darkest,
        fontHeight: 1.0
      )
    );

  Widget get _calendarMonth =>
    TextDisplay(
      text: date != null
        ? DateFormat('MMM').format(date!).toUpperCase()
        : "",
      fontSize: FontSize.xsmall,
      fontWeight: FontWeight.w400,
      fontColor: FontColor.darkest,
      fontHeight: .4
    );

  Widget get _calendarHeader =>
    Align(
      alignment: AlignmentDirectional.topCenter,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.tertiaryAccent, width: borderThickness),
          color: AppColors.tertiaryAccent,
          borderRadius: const BorderRadius.all(Radius.circular(1))),
        child: date != null
          ? Padding(
            padding: EdgeInsets.fromLTRB(
              Dimensions.THIN_MARGIN, 0, Dimensions.THIN_MARGIN, 0),
            child: FittedBox(
              child: TextDisplay(
                text: DateFormat('EEEE').format(date!),
                fontSize: FontSize.small,
                fontWeight: FontWeight.w500,
                fontColor: FontColor.white,
                fontFamily: FontFamily.primary,
                fontHeight: 1.0,
              )
            )
          )
          : Container(),
      )
    );
}
