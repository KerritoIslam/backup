import 'dart:io';
import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/storage.dart';
import 'package:mura/extensions/string.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/objects/chatroom.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/chat/main_page_content/functions/show_edit_icon.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/chat_bubble/bubble_content.dart';
import 'package:mura/widgets/chat/prop_model.dart';
import 'package:mura/widgets/program_poll/chat_poll/chat_program_poll.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class ChatBubble extends StatefulWidget {
  const ChatBubble({
    super.key,
    required this.propModel,
    required this.isCurrentUser,
    required this.chatMessage,
    this.setUserFilter,
    this.setDateFilter,
    this.setTagFilter,
    required this.currentUser,
    this.isReply = false,
    this.isStar = false,
    required this.replyChatMessage,
    this.scrollTochat,
    this.showStarredSpu,
    required this.chatRoom,
    required this.selectedChatMessage,
    required this.isEditable,
    this.hasFilter,
    this.searchNotifier,
    this.onTap,
  });

  final ChatRoom chatRoom;
  final ValueNotifier<ChatMessage?> replyChatMessage;
  final bool isReply;
  final Function(UserInfo memberInfo)? setUserFilter;
  final Function(DateTime value)? setDateFilter;
  final Function(String tag, String userId)? setTagFilter;
  final bool isCurrentUser;
  final ChatMessage chatMessage;
  final Function()? showStarredSpu;
  final String currentUser;
  final bool isStar;
  final Function(String chatId)? scrollTochat;
  final PropModel1 propModel;
  final ValueNotifier<ChatMessage?> selectedChatMessage;
  final ValueNotifier<bool> isEditable;
  final bool? hasFilter;
  final ValueNotifier<String>? searchNotifier;
  final VoidCallback? onTap;

  @override
  State<ChatBubble> createState() => _ChatBubbleState();
}

class _ChatBubbleState extends State<ChatBubble> {
  late Database database;
  late UserModel userModel;
  bool _deleteSure = false;
  int? maxLines = 10;
  late final Widget _pdfPreviewWidget;

  @override
  void initState() {
    super.initState();
    _pdfPreviewInitialiser();
  }

  @override
  Widget build(BuildContext context) {
    database = Database(userId: widget.currentUser);
    userModel = UserModel.of(context);
    if (widget.currentUser != widget.chatRoom.author && widget.chatMessage.ownerAccessOnly) {
      return SizedBox.shrink();
    }
    if (widget.chatMessage.isProgramPoll) {
      return Padding(
          padding: EdgeInsets.only(
            top: Dimensions.THIN_MARGIN,
            bottom: Dimensions.THIN_MARGIN,
          ),
          child: ChatProgramPoll(
            pollId: widget.chatMessage.programPollId,
            isAggregate: true,
            expiredView: true,
          ));
    }
    return Align(
      alignment: widget.isReply
          ? Alignment.bottomCenter
          : widget.chatMessage.isInformationLine || widget.chatMessage.isNotifierCard
              ? Alignment.center
              : widget.isCurrentUser
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
      child: widget.chatMessage.isInformationLine
          ? _informationLine
          : widget.chatMessage.isNotifierCard
              ? _notifierCard
              : _chatBubble,
    );
  }

  Widget get _chatBubble => GestureDetector(
      onTap: () {
        if (!widget.isStar) {
          if (!widget.isReply) {
            if (widget.selectedChatMessage.value?.id == widget.chatMessage.id) {
              widget.selectedChatMessage.value = null;
            } else {
              widget.selectedChatMessage.value = widget.chatMessage;
              Future.delayed(AppConstants.longReverseAction, () {
                setState(() => widget.selectedChatMessage.value = null);
              });
            }
          }
          widget.isEditable.value = false;
        }
        
        if (widget.onTap != null) {
          widget.onTap?.call();
        }
      },
      child: Container(
        width: widget.isReply ? double.infinity : 380,
        margin: EdgeInsets.only(
          top: Dimensions.THIN_MARGIN,
          bottom: Dimensions.THIN_MARGIN,
          left: widget.isStar
              ? 0
              : widget.isReply
                  ? Dimensions.SLIM_MARGIN
                  : widget.isCurrentUser
                      ? Dimensions.XXXLARGE_MARGIN
                      : Dimensions.SLIM_MARGIN,
          right: widget.isStar
              ? 0
              : widget.isReply
                  ? Dimensions.SLIM_MARGIN
                  : widget.isCurrentUser
                      ? Dimensions.SLIM_MARGIN
                      : Dimensions.XXXLARGE_MARGIN,
        ),
        child: SingleChildScrollView(
          physics: NeverScrollableScrollPhysics(),
          child: Column(
            children: [
              _bubbleContent,
              _toolbar,
            ],
          ),
        ),
      ),
    );

