import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mura/controllers/app_preferences.dart';
import 'package:mura/extensions/string.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/program_poll.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tab_content/tabs/questions_tab/widgets/question_expandables.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tab_content/tabs/questions_tab/widgets/run_time_input.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tab_content/tabs/questions_tab/widgets/time_remaining_string.dart';

class QuestionsTab extends StatefulWidget {
  const QuestionsTab({
    super.key,
    required this.poll,
    required this.onPollChange,
    required this.program
  });

  final ProgramPoll? poll;
  final Function(ProgramPoll) onPollChange;
  final Program program;

  @override
  State<QuestionsTab> createState() => _QuestionsTabState();
}

class _QuestionsTabState extends State<QuestionsTab> {
  bool? _isBcasted;
  Duration? _timeRemaining;
  Timer? _timer;

  @override
  void initState() {
    _isBcasted = widget.poll?.isBcasted;
    if (_isBcasted ?? false) {
      _timeRemaining = widget.poll?.timeRemainingDuration;
    }
    if (_isBcasted != null && _timeRemaining != null) {
      _bcastedPollTimer();
    }
    super.initState();
  }

  @override
  void dispose() {
    if (_timer != null) {
      _timer!.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    return widget.poll != null 
      ? FutureBuilder(
        future: AppPreferences.getShownProgramPollOptionsChoicesMessage(),
        builder: (context, AsyncSnapshot snapshot) {
          if (snapshot.hasData) {
            return Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: QuestionDialogExpansionPanelList(
                      poll: widget.poll!,
                      onPollChange: widget.onPollChange,
                      shownProgramPollOptionsChoicesMessage: snapshot.data as bool,
                    )
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * Dimensions.PU_TEXTBOX_INPUT_HEIGHT_FACTOR,
                    child:Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: widget.poll!.isBcasted
                          ? ProgramPollTimeRemainingString(
                            poll: widget.poll!,
                            popUpDuration: _timeRemaining,
                          )
                          : ProgramPollRunTimeInput(
                            poll: widget.poll!,
                            onPollChange: widget.onPollChange,
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: !widget.poll!.isBcasted 
                            ? BcastButton(
                              height: double.infinity,
                              onTap: () => _bcastOnTap(userModel),
                            )
                            : EndButton(
                              height: double.infinity,
                              onTap: () {
                                widget.poll!.runTime = DateTime.now().difference(widget.poll!.startTime!);
                                widget.onPollChange(widget.poll!);
                                Navigator.pop(context);
                              }
                            )
                        )
                      ]
                    )
                  )
                ]
              )
            );
          } else {
            return LoadingIndicator();
          }
        }
      )
    : Container();
  }

   void _bcastedPollTimer() {
    if (_timeRemaining! > Duration(seconds: 0) && _timer == null) {
      _timer = Timer.periodic(Duration(seconds: 1), (timer) {
        if (_timeRemaining!.inSeconds == 0) {
          _timer!.cancel();
          widget.onPollChange(widget.poll!);
          Navigator.pop(context);
        } else {
          setState(() => _timeRemaining = _timeRemaining! - Duration(seconds: 1));
        }
      });
    }
  }

  void _bcastOnTap(UserModel userModel) async {
    // If author is only member of program, cannot bcast
    if (widget.program.participantIds.where((id) 
      => id != userModel.userId).isEmpty) {
        AppDialog.messageDialog(context, message: AppLanguage.bcastPollOnlyOneWarning);
    } else {
      widget.poll!.startTime = TimeStamp.now();
      widget.poll!.questions!.removeWhere((q) => q.questionContent.isBlank 
        || q.choicesOptions!.every((co) => co.choiceOptionContent.isBlank));
      for (var q in widget.poll!.questions!) {
        q.choicesOptions!.removeWhere((co) => co.choiceOptionContent.isBlank);
      }
      await widget.onPollChange(widget.poll!);
      setState(() {
        _isBcasted = true;
        _timeRemaining = widget.poll!.timeRemainingDuration;
      });
      _bcastedPollTimer();
    }
  }
}