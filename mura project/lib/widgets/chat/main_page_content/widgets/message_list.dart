import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/controllers/firebase/pagination.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/chat_member.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/objects/chatroom.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/utils/member_title.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/chat_avatar_header.dart';
import 'package:mura/widgets/chat/prop_model.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'chat_bubble/chat_bubble.dart';

import 'invite/widgets/starred_messages_list.dart';

class MessageList extends StatefulWidget {
  const MessageList({
    super.key,
    required this.propModel,
    required this.currentUser,
    required this.replyChatMessage,
    required this.lastOpened,
    this.currentMemberInfo,
    this.currentParticipantInfo,
    required this.chatRoom,
    required this.hasFilter,
    required this.messagesPagination,
    required this.keybordFocus,
    required this.isHeadVisible,
    required this.selectedChatMessage,
    required this.isEditable,
    required this.searchNotifier,
    this.isPUScreen = false,
  });
  final ValueNotifier<ChatMessage?> replyChatMessage;
  final ValueNotifier<String> searchNotifier;
  final String currentUser;
  final ChatRoom chatRoom;
  final bool isPUScreen;
  final DateTime lastOpened;
  final ChatMemberInfo? currentMemberInfo;
  final ParticipantInfo? currentParticipantInfo;
  final ValueNotifier<bool> hasFilter;
  final PaginationService messagesPagination;
  final PropModel1 propModel;
  final FocusNode keybordFocus;
  final ValueNotifier<bool>? isHeadVisible;
  final ValueNotifier<ChatMessage?> selectedChatMessage;
  final ValueNotifier<bool> isEditable;

  @override
  State<MessageList> createState() => _MessageListState();
}

class _MessageListState extends State<MessageList> {
  double appBarMargin = 100;
  double avatarMargin = 999;
  late GlobalKey _bubbleKey;
  bool _hasUnreadMessages = true;
  late final ItemScrollControllers _controllers;
  Iterable<Map<String, dynamic>>? dataListForSpu;
  GlobalKey? spuKey;

