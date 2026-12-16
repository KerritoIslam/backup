import 'package:flutter/material.dart';
import 'package:mura/extensions/string.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/program_poll.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tab_content/tabs/questions_tab/widgets/content_row.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tab_content/tabs/questions_tab/widgets/leading_checkbox_display.dart';

class ChoiceOptionContent extends StatelessWidget {
  const ChoiceOptionContent(
      {super.key,
      required this.choiceOption,
      required this.multiSelect,
      required this.onChoiceOptionChange,
      required this.onMultiSelectChange,
      required this.isBcasted});

  final ProgramPollChoicesOption choiceOption;
  final bool multiSelect;
  final Function(ProgramPollChoicesOption) onChoiceOptionChange;
  final VoidCallback onMultiSelectChange;
  final bool isBcasted;

  @override
  Widget build(BuildContext context) {
    return ProgramPollContentRow(
      leading: LeadingCheckBoxDisplay(
          checked: false,
          color:
              choiceOption.choiceOptionContent.isNotBlank ? AppColors.mainAccent : AppColors.white,
          onChanged: () => isBcasted ? null : onMultiSelectChange(),
          multiSelect: multiSelect),
      initialValue: choiceOption.choiceOptionContent,
      onChanged: (String newText) {
        choiceOption.choiceOptionContent = newText;
        onChoiceOptionChange(choiceOption);
      },
      isQuestion: false,
      isBcasted: isBcasted,
    );
  }
}
