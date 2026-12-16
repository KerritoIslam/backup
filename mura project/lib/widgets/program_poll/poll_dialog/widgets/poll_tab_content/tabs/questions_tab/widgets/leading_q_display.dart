import 'package:flutter/material.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tab_content/tabs/questions_tab/widgets/stylings.dart';
import 'package:mura/widgets/text_display.dart';

class LeadingQuestionDisplay extends StatelessWidget {
  const LeadingQuestionDisplay({
    super.key,
    required this.index,
    required this.color
  });

  final int index;
  final FontColor color;

  @override
  Widget build(BuildContext context) {
    return TextDisplay(
      text: "Q${((index + 1).toString())}",
      fontSize: ProgramPollStylings.programPollQuestionContentSize,
      fontWeight: ProgramPollStylings.programPollContentWeight,
      fontColor: color
    );
  }
}