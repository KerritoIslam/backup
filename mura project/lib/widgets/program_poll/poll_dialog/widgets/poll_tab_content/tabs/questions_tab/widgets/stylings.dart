import 'package:flutter/material.dart';
import 'package:mura/extensions/string.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/widgets/text_display.dart';

class ProgramPollStylings {
  static UnderlineInputBorder get inputBorder => UnderlineInputBorder(
    borderSide: BorderSide(
      width: 1,
      color: AppColors.white
    ),
  );

  static FontColor programPollContentColor(String text) => text.isNotBlank ? hasValueColor : FontColor.white;

  static FontColor hasValueColor = FontColor.deepBlue;

  static FontSize programPollCOContentSize = FontSize.large;
  static FontSize programPollQuestionContentSize = FontSize.xlarge;
  static FontWeight programPollContentWeight = FontWeight.bold;
}