import 'package:flutter/material.dart';
import 'package:mura/objects/checklist.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/program/widgets/main_view_content/main_view_content.dart';

class ProgramAgendaMainView extends StatelessWidget {
  const ProgramAgendaMainView(
      {super.key,
      required this.checklist,
      required this.program,
      required this.userInfo,
      required this.isProgramScreens,
      this.onChangeProgram,
      this.mainViewContentKey});
  final Checklist checklist;
  final Program program;
  final UserInfo userInfo;
  final bool isProgramScreens;
  final VoidCallback? onChangeProgram;
  final GlobalKey? mainViewContentKey;

  @override
  Widget build(BuildContext context) {
    double topContentHeight = MediaQuery.of(context).size.height * 0.20;

    return Row(children: [
      Expanded(
        flex: 10,
        child: ProgramViewMainViewContent(
          key: mainViewContentKey,
          program: program,
          height: topContentHeight,
          userInfo: userInfo,
          isAgenda: true,
          isProgramScreens: isProgramScreens,
          onChangeProgram: onChangeProgram,
          checklist: checklist,
        ),
      )
    ]);
  }
}
