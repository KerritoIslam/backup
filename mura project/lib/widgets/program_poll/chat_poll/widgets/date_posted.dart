import 'package:flutter/cupertino.dart';
import 'package:mura/objects/program_poll.dart';
import 'package:mura/widgets/text_display.dart';

class DatePosted extends StatelessWidget {
  const DatePosted({
    super.key,
    required this.poll
  });

  final ProgramPoll poll;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextDisplay(text: poll.postedAgoString ?? "")
    );
  }
}