import 'package:flutter/material.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tab_content/tabs/questions_tab/widgets/content_row.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tab_content/tabs/questions_tab/widgets/leading_q_display.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tab_content/tabs/questions_tab/widgets/stylings.dart';

class QuestionContent extends StatelessWidget {
  const QuestionContent({
    super.key,
    required this.text,
    required this.index,
    required this.onQuestionContentChange,
    required this.isBcasted
  });

  final String text;
  final int index;
  final Function(String) onQuestionContentChange;
  final bool isBcasted;

  @override
  Widget build(BuildContext context) {
    return ProgramPollContentRow(
      leading: LeadingQuestionDisplay(
        index: index,
        color: ProgramPollStylings.programPollContentColor(text)
      ),
      isQuestion: true,
      initialValue: text,
      onChanged: (String newText) => onQuestionContentChange(newText),
      isBcasted: isBcasted,
    );
  }
}