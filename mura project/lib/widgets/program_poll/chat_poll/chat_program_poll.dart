import 'package:flutter/cupertino.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/program_poll.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/program_poll/chat_poll/widgets/date_posted.dart';
import 'package:mura/widgets/program_poll/chat_poll/widgets/question_choice_display.dart';
import 'package:mura/widgets/program_poll/chat_poll/widgets/view_all_questions_results_row.dart';
import 'package:mura/widgets/program_poll/chat_poll/widgets/votes_time_remaining_row.dart';

class ChatProgramPoll extends StatefulWidget {
  const ChatProgramPoll({
    super.key,
    this.pollId,
    this.fullDisplay = false,
    this.isAggregate = false,
    this.villagersView = false,
    this.villagerId,
    this.expiredView = false
  });

  final String? pollId;
  final bool fullDisplay;
  final bool isAggregate;
  final bool villagersView;
  final String? villagerId;
  final bool expiredView;

  @override
  State<ChatProgramPoll> createState() => _ChatProgramPollState();
}

class _ChatProgramPollState extends State<ChatProgramPoll> {

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);
    return widget.pollId != null 
      ? DatabaseWidget(
        databaseCall: database.downloadProgramPollStream(pollId: widget.pollId!),
        downloadMethod: DownloadMethod.stream,
        assignId: true,
        pageGenerator: (Map<String, dynamic> rawData) {
          ProgramPoll poll = ProgramPoll.fromMap(rawData);
          if ((poll.isBcasted && !poll.pollHasEnded) || widget.expiredView) {
            return _content(poll);
          } else {
            return Container();
          }
        }
      )
      : Container();
  }

  Widget _content(ProgramPoll poll) {
    double edgePadding = Dimensions.NORMAL_MARGIN;
    double rounding = 4;
    return Column(
      children: [
        if (!widget.fullDisplay)
          _mainPadding(
            GlassContainer(
              rounding: BorderRadius.all(Radius.circular(rounding)),
              padding: EdgeInsets.only(
                bottom: Dimensions.THIN_MARGIN,
                right: Dimensions.NORMAL_MARGIN,
                left: Dimensions.NORMAL_MARGIN,
              ),
              child: _mainContent(poll)
            ),
            edgePadding
          ),
        if (widget.fullDisplay)
          _mainPadding(
            _mainContent(poll),
            edgePadding + Dimensions.NORMAL_MARGIN
          ),
        if (!widget.fullDisplay)
          ViewAllQuestionsResultsRow(
            poll: poll,
            edgePadding: edgePadding,
            rounding: rounding,
            expiredView: widget.expiredView
          )
        ]
    );
  }

  Widget _mainContent(ProgramPoll poll) {
    return Column(
      children: [
        if (!widget.fullDisplay)
          DatePosted(poll: poll),
        QuestionChoiceDisplay(
          poll: poll,
          refreshPoll: () => setState(() {}),
          fullDisplay: widget.fullDisplay,
          isAggregate: widget.isAggregate,
          villagersView: widget.villagersView,
          villagerId: widget.villagerId,
        ),
        if (!widget.fullDisplay)
          VotesTimeRemainingRow(poll: poll),
      ]
    );
  }

  Widget _mainPadding(Widget child, double edgePadding) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: edgePadding,
        vertical: widget.fullDisplay ? Dimensions.NORMAL_MARGIN : 0
      ),
      child: child
    );
  }
}