import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/checklist.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/program_screens/pages/program_agenda/widgets/button_count_section/widgets/agenda_price_button.dart';
import 'package:mura/screens/program_screens/pages/program_agenda/widgets/button_count_section/widgets/participant_count.dart';
import 'package:mura/widgets/space.dart';

class ButtonCountSection extends StatelessWidget {
  const ButtonCountSection(
      {super.key,
      required this.program,
      required this.checklist,
      required this.isProgramScreens, required this.currentUserInfo, required this.editProgramDraft});
  final Checklist checklist;
  final Program program;
  final bool isProgramScreens;
  final UserInfo currentUserInfo;
  final Function() editProgramDraft;
  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
        child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
          AgendaPriceButton(
              currentUserInfo: currentUserInfo,
              program: program,
              isProgramScreens: isProgramScreens,
              checklist: checklist, editProgramDraft: () => editProgramDraft(),),
          Space(spacing: Spacing.small),
          ParticipantCount(program: program),
          if (isProgramScreens)
            Space(
              spacing: Spacing.normal,
            )
        ]));
  }
}
