import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/extensions/string.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/utils/chat_types.dart';
import 'package:mura/utils/member_title.dart';
import 'package:mura/widgets/avatar.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/audio_chat_bubble.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';
import 'package:mura/widgets/text_display.dart';

class BubbleContent extends StatelessWidget {
  const BubbleContent(
      {super.key,
      required this.isBlueBubble,
      required this.shortestSide,
      required this.chatMessage,
      required this.isReply,
      required this.isCurrentUser,
      required this.isStar,
      required this.chatType,
      required this.setUserFilter,
      required this.setDateFilter,
      required this.setTagFilter,
      required this.replyChatMessage,
      required this.scrollTochat,
      required this.maxLines,
      required this.pdfPreviewWidget,
      required this.getBubbleWidth,
      required this.nullifyMaxlines,
      required this.chatId,
      required this.adminId,
      this.onResendMessage,
      required this.selectedChatMessage,
      required this.hasFilter,
      required this.searchNotifier,
      required this.currentUser});

  final bool isBlueBubble;
  final String adminId;
  final double shortestSide;
  final ChatMessage chatMessage;
  final bool isReply;
  final bool isCurrentUser;
  final bool isStar;
  final ChatType chatType;
  final String chatId;
  final String currentUser;

  final Function(UserInfo memberInfo)? setUserFilter;
  final VoidCallback? onResendMessage;
  final Function(DateTime dateTime)? setDateFilter;
  final Function(String tag, String userId)? setTagFilter;
  final ValueNotifier<ChatMessage?> replyChatMessage;
  final Function(String)? scrollTochat;
  final int? maxLines;
  final Widget pdfPreviewWidget;
  final double getBubbleWidth;
  final VoidCallback nullifyMaxlines;
  final ValueNotifier<ChatMessage?> selectedChatMessage;

