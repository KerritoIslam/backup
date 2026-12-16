import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/objects/chatroom.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/chat_bubble/chat_bubble.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/invite/widgets/star_icon.dart';
import 'package:mura/widgets/chat/prop_model.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/space.dart';

class StarredMessagesList extends StatelessWidget {
  final ChatRoom chatRoom;
  final String currentUser;
  final ValueNotifier<ChatMessage?> replyChatMessage;
  final ValueNotifier<ChatMessage?> selectedChatMessage;
  final ValueNotifier<bool> isEditable;
  final PropModel1 propModel;
  final Function(String value)? scrollToChat;

  const StarredMessagesList({
    required this.propModel,
    required this.currentUser,
    required this.chatRoom,
    super.key,
    required this.replyChatMessage,
    required this.selectedChatMessage,
    required this.isEditable,
    required this.scrollToChat,
  });

  @override
  Widget build(BuildContext context) {
    Database database = Database(userId: currentUser);
    final extraViewInsetBottom =
        MediaQuery.of(context).viewInsets.bottom * 0.158;
    return Expanded(
      child: DatabaseWidget(
          databaseCall: database.getStarredMessages(
              isSeshProgram: propModel.chatType.isSeshOrProgram,
              chatId: propModel.chatId),
          isDownloadingCollection: true,
          pageGenerator: (rawData) {
            List starredMessages = rawData[AppConstants.content];
            return ListView(
              children: [
                SizedBox(height: extraViewInsetBottom),
                Space(spacing: Spacing.small),
                ...starredMessages.map((messageData) {
                  ChatMessage message = ChatMessage.fromMap(messageData);
                  return Row(
                    children: [
                      StarIcon(
                        key: UniqueKey(),
                        callBack: () {
                          message.starredMemberId?.remove(currentUser);
                          _unStarMessage(message: message, database: database);
                        },
                      ),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: Dimensions.LARGE_MARGIN),
                          child: ChatBubble(
                            onTap: () {
                              Navigator.pop(context);
                              scrollToChat?.call(message.id ?? "");
                            },
                            propModel: propModel,
                            chatRoom: chatRoom,
                            isStar: true,
                            chatMessage: message,
                            currentUser: currentUser,
                            isEditable: isEditable,
                            selectedChatMessage: selectedChatMessage,
                            replyChatMessage: replyChatMessage,
                            isCurrentUser: currentUser == message.author,
                            key: key,
                          ),
                        ),
                      ),
                    ],
                  );
                })
              ],
            );
          },
          downloadMethod: DownloadMethod.stream),
    );
  }

  _unStarMessage(
      {required ChatMessage message, required Database database}) async {
      propModel.chatType.isSeshOrProgram
        ? database.updateSeshProgramChatMessage(chatId: propModel.chatId, message: message.toMap(), messageId: message.id ?? "")
        : database.updateChatMessage(chatId: propModel.chatId, message: message.toMap(), messageId: message.id ?? "");
  }
}
