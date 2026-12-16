import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/chat_member.dart';
import 'package:mura/objects/program_poll.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tab_content/tabs/aggregate_tab.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tab_content/tabs/questions_tab/questions_tab.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tab_content/tabs/villagers_tab.dart';

class ProgramPollTabContent extends StatefulWidget {
  const ProgramPollTabContent({
    super.key,
    required this.controller,
    required this.bcastedPoll,
    required this.nextPoll,
    required this.onPollChange,
    required this.members,
    required this.program
  });

  final TabController controller;
  final ProgramPoll? bcastedPoll;
  final ProgramPoll? nextPoll;
  final Function(ProgramPoll) onPollChange;
  final List<ChatMemberInfo> members;
  final Program program;

  @override
  State<ProgramPollTabContent> createState() => _ProgramPollTabContentState();
}

class _ProgramPollTabContentState extends State<ProgramPollTabContent> {
  ProgramPoll? bcastedPoll;
  ProgramPoll? nextPoll;

  @override
  Widget build(BuildContext context) {
    bcastedPoll = widget.bcastedPoll;
    nextPoll = widget.nextPoll;
    return bcastedPoll != null || nextPoll != null 
      ? Expanded(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: Dimensions.THIN_MARGIN),
          child: TabBarView(
            controller: widget.controller,
            children: [
              QuestionsTab(
                poll: _questionsTabPoll,
                onPollChange: _onPollChange,
                program: widget.program,
              ),
              AggregateTab(poll: bcastedPoll),
              VillagersTab(
                poll: bcastedPoll,
                authorId: widget.program.author,
                members: widget.members)
            ],
          ),
        ),
      )
      : LoadingIndicator();
  }

  void _onPollChange(ProgramPoll editedPoll) {
    if (editedPoll.id! == bcastedPoll?.id!) {
      _onPollChangeHelper(bcastedPoll!, editedPoll);
    } else {
      _onPollChangeHelper(nextPoll!, editedPoll);
    }
  }

  void _onPollChangeHelper(ProgramPoll poll, ProgramPoll editedPoll) {
    poll = editedPoll;
    if (!poll.isBcasted) {
      setState(() => poll.updateQuestionListOnChange());
    }
    widget.onPollChange(poll);
  }

  ProgramPoll? get _questionsTabPoll {
    if (bcastedPoll != null && !bcastedPoll!.pollHasEnded) {
      return bcastedPoll;
    } else {
      return nextPoll;
    }
  }
}