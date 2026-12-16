import 'package:flutter/material.dart';
import 'package:mura/controllers/app_preferences.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/expansion_tile.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tab_content/tabs/questions_tab/widgets/stylings.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/program_poll.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tab_content/tabs/questions_tab/widgets/question_choices_options_display.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tab_content/tabs/questions_tab/widgets/question_content.dart';

class QuestionDialogExpansionPanelList extends StatefulWidget {
  const QuestionDialogExpansionPanelList({
    super.key,
    required this.poll,
    required this.onPollChange,
    required this.shownProgramPollOptionsChoicesMessage
  });

  final ProgramPoll poll;
  final Function(ProgramPoll) onPollChange;
  final bool shownProgramPollOptionsChoicesMessage;

  @override
  State<QuestionDialogExpansionPanelList> createState() => _QuestionDialogExpansionPanelListState();
}

class _QuestionDialogExpansionPanelListState extends State<QuestionDialogExpansionPanelList> {
  bool? _shownProgramPollOptionsChoicesMessage;

  @override
  void initState() {
    _shownProgramPollOptionsChoicesMessage = widget.shownProgramPollOptionsChoicesMessage;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    
    List<ProgramPollQuestion> questions = widget.poll.questions ?? [];
    return ListView.builder(
      shrinkWrap: true,
      itemCount: questions.length,
      itemBuilder: (context, index) => 
        QuestionExpansionPanel(
          question: questions[index],
          onQuestionChange: (ProgramPollQuestion editedQuestion) {
            questions[index] = editedQuestion;
            widget.poll.questions = questions;
            widget.onPollChange(widget.poll);
          },
          isBcasted: widget.poll.isBcasted,
          shownProgramPollOptionsChoicesMessage: _shownProgramPollOptionsChoicesMessage ?? false,
          onFirstExpansion: () => _shownProgramPollOptionsChoicesMessage = true,
        )
    );
  }
}

class QuestionExpansionPanel extends StatelessWidget {
  const QuestionExpansionPanel({
    super.key,
    required this.question,
    required this.onQuestionChange,
    required this.isBcasted,
    required this.shownProgramPollOptionsChoicesMessage,
    required this.onFirstExpansion
  });
  
  final ProgramPollQuestion question;
  final Function(ProgramPollQuestion) onQuestionChange;
  final bool isBcasted;
  final bool shownProgramPollOptionsChoicesMessage;
  final VoidCallback onFirstExpansion;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Dimensions.THIN_MARGIN),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadiusExtension.thickBorderRadius,
          border: Border.all(
            color: AppColors.thickWhiteBorder,
            width: AppConstants.thickWhiteBorderWidth
          )
        ),
        child: MuraExpansionTile(
          tilePadding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
          minHeight: MediaQuery.of(context).size.height * Dimensions.PU_TEXTBOX_INPUT_HEIGHT_FACTOR,
          controlAffinity: ListTileControlAffinity.trailing,
          iconColor: ProgramPollStylings.programPollContentColor(question.questionContent).color,
          collapsedIconColor: ProgramPollStylings.programPollContentColor(question.questionContent).color,
          mainContent: QuestionContent(
            text: question.questionContent,
            index: question.index,
            onQuestionContentChange: (String editedQuestionContent) {
              question.questionContent = editedQuestionContent;
              onQuestionChange(question);
            },
            isBcasted: isBcasted,
          ),
          children: [
            QuestionChoicesOptionsDisplay(
              choicesOptions: question.choicesOptions ?? [ProgramPollChoicesOption(index: 0)],
              multiSelect: question.multiSelect,
              onMultiSelectChange: () {
                question.multiSelect = !question.multiSelect;
                onQuestionChange(question);
              },
              onChoiceOptionChange: (ProgramPollChoicesOption editedChoiceOption) {
                int index = question.choicesOptions!.indexWhere((e) => e.index == editedChoiceOption.index);
                question.choicesOptions![index] = editedChoiceOption;
                question.updateChoicesOptionsListOnChange();
                onQuestionChange(question);
              },
              isBcasted: isBcasted,
            )
          ],
          onExpansionChanged: (value) {
            if (!shownProgramPollOptionsChoicesMessage) {
              AppDialog.messageDialog(context, message: AppLanguage.programPollOptionsChoicesMessage);
              AppPreferences.setShownProgramPollOptionsChoicesMessage(true);
              onFirstExpansion();
            }
          },
        )
      )
    );
  }
}