  Widget get _toolbar {
    bool showEdit = showEditIcon(widget.chatMessage, widget.propModel.seshProgram);
    bool showDelete = (widget.chatMessage.updatedatetime == null)
        ? false
        : widget.chatMessage.updatedatetime!
            .isAfter(DateTime.now().subtract(AppConstants.deleteWindow));
    return ValueListenableBuilder<ChatMessage?>(
      valueListenable: widget.selectedChatMessage,
      builder: (context, selectedBubble, child) {
        if (!widget.isStar && selectedBubble?.id == widget.chatMessage.id && !widget.chatMessage.isDeleted) {
          return child ?? SizedBox.shrink();
        }
        return SizedBox.shrink();
      },
      child: Container(
        color: AppColors.white,
        child: Row(
          children: [
            if (widget.isCurrentUser && showEdit) _editIcon,
            if (!widget.isStar) _replyIcon,
            _starIcon,
            if (widget.isCurrentUser && showDelete) _deleteIcon,
            Expanded(child: SizedBox.shrink()),
            _starredCount,
            Space()
          ],
        ),
      ),
    );
  }

  Widget get _starredCount => FutureBuilder<int>(
      future: database.getStarredMessagesCount(
        isSeshProgram: widget.propModel.chatType.isSeshOrProgram,
        chatId: widget.propModel.chatId),
      builder: (context, snapshot) => GestureDetector(
            onTap: () => ((snapshot.data ?? 0) != 0)
                ? widget.showStarredSpu?.call()
                : null,
            child: Text("Starred (${snapshot.data ?? 0})")));

