import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/objects/chatroom.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/chat/prop_model.dart';
import 'package:mura/widgets/chat/widgets/chat_download.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/text_display.dart';

import '../../miscellaneous/constants/dimensions.dart';

class PrivateMessagePU extends StatelessWidget {
  const PrivateMessagePU(
      {super.key,
      required this.isProgram,
      required this.otherUserChatMember,
      required this.currentUserInfo,
      required this.isEllipse});
  
  final UserInfo currentUserInfo;
  final bool isProgram;
  final bool isEllipse;
  final UserInfo otherUserChatMember;


  @override
  Widget build(BuildContext context) {
    Database database = Database(userId: currentUserInfo.userId);
    return FutureBuilder<ChatRoom>(
      future: _getOrCreateChatRoom(database),
      builder: (context, snapshot) {
        String? chatId = snapshot.data?.chatId;
        return PopScope(
          canPop: true,
          onPopInvoked: (didPop) {
            if (chatId?.isNotEmpty ?? false) {
              database.setChatLastOpened(chatId: chatId!, lastOpened: TimeStamp.now());
            }
          },
          child: GlassContainer(
            child: Padding(
              padding: EdgeInsets.only(top: Dimensions.NORMAL_MARGIN),
              child: Column(
                children: [
                  TextDisplay(
                    text: otherUserChatMember.generateFullName(andTitle: true),
                    textAlign: TextAlign.center,
                    fontWeight: FontWeight.w800,
                    fontSize: FontSize.xlarge,
                  ),
                  Expanded(
                    child: chatId?.isEmpty ?? true
                      ? LoadingIndicator()
                      : ChatDownload(
                        propModel: PropModel1(
                          chatId: chatId ?? "",
                          currentUserInfo: currentUserInfo,
                          seshProgram: null,
                          authorId: snapshot.data?.author
                        ),
                        filterTag: isEllipse ? ChatFilter.inquery : ChatFilter.client,
                        bcastedPoll: null,
                        nextPoll: null,
                        onPollChange: (_) {})
                  ),
                ],
              ),
            ),
          ),
        );
      });
  }

  Future<ChatRoom> _getOrCreateChatRoom(Database database) async {
    String currentUserId = currentUserInfo.userId;
    String otherId = otherUserChatMember.userId;
    Map<String, dynamic>? chatData = await database.otherUserChattingWithCurrentUser(otherId);
    if (chatData != null) {
      ChatRoom chatroom = ChatRoom.fromMap(chatData);
      if (!chatroom.participants.contains(currentUserId)) {
        await database.addUserTochat(userToAddId: currentUserId, chatId: chatroom.chatId);
      }
      return chatroom;
    }
    ChatRoom chatRoom = ChatRoom(
      chatId: "",
      title: "",
      hasTitle: false,
      author: currentUserInfo.userId,
      participants: [otherId, currentUserInfo.userId],
      isGroupChat: false,
      isMuraChat: false);
    await database.createChat(
      userIds: [otherId],
      onDone: (id) {
        chatRoom.chatId = id;
      });
    return chatRoom;
  }
}
