import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/program_poll.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/program_poll/chat_poll/chat_program_poll.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/widgets/text_display.dart';

class ViewAllQuestionsResultsRow extends StatelessWidget {
  const ViewAllQuestionsResultsRow({
    super.key,
    required this.poll,
    required this.edgePadding,
    required this.rounding,
    this.expiredView = false
  });

  final ProgramPoll poll;
  final double edgePadding;
  final double rounding;
  final bool expiredView;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: edgePadding - 3,
        right: edgePadding + 3,
      ),
      child: SectionContainer(
        rounding: BorderRadius.only(
          topLeft: Radius.circular(rounding),
          bottomLeft: Radius.circular(rounding),
          bottomRight: Radius.circular(rounding),
        ),
        width: MediaQuery.of(context).size.width,
        child: TextDisplay(
          textAlign: TextAlign.center,
            text:
                poll.pollHasEnded ? AppLanguage.viewAllResults : AppLanguage.viewAllQuestions(null),
        ),
        onTap: () => SlidingPopUp.slidingPopUpBottom(
          context,
          height: SlidingPopUpHeight.almostFull,
          title: poll.pollHasEnded ? AppLanguage.pollResults : AppLanguage.pollQuestions,
          child: ChatProgramPoll(
            pollId: poll.id!,
            fullDisplay: true,
            expiredView: expiredView
          )
        ),
      )
    );
  }
}