  @override
  void initState() {
    _bubbleKey = GlobalKey();
    _controllers = ItemScrollControllers();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // messages list scroll view
        InfiniteScrollListView<Map<String, dynamic>>(
            paginationService: widget.messagesPagination,
            itemScrollControllers: _controllers,
            isReversed: true,
            assignId: true,
            emptyListWidget: _emptyMessageWidget,
            itemBuilder: (data, index, dataList) {
              GlobalKey? key =
                  (index == widget.messagesPagination.getMaxIndex - 1)
                      ? _bubbleKey
                      : null;
              dataListForSpu = dataList;
              spuKey = key;
              ChatMessage message = ChatMessage.fromMap(data);
              return Padding(
                  padding: EdgeInsets.only(
                      bottom: index == 0 ? widget.propModel.isMuraChat ? Dimensions.BOTTOM_BAR_HEIGHT : Dimensions.NORMAL_MARGIN : 0.0,
                      top: index == widget.messagesPagination.getMaxIndex - 1
                          ? appBarMargin +
                              Dimensions.XXXLARGE_ICON_SIZE +
                              Dimensions.XXXLARGE_SPACE
                          : 0.0),
                  child: _chatBubble(message, key, dataList));
            }),
        if (widget.propModel.chatType.isPrivate && !widget.isPUScreen)
          ChatMessageAvatarHead(
              appBarMargin: appBarMargin,
              chatRoom: widget.chatRoom,
              keybordFocus: widget.keybordFocus,
              topBubbleKey: _bubbleKey,
              isHeadVisible: widget.isHeadVisible,
              currentUser: widget.currentUser,
              chatId: widget.propModel.chatId,
              controller: _controllers.itemPositionsListener),
      ],
    );
  }

  Widget _chatBubble(ChatMessage message, GlobalKey? bubbleKey, Iterable<Map<String, dynamic>> dataList) {
    if (message.author != widget.currentUser &&
        (!message.isSend || message.hasError)) {
      return SizedBox.shrink();
    }
    Iterable? unreadMessages;
    if (_hasUnreadMessgaes(dataList.first)) {
      unreadMessages = dataList.where((message) {
          DateTime messageDate = DatabaseCleaningMethods.getDateTimeForFromMap(message[AppConstants.utcDateTime] ?? message[AppConstants.updateUtcDateTime]) ?? DateTime.now();
          return messageDate.isAfter(widget.lastOpened);
        });
    }
    return ValueListenableBuilder<String>(
      valueListenable: widget.searchNotifier,
      builder: (context, value, child) {
        if (value.isEmpty || message.content.toLowerCase().contains(value.toLowerCase())) return child!;
        return SizedBox.shrink();
      },
      child: Column(
        children: [
          if (unreadMessages != null && unreadMessages.last[AppConstants.id] == message.id)
            ChatBubble(
              propModel: widget.propModel,
              isCurrentUser: true,
              chatMessage: ChatMessage(
                author: widget.currentUser,
                content: AppLanguage.unreadmessages(unreadMessages.length),
                datetime: widget.lastOpened,
                isNotifierCard: true),
              isEditable: widget.isEditable,
              selectedChatMessage: widget.selectedChatMessage,
              currentUser: widget.currentUser,
              replyChatMessage: widget.replyChatMessage,
              chatRoom: widget.chatRoom),
          ChatBubble(
            propModel: widget.propModel,
            key: bubbleKey,
            chatRoom: widget.chatRoom,
            showStarredSpu: _showStarredMessagesSPU,
            scrollTochat: (value) => _scrollToIndex(value, dataList),
            currentUser: widget.currentUser,
            replyChatMessage: widget.replyChatMessage,
            setTagFilter: _setTagFilter,
            setDateFilter: _setDateFilter,
            setUserFilter: _setUserFilter,
            isEditable: widget.isEditable,
            selectedChatMessage: widget.selectedChatMessage,
            chatMessage: message,
            isCurrentUser: widget.currentUser == message.author,
            hasFilter: widget.hasFilter.value,
            searchNotifier: widget.searchNotifier
          ),
        ],
      ),
    );
  }

  Widget get _emptyMessageWidget => ChatMessageAvatarHead(
      appBarMargin: appBarMargin,
      chatRoom: widget.chatRoom,
      isHeadVisible: widget.isHeadVisible,
      keybordFocus: widget.keybordFocus,
      isEmptyBuilder: true,
      topBubbleKey: _bubbleKey,
      currentUser: widget.currentUser,
      chatId: widget.propModel.chatId,
      controller: _controllers.itemPositionsListener);

  Future<void> _scrollToIndex(String value, Iterable<Map<String, dynamic>> dataList) async {
    int index = dataList.toList().indexWhere((e) => e[AppConstants.id] == value);
    if (index == -1) {
      await _controllers.itemScrollController.scrollTo(
        index: dataList.length,
        duration: Durations.long2);
      await Future.delayed(Durations.long2);
      // recursive cheack for the message
      while (widget.messagesPagination.hasNewDocuments || !_isMaxedOut) {
        int index = widget.messagesPagination.downloadedItems.toList().indexWhere((element) => element.id == value);
        if (index == -1) {
          await _controllers.itemScrollController.scrollTo(
            index: widget.messagesPagination.getMaxIndex,
            duration: Durations.long2);
          await Future.delayed(Durations.long2);
        } else {
          await _controllers.itemScrollController.scrollTo(
            index: index,
            duration: Durations.long2);
          return;
        }
      }
    } else {
      await _controllers.itemScrollController.scrollTo(
        index: index,
        duration: Durations.long2);
    }
  }

  void _setTagFilter(String tag, String userId) {
    widget.hasFilter.value = true;
    final initialQuery = widget.messagesPagination.query;
    widget.messagesPagination.didChangeDependencies(
        initialQuery.where(AppConstants.author, isEqualTo: userId));
    AppMethods.showToast(context, message: "Filtered for $tag");
  }

  void _setUserFilter(UserInfo memberInfo) {
    widget.hasFilter.value = true;
    final initialQuery = widget.messagesPagination.query;
    widget.messagesPagination.didChangeDependencies(
        initialQuery.where(AppConstants.author, isEqualTo: memberInfo.userId));
    AppMethods.showToast(context,
        message: "Filtered for ${_bubbleName(memberInfo)}");
  }

  void _setDateFilter(DateTime datetime) {
    widget.hasFilter.value = true;
    final initialQuery = widget.messagesPagination.query;
    widget.messagesPagination.didChangeDependencies(initialQuery
        .where(AppConstants.utcDateTime,
            isGreaterThanOrEqualTo:
                DateTime(datetime.year, datetime.month, datetime.day))
        .where(AppConstants.utcDateTime,
            isLessThan:
                DateTime(datetime.year, datetime.month, datetime.day + 1)));

    final dateText = datetime.chatFormattedWithoutTime;
    AppMethods.showToast(context, message: "Filtered for $dateText");
  }

  void _showStarredMessagesSPU() => SlidingPopUp.baseSlidingPopUp(
      context,
      StarredMessagesList(
        propModel: widget.propModel,
        chatRoom: widget.chatRoom,
        currentUser: widget.currentUser,
        selectedChatMessage: widget.selectedChatMessage,
        isEditable: widget.isEditable,
        replyChatMessage: widget.replyChatMessage,
        scrollToChat: (String value) => _scrollToIndex(value, dataListForSpu!),
        key: spuKey,
      ),
      title: AppLanguage.starred,
      SlidingPopUpHeight.almostFull);
  
  bool get _isMaxedOut {
    int maxIndex = _controllers.itemPositionsListener.itemPositions.value.reduce((value, element) => value.index > element.index ? value : element).index;
    return maxIndex == widget.messagesPagination.getMaxIndex - 1;
  }

  bool _hasUnreadMessgaes(Map<String, dynamic> lastMessage) {
    if (lastMessage[AppConstants.author] == widget.currentUser) {
      _hasUnreadMessages = false;
      return false;
    }
    DateTime messageDate = DatabaseCleaningMethods.getDateTimeForFromMap(lastMessage[AppConstants.utcDateTime] ?? lastMessage[AppConstants.updateUtcDateTime]) ?? DateTime.now();
    return messageDate.isAfter(widget.lastOpened) && _hasUnreadMessages;
  }

  String _bubbleName(UserInfo memberInfo) {
    final firstName = memberInfo.firstName;
    final title = MemberTitle.fromString(memberInfo.title);
    if (widget.propModel.chatType.isPrivate || (widget.propModel.chatType.isProgram && memberInfo.userId == widget.chatRoom.author)) {
      return title == MemberTitle.none ? firstName : "${title.humanReadable} $firstName";
    }
    return firstName;
  }
}
