import 'package:flutter/material.dart';
import 'package:mura/extensions/int.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/program_poll.dart';
import 'package:mura/widgets/text_display.dart';

class VotesTimeRemainingRow extends StatelessWidget {
  const VotesTimeRemainingRow({
    super.key,
    required this.poll
  });

  final ProgramPoll poll;

  @override
  Widget build(BuildContext context) {
    String totalVotes = poll.totalUniqueVotes.thousandsWithCommas;
    return Padding(
      padding: EdgeInsets.only(top: Dimensions.SLIM_MARGIN),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextDisplay(
            text: "$totalVotes ${totalVotes == "1" ? AppLanguage.vote : AppLanguage.votes}"
          ),
          TextDisplay(
            text: poll.timeRemainingString() ?? ""
          ),
        ]
      )
    );
  }
}