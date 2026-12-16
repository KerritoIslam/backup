import 'package:flutter/material.dart';
import 'package:mura/objects/program_poll.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tab_content/tabs/questions_tab/widgets/stylings.dart';
import 'package:mura/widgets/text_display.dart';

class ProgramPollTimeRemainingString extends StatelessWidget {
  const ProgramPollTimeRemainingString({
    super.key,
    required this.poll,
    this.popUpDuration
  });

  final ProgramPoll poll;
  final Duration? popUpDuration;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: TextDisplay(
        fontColor: FontColor.deepBlue,
        fontWeight: ProgramPollStylings.programPollContentWeight,
        fontSize: FontSize.xlarge,
        text: poll.timeRemainingString(duration: popUpDuration) ?? ""
      )
    );
  }
}