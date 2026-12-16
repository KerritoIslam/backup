import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/chat_member.dart';
import 'package:mura/objects/program_poll.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tab_content/poll_tab_content.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tabs.dart';

class ProgramPollDialog extends StatefulWidget {
  const ProgramPollDialog({
    super.key,
    required this.bcastedPoll,
    required this.nextPoll,
    required this.onPollChange,
    required this.members,
    required this.showAllTabs,
    required this.program
  });

  final ProgramPoll? bcastedPoll;
  final ProgramPoll? nextPoll;
  final Function(ProgramPoll) onPollChange;
  final List<ChatMemberInfo> members;
  final bool showAllTabs;
  final Program program;

  @override
  State<ProgramPollDialog> createState() => _ProgramPollDialogState();
}

class _ProgramPollDialogState extends State<ProgramPollDialog> with TickerProviderStateMixin {
  late TabController _controller;

  @override
  void initState() {
    _controller = TabController(
      length: widget.showAllTabs ? 3 : 1,
      vsync: this
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Scaffold(
      backgroundColor: AppColors.transparent,
        body: Column(
          children: [
            ProgramPollTabs(controller: _controller),
            ProgramPollTabContent(
              controller: _controller,
              bcastedPoll: widget.bcastedPoll,
              nextPoll: widget.nextPoll,
              onPollChange: widget.onPollChange,
              members: widget.members,
              program: widget.program
            )
          ],
        )
      )
    );
  }
}