import 'package:flutter/material.dart';
import 'package:mura/objects/program_poll.dart';
import 'package:mura/widgets/program_poll/chat_poll/chat_program_poll.dart';

class AggregateTab extends StatelessWidget {
  const AggregateTab({
    super.key,
    required this.poll
  });

  final ProgramPoll? poll;

  @override
  Widget build(BuildContext context) {
    return ChatProgramPoll(
      pollId: poll?.id,
      fullDisplay: true,
      isAggregate: true,
      expiredView: true,
    );
  }
}