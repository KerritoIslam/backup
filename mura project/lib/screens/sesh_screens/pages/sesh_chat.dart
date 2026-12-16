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

class SeshChat extends StatefulWidget {
  const SeshChat(
      {super.key,
      required this.chatId,
      required this.sesh,
      required this.pageController,
      this.lastOpened});

  final String chatId;
  final Sesh sesh;
  final DateTime? lastOpened;
  final PageController pageController;

  @override
  State<SeshChat> createState() => _SeshChatState();
}

class _SeshChatState extends State<SeshChat> {
  final Completer<void> _viewBuiltCompleter = Completer<void>();

  late UserModel userModel;
  late Database database;
  late String currentUser;
  late UserInfo currentUserInfo;
  bool viewHasLoaded = false;
  bool seshchatPopUp = false;
  bool seshchatCheck = false;
  bool databaseDownloadCheck = false;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      database.updateSeshProgramChatLastOpened(
          seshProgramChatId: widget.chatId, userIdJoining: userModel.userId);
    });
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewBuiltCompleter.complete();
    });
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    currentUser = userModel.userId;

    _viewBuiltCompleter.future.then((_) async {
      if (!viewHasLoaded) {
        viewHasLoaded = true;
        await Future.delayed(Duration(seconds: 2));

        if (!databaseDownloadCheck) {
          currentUserInfo = UserInfo();

          databaseDownloadCheck = true;
          DocumentSnapshot snapshot =
              await database.downloadUserInfo(userId: userModel.userId);
          currentUserInfo = UserInfo.fromSnapshot(snapshot);
          Future.delayed(Duration(seconds: 0), () {
            seshchatCheck = currentUserInfo.infoSeries?.seshChat ?? false;
            if (seshchatCheck == false && seshchatPopUp == false) {
              seshchatPopUp = true;
              InfoSeriesPopup.showSeshChatPopUp(
                  context, currentUserInfo, database, userModel);
            }
          });
        }
      }
    });
    return PopScope(
        onPopInvoked: (canPop) => database.updateSeshProgramChatLastOpened(
            seshProgramChatId: widget.chatId, userIdJoining: userModel.userId),
        child: Chat(
          pageController: widget.pageController,
          currentUserId: userModel.userId,
          chatId: widget.chatId,
          sesh: widget.sesh,
          lastOpened: widget.lastOpened,
          chatType: ChatType.sesh,
        ));
  }
}