  final bool hasFilter;
  final ValueNotifier<String>? searchNotifier;

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        if (!chatMessage.isDeleted)
          ValueListenableBuilder(
            valueListenable: selectedChatMessage, 
            builder: (context, selectedChatBubble, child) {
              if (selectedChatBubble != chatMessage.id) return SizedBox.fromSize();
              return Container(
                width: double.infinity,
                height: Dimensions.NORMAL_SPACE,
                color: AppColors.white,
              );
            }),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING),
            border: isBlueBubble ? null : Border.all(color: AppColors.white, width: 1.5),
          ),
          child: GlassContainer(
              alternateColor: isBlueBubble ? AppColors.responseCard : null,
              noGradient: isBlueBubble ? true : false,
              opacity: isBlueBubble ? 1 : 0.4,
              padding: EdgeInsets.zero,
              rounding: BorderRadius.all(Radius.circular(Dimensions.SMALL_CARD_ROUNDING)),
              child:  Row(children: [
                  if (chatMessage.isReport)
                    Expanded(child: Icon(Icons.flag, size: 50, color: AppColors.stopAccent)),
                  Expanded(
                      flex: 5,
                      child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _topRow(database),
                        if (chatMessage.replyChatId?.isNotEmpty ?? false) _replyMessage(database),
                        if (!isReply && !chatMessage.isDeleted) ...[
                          if (chatMessage.image?.isNotEmpty ?? false) ...[
                            _chatImage,
                            Space(),
                          ],
                          if (chatMessage.pdfDocument?.isNotEmpty ?? false) ...[
                            _pdfViewWidget(context),
                            Space(),
                          ],
                          if (chatMessage.audio?.isNotBlank ?? false) ...[
                            _chatAudioPlayer,
                            Space(),
                          ],
                        ],
                        _taggedSpan,
                        if (_didExceedMaxLines && !chatMessage.isDeleted)
                          _seeMoreText,
                      ])),
                  if (chatMessage.isReport)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
                      child: TappableText(
                        text:
                            "\n${AppLanguage.goToReported} ${ChatMessage.reportSourceTypeToString(chatMessage.reportSourceType, constant: false)?.toLowerCase()}.",
                        fontColor: FontColor.hyperlink,
                        fontWeight: FontWeight.bold,
                        onTap: () {},
                      ),
                    ),
                  if (isReply)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
                      child: IconButton(
                        icon: Icon(
                          Icons.cancel_outlined,
                          color: AppColors.red,
                        ),
                        onPressed: () {
                          replyChatMessage.value = null;
                        },
                      ),
                    )
                ]),
            ),
        ),
      ],
    );
  }

  Widget get _taggedSpan => Row(
      children: [
        Space(spacing: Spacing.small),
        if (isReply && !chatMessage.isDeleted) ...[
          if (chatMessage.image?.isNotEmpty ?? false)
            Avatar(
                sourceUrl: chatMessage.content.isEmpty ? "" : chatMessage.image ?? "",
                height: Dimensions.SMALL_AVATAR_HEIGHT,
                width: Dimensions.SMALL_AVATAR_HEIGHT),
          if (chatMessage.pdfDocument?.isNotEmpty ?? false)
            Icon(Icons.picture_as_pdf, color: isBlueBubble ? AppColors.white : AppColors.black),
          if (chatMessage.audio?.isNotEmpty ?? false)
            Icon(Icons.mic, color: isBlueBubble ? AppColors.white : AppColors.black),
          Space()
        ],
        if (isReply)
          Expanded(
            child: RichText(
              maxLines: isReply ? 4 : null,
              overflow: isReply ? TextOverflow.ellipsis : TextOverflow.visible,
              text: TextDisplay.buildTaggedTextSpan(
                  selectUserId: setTagFilter,
                  chatMessage.content == "" && chatMessage.isDeleted
                      ? AppLanguage.imageDeleted
                      : chatMessage.isDeleted
                          ? AppLanguage.chatDeletedMessage(chatMessage)
                          : chatMessage.content == ""
                              ? AppLanguage.attachedPhoto
                              : chatMessage.content,
                  chatMessage.taggedMembers!,
                  TextStyle(
                    overflow: TextOverflow.ellipsis,
                    color: chatMessage.isDeleted && !isBlueBubble
                        ? FontColor.hintText.color
                        : chatMessage.isDeleted
                            ? FontColor.replyText.color
                            : isBlueBubble
                                ? FontColor.white.color
                                : FontColor.black.color,
                    fontSize: FontSize.large.fontSize,
                  ),
                  isBlueBubble,
                  searchNotifier!.value,
                  hasFilter),
            ),
          )
        else if (chatMessage.content.isNotEmpty)
            ValueListenableBuilder(
              valueListenable: searchNotifier ?? ValueNotifier(false),
              builder: (context, searchValue, _) {
                return Expanded(
                  child: RichText(
                    maxLines: maxLines,
                    overflow: isReply ? TextOverflow.ellipsis : TextOverflow.visible,
                    text: TextDisplay.buildTaggedTextSpan(
                        selectUserId: setTagFilter,
                        chatMessage.isDeleted ? AppLanguage.chatDeletedMessage(chatMessage) : chatMessage.content,
                        chatMessage.taggedMembers ?? [],
                        TextStyle(
                          overflow: TextOverflow.ellipsis,
                          color: chatMessage.isDeleted && !isBlueBubble
                              ? FontColor.hintText.color
                              : chatMessage.isDeleted
                                  ? FontColor.replyText.color
                                  : isBlueBubble
                                      ? FontColor.white.color
                                      : FontColor.black.color,
                          fontSize: FontSize.large.fontSize,
                        ),
                        isBlueBubble,
                        (searchValue as String),
                        hasFilter),
                  ),
                );
              }
            ),
        if (chatMessage.content.isEmpty && chatMessage.isDeleted)
          Expanded(
            child: RichText(
              maxLines: isReply ? 4 : null,
              overflow: isReply ? TextOverflow.ellipsis : TextOverflow.visible,
              text: TextDisplay.buildTaggedTextSpan(
                  selectUserId: setTagFilter,
                  AppLanguage.imageDeleted,
                  chatMessage.taggedMembers!,
                  TextStyle(
                    overflow: TextOverflow.ellipsis,
                    color: chatMessage.isDeleted && !isBlueBubble
                        ? FontColor.hintText.color
                        : chatMessage.isDeleted
                            ? FontColor.replyText.color
                            : isBlueBubble
                                ? FontColor.white.color
                                : FontColor.black.color,
                    fontSize: FontSize.large.fontSize,
                  ),
                  isBlueBubble,
                  searchNotifier!.value,
                  hasFilter),
            ),
          ),
      ],
    );

  Widget get _chatAudioPlayer => Padding(
      padding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
      child: AudioPlayerChatBubble(
        audioURL: chatMessage.audio!,
        audioLength: chatMessage.audioDuration ?? 1,
        isBlueBubble: isBlueBubble,
      ),
    );

  Widget get _chatImage => Avatar(
        sourceUrl: chatMessage.image ?? "",
        imageSource: (chatMessage.isSend) ? MediaSourceType.web : MediaSourceType.file,
        height: isReply ? Dimensions.SMALL_AVATAR_HEIGHT : shortestSide,
        width: isReply ? Dimensions.SMALL_AVATAR_HEIGHT : shortestSide);

  Widget _replyMessage(Database database) => DatabaseWidget(
      databaseCall: database.getChatMessage(
        isSeshProgram: chatType.isSeshOrProgram,
        chatId: chatId,
        messageId: chatMessage.replyChatId!),
      pageGenerator: (replyData) {
        ChatMessage replyChatMessage = ChatMessage.fromMap(replyData);
        return Container(
          margin: EdgeInsets.only(
              left: isCurrentUser ? Dimensions.SLIM_MARGIN : 0,
              right: isCurrentUser ? 0 : Dimensions.SLIM_MARGIN),
          padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: !isCurrentUser 
              ? BorderRadius.only(
                  topRight: Radius.circular(5.0),
                  bottomRight: Radius.circular(5.0))
              : BorderRadius.only(
                  topLeft: Radius.circular(5.0),
                  bottomLeft: Radius.circular(5.0)),
          ),
          child: GestureDetector(
            onTap: () => scrollTochat?.call(replyChatMessage.id!),
            child: Row(
              children: [
                if (!replyChatMessage.isDeleted) ...[
                  if (replyChatMessage.image?.isNotEmpty ?? false)
                    Padding(
                      padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
                      child: Avatar(
                          sourceUrl: replyChatMessage.content.isEmpty ? "" : replyChatMessage.image ?? "",
                          height: Dimensions.SMALL_AVATAR_HEIGHT,
                          width: Dimensions.SMALL_AVATAR_HEIGHT),
                    ),
                  if (replyChatMessage.pdfDocument?.isNotEmpty ?? false)
                    Padding(
                      padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
                      child: Icon(Icons.picture_as_pdf, color: isBlueBubble ? AppColors.white : AppColors.black),
                    ),
                  if (replyChatMessage.audio?.isNotEmpty ?? false)
                    Padding(
                      padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
                      child: Icon(Icons.mic, color: isBlueBubble ? AppColors.white : AppColors.black),
                    ),
                  Space(),
                ],
                Expanded(
                  child: RichText(
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    text: TextDisplay.buildTaggedTextSpan(
                        selectUserId: setTagFilter,
                        replyChatMessage.content.isEmpty && replyChatMessage.isDeleted
                            ? AppLanguage.imageDeleted
                            : replyChatMessage.isDeleted
                                ? AppLanguage.chatDeletedMessage(chatMessage)
                                : replyChatMessage.content.isNotEmpty
                                    ? replyChatMessage.content
                                    : AppLanguage.attachedPhoto,
                        replyChatMessage.taggedMembers!,
                        TextStyle(
                          overflow: TextOverflow.ellipsis,
                          color: FontColor.hintText.color,
                          fontSize: FontSize.large.fontSize,
                        ),
                        isBlueBubble,
                        searchNotifier!.value,
                        hasFilter),
                  ),
                ),
              ],
            ),
          ));
      },
      downloadMethod: DownloadMethod.stream);

  Widget _topRow(Database database) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Space(spacing: Spacing.small),
        if (!isCurrentUser)
          DatabaseWidget(
            databaseCall: database.getUserInfoStream(userId: chatMessage.author),
            showLoading: false,
            pageGenerator: (rawData) {
              UserInfo memberInfo = rawData.isEmpty ? UserInfo() : UserInfo.fromMap(rawData);
              return GestureDetector(
                onTap: () {
                  if (!isStar) {
                    setUserFilter?.call(memberInfo);
                  }
                },
                child: TextDisplay(
                  text: _bubbleName(memberInfo),
                  textAlign: TextAlign.start,
                  maxLines: 1,
                  fontWeight: FontWeight.bold,
                  fontSize: FontSize.normal,
                  overflow: TextOverflow.ellipsis,
                  fontColor: isBlueBubble ? FontColor.white : FontColor.primary));
            },
            downloadMethod: DownloadMethod.stream),
        Expanded(child: SizedBox()),
        if(!isStar && chatMessage.starredMemberId!.contains(currentUser))
          Icon(
            Icons.star,
            size: FontSize.small.fontSize,
            color: AppColors.secondaryAccent
          ),
        if (!isReply) ... [
        chatMessage.isSend 
          ? Icon(Icons.check_sharp,
              size: FontSize.small.fontSize,
              color: isBlueBubble ? AppColors.white : AppColors.black)
          : chatMessage.hasError 
              ? PopupMenuButton(
                itemBuilder: (context) => [
                  PopupMenuItem(
                    onTap: onResendMessage,
                    value: AppLanguage.tryAgainButton,
                    child: Text(AppLanguage.tryAgainButton)),
                  PopupMenuItem(
                    onTap: () => database.deleteChatMessage(chatId: chatId, message: chatMessage.toMap(), messageId: chatMessage.id ?? ""),
                    value: AppLanguage.delete,
                    child: Text(AppLanguage.delete)),
                ],
                child: Icon(Icons.info,
                  size: FontSize.small.fontSize,
                  color: isBlueBubble ? AppColors.white : AppColors.red),
              )
              : Container(
                width: Dimensions.SMALLER_FONT,
                height: Dimensions.SMALLER_FONT,
                margin: EdgeInsets.all(2.0),
                child: CircularProgressIndicator(strokeWidth: 1.5,color: isBlueBubble ? AppColors.white : AppColors.black)),
        ],
        GestureDetector(
          onTap: () {
            if (!isStar) {
              setDateFilter!(chatMessage.datetime);
            }
          },
          child: Row(
            children: [
              if (chatMessage.isEdited && !isReply)
                GestureDetector(
                  onTap: () {},
                  child: TextDisplay(
                    text: AppLanguage.edited,
                    fontSize: FontSize.smaller,
                    fontColor: isBlueBubble ? FontColor.white : FontColor.primary,
                  ),
                ),
              if (chatMessage.isEdited && !isReply) Space(spacing: Spacing.small),
              if (!isReply) ...[
                TextDisplay(
                  text: chatMessage.isEdited
                      ? chatMessage.updatedatetime?.chatFormatted ?? DateTime.now().toString()
                      : chatMessage.datetime.chatFormatted,
                  fontSize: FontSize.smaller,
                  fontColor: isBlueBubble ? FontColor.white : FontColor.primary,
                ),
                Space(spacing: Spacing.small)
              ],
            ],
          ),
        ),
        Space(spacing: Spacing.xsmall)
      ],
    );

  String _bubbleName(UserInfo memberInfo) {
    final firstName = memberInfo.firstName;
    final title = MemberTitle.fromString(memberInfo.title);
    if (chatType.isPrivate || (chatType.isProgram && memberInfo.userId == adminId)) {
      return title == MemberTitle.none ? firstName : "${title.humanReadable} $firstName";
    }
    return firstName;
  }

  Widget _pdfViewWidget(BuildContext context) => Container(
      height: shortestSide,
      width: shortestSide,
      padding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
        child: Stack(
          children: [
            pdfPreviewWidget,
            TappableContainer(
              color: Colors.transparent,
              alignment: Alignment.bottomCenter,
              onTap: () => AppDialog.expandedPDF(context, pdfPreviewWidget),
              child: Container(
                height: 50,
                color: AppColors.responseToResponseCard,
                alignment: Alignment.centerRight,
                padding: EdgeInsets.symmetric(vertical: 4, horizontal: 15),
                child: TextDisplay(text: AppLanguage.pdfDocument),
              ),
            ),
          ],
        ),
      ),
    );

  bool get _didExceedMaxLines {
    final painter = TextPainter(
      text: TextSpan(
          text: chatMessage.content,
          style: TextStyle(
            fontSize: FontSize.large.fontSize,
          )),
      maxLines: maxLines,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: getBubbleWidth);
    return painter.didExceedMaxLines;
  }

  Widget get _seeMoreText => Padding(
    padding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
    child: Align(
      alignment: Alignment.bottomRight,
      child: TappableText(
        text: AppLanguage.ellipseMore,
        fontColor: isBlueBubble ? FontColor.white : FontColor.primary,
        fontWeight: FontWeight.bold,
        onTap: nullifyMaxlines,
      ),
    ),
  );
}