import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:mura/controllers/app_preferences.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/extensions/int.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/chat_member.dart';
import 'package:mura/objects/chatroom.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/main_chat_avatar.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';
import 'package:mura/widgets/text_display.dart';

class PchatCard extends StatelessWidget {
  const PchatCard({
    super.key,
    required this.chatInfo,
    required this.database,
    required this.currentUser,
    required this.filterText,
  });

  final ParticipantInfo chatInfo;
  final Database database;
  final String currentUser;
  final String filterText;

  @override
  Widget build(BuildContext context) {
    return DatabaseWidget(
      databaseCall: database.getChatRoomStream(chatInfo.chatId),
      assignId: true,
      pageGenerator: (rawData) => _pageGenerator(context, rawData),
      downloadMethod: DownloadMethod.stream);
  }

  Widget _pageGenerator(BuildContext context , Map<String, dynamic> rawData) {
    ChatRoom chatRoom = ChatRoom.fromMap(rawData);
    if (!chatRoom.title.toLowerCase().contains(filterText)) return SizedBox.shrink();
    bool hasReadLastMessage = true;
    // bool hasChatOpened = chatInfo.lastOpened != null;
    if (chatInfo.lastMessage != null && chatInfo.lastOpened != null) {
      hasReadLastMessage = chatInfo.lastMessage!.datetime.isBefore(chatInfo.lastOpened!) ||
          chatInfo.lastMessage!.author == currentUser;
    }

    final isGroupChat = chatRoom.isGroupChat;
    final isMuraChat = chatRoom.isMuraChat;
    String? otherUserId = !isGroupChat ? chatRoom.participants.firstWhereOrNull((id) => id != currentUser) : null;

    return GlassContainer(
      height: 80,
      onTap: () async {
        database.setChatLastOpened(chatId: chatInfo.chatId, lastOpened: TimeStamp.now());
        Navigation.openChat(
          context,
          chatId: chatInfo.chatId,
          isMuraChat: chatRoom.isMuraChat,
          lastOpened: chatInfo.lastOpened,
        );
      },
      child: Row(
        children: [
          if (!isMuraChat)
            TappableIcon(
              (chatInfo.isStarred) ? Icons.star : Icons.star_border_outlined,
              size: 24,
              color: (chatInfo.isStarred) ? AppColors.secondaryAccent : AppColors.mainAccent,
              onTap: () => database.setChatStarred(
                  chatId: chatInfo.chatId, isStarred: !chatInfo.isStarred),
            ),
        MainChatAvatar(
          otherUserId: otherUserId,
          isGroup: isGroupChat,
          onTap: () {
            if (!isGroupChat && otherUserId != null) {
              Navigation.openProfile(context, userId: otherUserId);
            }
          },
          size: Dimensions.NORMAL_ICON_SIZE),
        Space(spacing: Spacing.small),
        Expanded(
          child: Padding(
              padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FutureBuilder<String>(
                    future: _getChatTitle(chatRoom),
                    builder: (context, snapshot) => TextDisplay(
                          text: snapshot.data ?? chatRoom.title,
                          textAlign: TextAlign.start,
                          maxLines: 1,
                          fontColor: (!hasReadLastMessage)
                              ? FontColor.appAccent
                              : FontColor.primary,
                          fontWeight: (hasReadLastMessage)
                              ? FontWeight.bold
                              : FontWeight.w900,
                          fontSize: FontSize.xlarge,
                          overflow: TextOverflow.ellipsis)
                  ),
                  FutureBuilder<String?>(
                    future: AppPreferences.getChatUnsendMessageContent(chatRoom.chatId),
                    builder: (context, snapshot) {
                      String unSendMessage = snapshot.data ?? "";
                      String? messageContent = unSendMessage.isEmpty
                        ? (chatInfo.lastMessage?.isDeleted ?? false)
                          ? AppLanguage.chatDeletedMessage(chatInfo.lastMessage!)
                          : chatInfo.lastMessage?.content
                        : unSendMessage;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (unSendMessage.isEmpty) _lastMessagePreviewIcon(chatRoom),
                          Expanded(
                            child: RichText(
                              maxLines: 2,
                              textAlign: TextAlign.start,
                              text: TextSpan(
                              children: [
                                if (unSendMessage.isNotEmpty)
                                  TextSpan(
                                    text: "Unsent:",
                                    style: TextStyle(
                                      color: AppColors.mainAccent,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                TextSpan(
                                  text: messageContent ?? "",
                                  style: TextStyle(
                                    color: AppColors.text,
                                    fontWeight: hasReadLastMessage || unSendMessage.isNotEmpty ? FontWeight.bold : FontWeight.w900,
                                  ),
                                ),
                              ],
                            ))),
                      Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          Positioned(
                            top: 0,
                            child: FutureBuilder<int>(
                              future: database.getUnreadMessagesCount(
                                isSeshProgram: false,
                                chatId: chatRoom.chatId,
                                lastOpened: chatInfo.lastOpened ?? DateTime.now()),
                              builder: (context, snapshot) {
                                String unreadMessages = snapshot.data?.customMaxRangePlus(99) ?? "";
                                return Container(
                                  width: _getCircleWidth(unreadMessages),
                                  height: _getCircleWidth(unreadMessages),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: !hasReadLastMessage
                                        ? AppColors.mainAccent
                                        : AppColors.transparent,
                                  ),
                                  child: Center(
                                    child: TextDisplay(
                                      text: !hasReadLastMessage ? unreadMessages : '',
                                      fontWeight: FontWeight.w900,
                                      fontColor: FontColor.white,
                                    ),
                                  ),
                                );
                              }),
                          ),

                          Padding(
                            padding: const EdgeInsets.only(top: Dimensions.SMALL_ICON_SIZE),
                            child: TextDisplay(
                              text: chatInfo.lastMessage?.datetime.chatFormatted ?? "",
                              textAlign: TextAlign.end,
                              maxLines: 1,
                              fontWeight: FontWeight.bold,
                              fontColor: FontColor.feint,
                              overflow: TextOverflow.ellipsis),
                          ),
                        ],
                      ),
                    ]);
                  }
                ),
              ],
            )
          ),
        )
      ],
    ));
  }

  Widget _lastMessagePreviewIcon(ChatRoom chatRoom) {
    if (chatInfo.lastMessage?.image?.isNotEmpty ?? false) {
      return Icon(Icons.photo_outlined, size: Dimensions.SMALL_ICON_SIZE);
    } else if (chatInfo.lastMessage?.pdfDocument?.isNotEmpty ?? false) {
      return Icon(Icons.picture_as_pdf_outlined, size: Dimensions.SMALL_ICON_SIZE);
    } else if (chatInfo.lastMessage?.audio?.isNotEmpty ?? false) {
      return Icon(Icons.mic, size: Dimensions.SMALL_ICON_SIZE);
    } else {
      return SizedBox.shrink();
    }
  }

  double _getCircleWidth(String unreadMessages) {
    switch (unreadMessages.length) {
      case 0:
      case 1:
      case 2:
        return Dimensions.SMALL_ICON_SIZE;
      case 3:
        return Dimensions.MEDIUM_CARD_ROUNDING;
      default:
        return Dimensions.SMALL_ICON_DIAM;
    }
  }

  Future<String> _getChatTitle(ChatRoom chatRoom) async {
    if (chatRoom.title.isNotEmpty) return chatRoom.title;
    if (chatRoom.isGroupChat) {
      Map<String, Map<String, dynamic>> participants = await database.downloadListOfUserInfos(userIds: chatRoom.participants);
      chatRoom.title = participants.values
          .map((e) => "${e[AppConstants.firstName]} ${e[AppConstants.lastName]}")
          .reduce((value, element) => '$value, $element');
    } else {
      String? otherUser = chatRoom.getChatOtherUser(currentUser);
      if (otherUser?.isEmpty ?? true) return chatRoom.title;
      final otheruserInfo = await database.downloadUserInfo(userId: otherUser!);

      chatRoom.title = "${otheruserInfo[AppConstants.firstName]} ${otheruserInfo[AppConstants.lastName]}";
    }
    database.updateChatTitle(chatId: chatRoom.chatId, title: "@@-~-@@:${chatRoom.title}");
    return chatRoom.title;
  }
}