  Widget get _deleteIcon => Padding(
      padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_SPACE),
      child: GestureDetector(
          child: _deleteSure
              ? TappableText(
                  text: AppLanguage.sure,
                  fontColor: FontColor.error,
                  onTap: () {
                    var updatedMessage = widget.chatMessage;
                    updatedMessage.isDeleted = true;
                    //delete logic
                    _updateChats(updatedMessage);
                    if (!widget.propModel.chatType.isSeshOrProgram) {
                      database.updateChatLastMessage(
                        chatId: widget.chatRoom.chatId,
                        message: updatedMessage.toMap(),
                        participantsIds: widget.chatRoom.participants);
                    }
                    widget.selectedChatMessage.value = null;
                  },
                )
              : Icon(Icons.delete, color: AppColors.red, size: Dimensions.NORMAL_ICON_DIAM),
          onTap: () {
            setState(() {
              _deleteSure = true;
            });
            Future.delayed(AppConstants.reverseAction, () {
              setState(() {
                _deleteSure = false;
              });
            });
          }),
    );

  Widget get _starIcon => Padding(
      padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_SPACE),
      child: GestureDetector(
          child: Icon(
            Icons.star,
            size: Dimensions.NORMAL_ICON_DIAM,
            color: widget.chatMessage.starredMemberId!
                    .contains(widget.currentUser)
                ? AppColors.secondaryAccent
                : AppColors.black,
          ),
          onTap: () {
            if (widget.chatMessage.starredMemberId!
                .contains(widget.currentUser)) {
              widget.chatMessage.starredMemberId!.remove(widget.currentUser);
            } else {
              widget.chatMessage.starredMemberId!.add(widget.currentUser);
            }
            _updateChats(widget.chatMessage);
          }),
    );

  Widget get _replyIcon => Padding(
      padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_SPACE),
      child: GestureDetector(
          child: Icon(Icons.reply, size: Dimensions.NORMAL_ICON_DIAM),
          onTap: () {
            widget.replyChatMessage.value = widget.chatMessage;
            widget.selectedChatMessage.value = null;
          }),
    );

  Widget get _editIcon => ValueListenableBuilder(
    valueListenable: widget.isEditable,
    builder: (context, bool isEditable, _) => Padding(
          padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_SPACE),
          child: GestureDetector(
              child: Icon(isEditable ? Icons.edit_outlined : Icons.edit, size: Dimensions.NORMAL_ICON_DIAM),
              onTap: () => widget.isEditable.value = !isEditable),
        )
  );

  Widget get _bubbleContent => BubbleContent(
      isBlueBubble: _blueBubble,
      adminId: widget.chatRoom.author,
      shortestSide: MediaQuery.sizeOf(context).shortestSide,
      chatId: widget.propModel.chatId,
      maxLines: maxLines,
      onResendMessage: _uploadChatMessage,
      pdfPreviewWidget: _pdfPreviewWidget,
      chatMessage: widget.chatMessage,
      isReply: widget.isReply,
      scrollTochat: widget.scrollTochat,
      isStar: widget.isStar,
      setDateFilter: widget.setDateFilter,
      setUserFilter: widget.setUserFilter,
      setTagFilter: widget.setTagFilter,
      replyChatMessage: widget.replyChatMessage,
      isCurrentUser: widget.isCurrentUser,
      chatType: widget.propModel.chatType,
      getBubbleWidth: _getBubbleWidth,
      selectedChatMessage: widget.selectedChatMessage,
      nullifyMaxlines: () => setState(() {
        maxLines = null;
      }),
      hasFilter: widget.hasFilter ?? false,
      searchNotifier: widget.searchNotifier ?? ValueNotifier(''),
      currentUser: widget.currentUser,
    );

  Widget get _informationLine => Padding(
        padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
        child: TextDisplay(text: widget.chatMessage.content));

  Widget get _notifierCard => Container(
      margin: EdgeInsets.all(Dimensions.SLIM_MARGIN),
      padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
      color: AppColors.white,
      child: TextDisplay(
        text: widget.chatMessage.content,
        fontWeight: FontWeight.bold,
      ),
    );

  double get _getBubbleWidth {
    final screenWidth = MediaQuery.of(context).size.width;
    final bubbleWidth = screenWidth - Dimensions.SLIM_MARGIN - Dimensions.XXXLARGE_MARGIN;
    return (bubbleWidth < 380) ? bubbleWidth : 380;
  }

  void _pdfPreviewInitialiser() {
    String? path = widget.chatMessage.pdfDocument;
    bool isNetworkFile = widget.chatMessage.isSend;
    bool hasPDFPath = (path?.isNotEmpty ?? false);

    if (hasPDFPath && isNetworkFile) {
      _pdfPreviewWidget = SfPdfViewer.network(path!);
    } else if (hasPDFPath) {
      _pdfPreviewWidget = SfPdfViewer.file(File(path!));
    } else {
      _pdfPreviewWidget = SizedBox.shrink();
    }
  }

  bool get _blueBubble {
    if (widget.propModel.chatType.isSeshOrProgram && widget.chatRoom.author == widget.chatMessage.author) return true;
    if (widget.propModel.chatType.isPrivate && widget.currentUser == widget.chatMessage.author) {
      return true;
    }
    return false;
  }

  Future<void> _updateChats(ChatMessage message) async {
    if (widget.propModel.chatType.isSeshOrProgram) {
      await database.updateSeshProgramChatMessage(chatId: widget.propModel.chatId, message: message.toMap(), messageId: message.id ?? "");
    } else {
      await database.updateChatMessage(chatId: widget.propModel.chatId, message: message.toMap(), messageId: message.id ?? "");     
    }
    setState(() {
      widget.chatMessage.isSend = true;
    });
  }

  _uploadChatMessage() async {
    _setError(false);

    if (widget.chatMessage.image?.isNotBlank ?? false) {
      String? imageUrl = await Storage.uploadChatImage(
          userId: widget.currentUser, filename: widget.chatMessage.image!, chatId: widget.propModel.chatId);
      if (imageUrl == null) {
        _setError(true);
        return;
      }     
      widget.chatMessage.image = imageUrl;
    }
    if (widget.chatMessage.pdfDocument?.isNotBlank ?? false) {
      String? pdfFileURL = await Storage.uploadChatDocument(
          userId: widget.currentUser, filename: widget.chatMessage.pdfDocument!, chatId: widget.propModel.chatId); 
      if (pdfFileURL == null) {
        _setError(true);
        return;
      }
      widget.chatMessage.pdfDocument = pdfFileURL;
    }
    if (widget.chatMessage.audio?.isNotBlank ?? false) {
      String? audioFileURL = await Storage.uploadChatAudio(
          userId: widget.currentUser, filename: widget.chatMessage.audio!, chatId: widget.propModel.chatId);
      if (audioFileURL == null) {
        _setError(true);
        return;
      }
      widget.chatMessage.audio = audioFileURL;
    }

    widget.chatMessage.isSend = true;
    _setError(false);
    await _updateChats(widget.chatMessage);
  }

  void _setError(bool hasError) => setState(() {
    widget.chatMessage.hasError = hasError;
    });
}
