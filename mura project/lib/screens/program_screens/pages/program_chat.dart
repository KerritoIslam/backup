import 'dart:async';
import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/utils/chat_types.dart';
import 'package:mura/widgets/chat/chat.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mura/widgets/popups/info_series_popup.dart';


class ProgramChat extends StatefulWidget {
 
   const ProgramChat({
    super.key,
    required this.chatId,
    required this.program,
    this.lastOpened, 
    required this.pageController,
  });
  final String chatId;
  final Program program;
  final DateTime? lastOpened;
  final PageController pageController;

  @override
  State<ProgramChat> createState() => _ProgramChatState();
}

class _ProgramChatState extends State<ProgramChat> {
  final Completer<void> _viewBuiltCompleter = Completer<void>();

  late UserModel userModel;
  late Database database;
  late UserInfo currentUserInfo;
  bool viewHasLoaded = false;
  bool programchatPopUp = false;
  bool programchatCheck = false;
  bool databaseDownloadCheck = false;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) => database
            .updateSeshProgramChatLastOpened(
              seshProgramChatId: widget.chatId,
              userIdJoining: userModel.userId));
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _viewBuiltCompleter.complete());
  }

  @override
  void didChangeDependencies() {
    _viewBuiltCompleter.future.then((_) async {
      if (!viewHasLoaded) {
        viewHasLoaded = true;
        await Future.delayed(Duration(seconds: 2));

        if (!databaseDownloadCheck) {
          currentUserInfo = UserInfo();

          databaseDownloadCheck = true;
          DocumentSnapshot snapshot = await database.downloadUserInfo(userId: userModel.userId);
          currentUserInfo = UserInfo.fromSnapshot(snapshot);
          Future.delayed(Duration(seconds: 0), () {
            programchatCheck = currentUserInfo.infoSeries?.programChat ?? false;
            if (programchatCheck == false && programchatPopUp == false) {
              programchatPopUp = true;
              InfoSeriesPopup.showProgramChatPopUp(context, database, userModel, currentUserInfo);
            }
          });
        }
      }
    });
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    return PopScope(
      onPopInvoked: (canPop) => database
            .updateSeshProgramChatLastOpened(seshProgramChatId: widget.chatId, userIdJoining: userModel.userId),
      child: Chat(
          pageController: widget.pageController,
          chatId: widget.chatId,
          currentUserId: userModel.userId,
          program: widget.program,
          chatType: ChatType.program,
          lastOpened: widget.lastOpened),
    );
  }
}