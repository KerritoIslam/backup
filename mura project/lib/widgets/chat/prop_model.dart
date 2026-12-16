import 'package:flutter/material.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/utils/chat_types.dart';

class PropModel1 {
  PageController? pageController;
  ChatType chatType = ChatType.private;
  String chatId;
  bool isMuraChat;
  UserInfo currentUserInfo;
  dynamic seshProgram;
  String? authorId;


  PropModel1({
    this.pageController,
    this.chatType = ChatType.private,
    required this.chatId,
    this.isMuraChat = false,
    required this.currentUserInfo,
    required this.seshProgram,
    this.authorId
  });
}

enum ChatFilter { starred, believer, inquery, client, business }
