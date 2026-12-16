import 'package:flutter/material.dart';
import 'package:mura/objects/checklist.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/buttons.dart';

class AgendaPriceButton extends StatefulWidget {
  const AgendaPriceButton(
      {super.key,
      required this.program,
      required this.isProgramScreens, 
      required this.currentUserInfo,
      required this.checklist, required this.editProgramDraft});
  final Checklist checklist;
  final Program program;
  final bool isProgramScreens;
  final UserInfo currentUserInfo;
  final Function() editProgramDraft;

  @override
  State<AgendaPriceButton> createState() =>
      _AgendaPriceButtonState();
}

class _AgendaPriceButtonState
    extends State<AgendaPriceButton> {
  @override
  Widget build(BuildContext context) {
    return PriceButton(
      currentUserInfo: widget.currentUserInfo,
      program: widget.program,
      isProgramScreens: widget.isProgramScreens,
      isAgenda: true,
      checklist: widget.checklist,
      editProgramDraft: widget.editProgramDraft,
    );
  }
}
