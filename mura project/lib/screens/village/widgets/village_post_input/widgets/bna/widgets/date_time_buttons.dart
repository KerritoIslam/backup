import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';
import 'package:mura/widgets/text_display.dart';

enum DateOrTime { date, time }

class DateTimeButtons extends StatelessWidget {
  const DateTimeButtons({super.key, required this.dateOrTime, required this.onChange});

  final DateOrTime dateOrTime;
  final Function(DateOrTime) onChange;

  @override
  Widget build(BuildContext context) {
    return Positioned(
        bottom: MediaQuery.of(context).size.width * .02,
        right: MediaQuery.of(context).size.width * .02,
        child: Row(
          children: [
            _dateTimeButton(DateOrTime.date),
            TextDisplay(
              text: " | ",
              fontSize: _dateTimeFontSize,
              fontWeight: _dateTimeFontWeight,
              fontColor: FontColor.white,
            ),
            _dateTimeButton(DateOrTime.time)
          ],
        ));
  }

  Widget _dateTimeButton(DateOrTime dot) => TappableText(
      text: dot == DateOrTime.time ? AppLanguage.time : AppLanguage.date,
      fontSize: _dateTimeFontSize,
      fontWeight: _dateTimeFontWeight,
      fontColor: _dateTimeFontColor(dot),
      onTap: () => onChange(dot));

  final FontSize _dateTimeFontSize = FontSize.large;
  final FontWeight _dateTimeFontWeight = FontWeight.bold;
  FontColor _dateTimeFontColor(DateOrTime dot) =>
      dot == dateOrTime ? FontColor.appAccent : FontColor.white;
}
