import 'package:flutter/material.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/extensions/double.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tab_content/tabs/questions_tab/widgets/stylings.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class ProgramPollContentRow extends StatelessWidget {
  const ProgramPollContentRow({
   super.key,
    required this.leading,
    required this.initialValue,
    this.onChanged,
    required this.isQuestion,
    required this.isBcasted,
    this.isAggregate = false,
    this.percent,
  });

  final Widget leading;
  final String initialValue;
  final Function(String)? onChanged;
  final bool isQuestion;
  final bool isBcasted;
  final bool isAggregate;
  final double? percent;

  @override
  Widget build(BuildContext context) {
    return isAggregate 
    ? Container(
        padding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.thickWhiteBorder,
            width: AppConstants.thickWhiteBorderWidth,
          ),
          borderRadius: BorderRadiusExtension.thickBorderRadius,
          gradient: LinearGradient(
            colors: const [
              AppColors.white,
              AppColors.pollChoiceFill,
              AppColors.transparent,
              AppColors.transparent
            ],
            stops: [
              0,
              (percent ?? 0) / 100,
              (percent ?? 0) / 100,
              1
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              flex: 12,
              child: _text(initialValue, ProgramPollStylings.hasValueColor),
            ),
            _text("${(percent ?? 0).oneDecimalPlace()}%", ProgramPollStylings.hasValueColor),
          ]
        )
      )
    : Align(
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: isQuestion ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Center(child: leading),
          Space(spacing: Spacing.normal,),
          Expanded(
            flex: 8,
            child: isBcasted 
              ? _text(initialValue, ProgramPollStylings.programPollContentColor(initialValue))
              : TextFormField(
                  maxLines: 4,
                  minLines: 1,
                  initialValue: initialValue,
                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.zero,
                    enabledBorder: isQuestion ? InputBorder.none : ProgramPollStylings.inputBorder,
                    border: isQuestion ? InputBorder.none : ProgramPollStylings.inputBorder,
                    isDense: true
                  ),
                  style: TextStyle(
                    fontSize: ProgramPollStylings.programPollQuestionContentSize.fontSize,
                    fontWeight: ProgramPollStylings.programPollContentWeight,
                    color: ProgramPollStylings.programPollContentColor(initialValue).color
                  ),
                  onChanged: (String newText) => onChanged != null ? onChanged!(newText) : null,
                )
              // )
          )
        ]
      )
    );
  }

  Widget _text(String text, FontColor color) => TextDisplay(
    softWrap: true,
    text: text,
    fontSize: isQuestion ? ProgramPollStylings.programPollQuestionContentSize : ProgramPollStylings.programPollCOContentSize,
    fontWeight: ProgramPollStylings.programPollContentWeight,
    fontColor: color
  );
}