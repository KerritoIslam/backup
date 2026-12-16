import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/program_poll.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tab_content/tabs/questions_tab/widgets/content_row.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tab_content/tabs/questions_tab/widgets/leading_checkbox_display.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tab_content/tabs/questions_tab/widgets/leading_q_display.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tab_content/tabs/questions_tab/widgets/stylings.dart';

class QuestionChoiceDisplay extends StatelessWidget {
  const QuestionChoiceDisplay({
    super.key,
    required this.poll,
    this.fullDisplay = true,
    required this.refreshPoll,
    this.isAggregate = false,
    this.villagersView = false,
    this.villagerId,
  });

  final ProgramPoll poll;
  final bool fullDisplay;
  final VoidCallback refreshPoll;
  final bool isAggregate;
  final bool villagersView;
  final String? villagerId;

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);
    List<ProgramPollQuestion> questions = [];
    if (poll.questions != null) {
      if (villagersView) {
        questions = poll.questions!.where((q) => (q.choicesOptions ?? [])
          .where((co) => (co.votes ?? []).contains(villagerId)).isNotEmpty).toList();
      } else {
        questions = poll.questions!;
      }
    }
    return ListView.builder(
      shrinkWrap: true,
      itemCount: fullDisplay ? questions.length : 1,
      itemBuilder: (context, indexQ) {
        ProgramPollQuestion question = questions[indexQ];
        List<ProgramPollChoicesOption> choicesOptions = [];
        if (question.choicesOptions != null) {
          if (villagersView) {
            choicesOptions = question.choicesOptions!
              .where((co) => (co.votes ?? []).contains(villagerId)).toList();
          } else {
            choicesOptions = question.choicesOptions!;
          }
        }
        return Padding(
          padding: EdgeInsets.symmetric(vertical: fullDisplay ? Dimensions.SLIM_MARGIN : 0),
          child: Column(
            children: [
              ProgramPollContentRow(
                leading: LeadingQuestionDisplay(
                  index: indexQ,
                  color: ProgramPollStylings.hasValueColor,
                ),
                initialValue:  question.questionContent,
                isQuestion: true,
                isBcasted: true,
              ),
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: choicesOptions.length,
                itemBuilder: (context, indexCO) {
                  ProgramPollChoicesOption co = choicesOptions[indexCO];
                  int totalVotes = poll.totalUniqueVotes;
                  List<String> votes = co.votes ?? [];
                  return ProgramPollContentRow(
                    leading: LeadingCheckBoxDisplay(
                      checked: votes.contains(userModel.userId),
                      color: ProgramPollStylings.hasValueColor.color,
                      multiSelect: question.multiSelect,
                      onChanged: () => villagersView ? null : _onCheckBoxClick(database, userModel, co, question),
                    ),
                    initialValue: co.choiceOptionContent,
                    isQuestion: false,
                    isBcasted: true,
                    isAggregate: (poll.pollHasEnded && !villagersView) ? true : isAggregate,
                    percent: votes.isNotEmpty ? votes.length / totalVotes * 100 : null
                  );
                },
              ),
              if (fullDisplay && indexQ != questions.length - 1)
                Container(
                  width: MediaQuery.of(context).size.width * .7,
                  padding: EdgeInsets.only(top: Dimensions.SLIM_MARGIN * 3), 
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(width: 2, color: AppColors.white)
                    ),
                  ),
                )
            ],
          )
        );
      }
    );
  }

  void _onCheckBoxClick(Database database, UserModel userModel, ProgramPollChoicesOption co, ProgramPollQuestion question) async {
    List<String> votes = (co.votes ?? []);
    if (!question.multiSelect && question.choicesOptions != null) {
      question.choicesOptions!.where((e) => e.index != co.index)
        .forEach((choice) => (choice.votes ?? []).remove(userModel.userId));
    }
    if (votes.contains(userModel.userId)) {
      votes.remove(userModel.userId);
    } else {
      votes.add(userModel.userId);
    }
    await database.updateProgramPoll(poll.toMap());
    refreshPoll();
  }
}