import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/objects/program_poll.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/utils/chat_types.dart';
import 'package:mura/widgets/chat/prop_model.dart';
import 'package:mura/widgets/chat/widgets/chat_download.dart';
import 'package:mura/widgets/database_widget.dart';


class Chat extends StatefulWidget {
  const Chat({
    super.key,
    required this.chatId,
    required this.currentUserId,
    this.chatType = ChatType.private,
    required this.lastOpened,
    this.sesh,
    this.program,
    this.isMuraChat = false,
    this.isHeadVisible,
    this.hasFilter,
    this.pageController,
  });
  
  final ValueNotifier<bool>? hasFilter;
  final String chatId;
  final String currentUserId;
  final ChatType chatType;
  final bool isMuraChat;
  final DateTime? lastOpened;
  final PageController? pageController;
  final ValueNotifier<bool>? isHeadVisible;
  final Sesh? sesh;
  final Program? program;

  @override
  State<Chat> createState() => _ChatState();
}

class _ChatState extends State<Chat> {
  late Database database;
  Timer? _timer;
  ProgramPoll? _bcastedPoll;
  ProgramPoll? _nextPoll;
  bool _createdNewPoll = false;

  @override
  void dispose() {
    if (_timer != null) {
      _timer!.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    database = Database(userId: widget.currentUserId);
    if (widget.chatType.isProgram) {
      if (widget.program?.nextPollId != null) {
        return FutureBuilder(
          future: database.downloadProgramPoll(pollId: widget.program!.nextPollId!),
          builder: (context, AsyncSnapshot nextPollSnapshot) {
            _downloadPoll(nextPollSnapshot, isNext: true);
            if (widget.program!.currentPollId != null) {
              return _bcastedPollStreambuilder;
            } else {
              return _chatBuilder;
            }
          },
        );
      }
      return _bcastedPollStreambuilder;
    }
    return _chatBuilder;
  }



  Widget get _chatBuilder {
    return DatabaseWidget(
      databaseCall: database.getUserInfoStream(userId: widget.currentUserId),
      pageGenerator: (rawData) {
        UserInfo currentUserInfo = UserInfo.fromMap(rawData);
        PropModel1 propModel = PropModel1(
          pageController : widget.pageController,
          chatType: widget.chatType,
          chatId: widget.chatId,
          isMuraChat: widget.isMuraChat,
          seshProgram: widget.program ?? widget.sesh,
          currentUserInfo: currentUserInfo,
        );
        return ChatDownload(
            propModel: propModel,
            hasFilter: widget.hasFilter,
            lastOpened: widget.lastOpened,
            isHeadVisible: widget.isHeadVisible,
            bcastedPoll: _bcastedPoll,
            nextPoll: _nextPoll,
            onPollChange: _onPollChange,
          );
        
      },
      downloadMethod: DownloadMethod.stream);
  }

  StreamBuilder get _bcastedPollStreambuilder => StreamBuilder(
        stream: database.downloadProgramPollStream(pollId: widget.program!.currentPollId!),
        builder: (context, AsyncSnapshot bcastedPollSnapshot) {
          _downloadPoll(bcastedPollSnapshot, isNext: false);
          _bcastedPollTimer();
          return _chatBuilder;
        },
      );

  void _downloadPoll(AsyncSnapshot pollSnapshot, {required bool isNext}) {
    if (pollSnapshot.hasData) {
      Map<String, dynamic> data = DatabaseCleaningMethods.purifyDatabaseSnapshot(pollSnapshot.data, assignId: true);
      ProgramPoll poll = ProgramPoll.fromMap(data);
      if (isNext) {
        _nextPoll = poll;
      } else {
        _bcastedPoll = poll;
      }
    }
  }

  _bcastedPollTimer() {
    if (_bcastedPoll != null) {
      if (!_bcastedPoll!.pollHasEnded && _timer == null) {
        _timer = Timer(_bcastedPoll!.timeRemainingDuration, () {
          _newNextPoll(bcastedPoll: _bcastedPoll!);
        });
        _createdNewPoll = true;
      } else if (_bcastedPoll!.pollHasEnded && _nextPoll == null && !_createdNewPoll) {
        _newNextPoll(bcastedPoll: _bcastedPoll!);
        _createdNewPoll = true;
      }
    }
  }

  void _newNextPoll({required ProgramPoll bcastedPoll}) async {
    if (widget.program!.nextPollId == null) {
      await database.uploadProgramPollToChat(
          chatId: widget.program!.chatId!,
          chatMessage: ChatMessage(
            author: widget.program!.author,
            content: "",
            datetime: bcastedPoll.endTime!,
            isProgramPoll: true,
            programPollId: bcastedPoll.id,
          ).toMap());
      await database.startNewProgramPoll(onDone: (String newPollId) async {
        widget.program!.nextPollId = newPollId;
        await database.updateProgram(widget.program!.id!, widget.program!.toMap());
      });
    }
  }

  void _onPollChange(ProgramPoll editedPoll) async {
    await database.updateProgramPoll(editedPoll.toMap());
    if (editedPoll.startTime != null) {
      widget.program!.nextPollId = null;
      if (widget.program!.currentPollId != null) {
        widget.program!.expiredPollsIds!.add(widget.program!.currentPollId!);
      }
      widget.program!.currentPollId = editedPoll.id;
      await database.updateProgram(widget.program!.id!, widget.program!.toMap());
      if (editedPoll.pollHasEnded) {
        _newNextPoll(bcastedPoll: editedPoll);
      }
    }
    setState(() {});
  }
}