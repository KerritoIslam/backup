import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/widgets/chat/widgets/chat_app_bar.dart';
import 'package:mura/widgets/pages.dart';
import 'chat.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.chatId, this.isMuraChat = false, required this.lastOpened});

  final String chatId;
  final bool isMuraChat;
  final DateTime? lastOpened;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late Database database;
  late UserModel userModel;
  late final ValueNotifier<bool> _isHeadVisible;
  late final ValueNotifier<bool> _hasFilter;

  @override
  void initState() {
    super.initState();
    _hasFilter = ValueNotifier<bool>(false);
    _isHeadVisible = ValueNotifier<bool>(false);
  }

  @override
  void dispose() {
    super.dispose();
    _hasFilter.dispose();
    _isHeadVisible.dispose();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    return PopScope(
        onPopInvoked: (_) => database
            .setChatLastOpened(chatId: widget.chatId, lastOpened: TimeStamp.now()),
        child: Stack(
          children: [
            BasePage(
            hasAppBar: false,
            child: Chat(
              chatId: widget.chatId,
              currentUserId: userModel.userId,
              hasFilter: _hasFilter,
              isMuraChat: widget.isMuraChat,
              lastOpened: widget.lastOpened,
              isHeadVisible: _isHeadVisible,)
            ),
            ChatAppBar(
              chatId: widget.chatId,
              isHeadVisible: _isHeadVisible,
              hasFilter: _hasFilter)
          ],
        ));
  }
}