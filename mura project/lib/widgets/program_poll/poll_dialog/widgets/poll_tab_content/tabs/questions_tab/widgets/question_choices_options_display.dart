import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/program_poll.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tab_content/tabs/questions_tab/widgets/choice_option_content.dart';

class QuestionChoicesOptionsDisplay extends StatelessWidget {
  const QuestionChoicesOptionsDisplay({
    super.key,
    required this.choicesOptions,
    required this.multiSelect,
    required this.onChoiceOptionChange,
    required this.onMultiSelectChange,
    required this.isBcasted
  });

  final List<ProgramPollChoicesOption> choicesOptions;
  final bool multiSelect;
  final Function(ProgramPollChoicesOption) onChoiceOptionChange;
  final VoidCallback onMultiSelectChange;
  final bool isBcasted;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        itemCount: choicesOptions.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: EdgeInsets.symmetric(
              vertical: Dimensions.THIN_MARGIN,
              horizontal: Dimensions.SLIM_MARGIN
            ),
            child: ChoiceOptionContent(
              choiceOption: choicesOptions[index],
              multiSelect: multiSelect,
              onChoiceOptionChange: onChoiceOptionChange,
              onMultiSelectChange: onMultiSelectChange,
              isBcasted: isBcasted,
            )
          );
        }
    );
  }
}