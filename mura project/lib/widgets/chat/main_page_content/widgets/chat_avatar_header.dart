import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/chatroom.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/main_chat_avatar.dart';
import 'package:mura/widgets/chat/widgets/chat_members_spu.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

class ChatMessageAvatarHead extends StatefulWidget {
  const ChatMessageAvatarHead({
    super.key,
    required this.appBarMargin,
    required this.chatRoom,
    required this.currentUser,
    required this.chatId,
    required this.controller,
    required this.topBubbleKey,
    required this.keybordFocus,
    this.isEmptyBuilder = false,
    required this.isHeadVisible,
  });

  final double appBarMargin;
  final ChatRoom chatRoom;
  final String currentUser;
  final String chatId;
  final ItemPositionsListener controller;
  final bool isEmptyBuilder;
  final GlobalKey topBubbleKey;
  final FocusNode keybordFocus;
  final ValueNotifier<bool>? isHeadVisible;

  @override
  State<ChatMessageAvatarHead> createState() => _ChatMessageAvatarHeadState();
}

class _ChatMessageAvatarHeadState extends State<ChatMessageAvatarHead> {
  late UserModel userModel;
  late Database database;
  double avatarPosition = 0;

  @override
  void initState() {
    if (!widget.isEmptyBuilder) {
      avatarPosition = -(widget.appBarMargin + Dimensions.XXXLARGE_ICON_SIZE);
      widget.controller.itemPositions.addListener(_scrollListner);
      widget.keybordFocus.addListener(_scrollListner);
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollListner());
    }
    super.initState();
  }

  @override
  void dispose() {
    if (!widget.isEmptyBuilder) {
      widget.controller.itemPositions.removeListener(_scrollListner);
      widget.keybordFocus.removeListener(_scrollListner);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    
    if (widget.isEmptyBuilder) {
      return SafeArea(
          child: Container(
              alignment: Alignment.topCenter,
              padding: EdgeInsets.only(top: widget.appBarMargin),
              margin: EdgeInsets.only(top: Dimensions.LARGE_MARGIN),
              child: _chatHeader));
    }
    return Positioned(
        top: avatarPosition,
        width: MediaQuery.sizeOf(context).width,
        child: _chatHeader);
  }

  Widget get _chatHeader {
    if (widget.chatRoom.isGroupChat) {
      return _scrollableUserAvatars();
    }
    return MainChatAvatar(
      otherUserId: widget.chatRoom.getChatOtherUser(widget.currentUser),
      onTap: widget.chatRoom.participants.contains(widget.currentUser)
          ? showChatMembersSPU
          : null,
    );
  }

  Widget _scrollableUserAvatars() {
    double width = MediaQuery.sizeOf(context).width;
    int noOfAvatar =
        width ~/ (Dimensions.XXXLARGE_ICON_SIZE + Dimensions.XLARGE_MARGIN);
    Iterable<String> participants =
        widget.chatRoom.participants.where((id) => id != widget.currentUser);
    if (participants.length <= noOfAvatar) {
      return SizedBox(
        width: width,
        height: Dimensions.XXXLARGE_ICON_SIZE,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: participants
              .map((id) => Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: Dimensions.NORMAL_MARGIN),
                  child: MainChatAvatar(
                      otherUserId: id,
                      onTap: widget.chatRoom.participants
                              .contains(widget.currentUser)
                          ? showChatMembersSPU
                          : null)))
              .toList(),
        ),
      );
    }
    return SizedBox(
        height: Dimensions.XXXLARGE_ICON_SIZE,
        width: width,
        child: ListView(
          reverse: true,
          scrollDirection: Axis.horizontal,
          children: participants
              .map((id) => Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: Dimensions.NORMAL_MARGIN),
                  child: MainChatAvatar(
                      otherUserId: id,
                      onTap: widget.chatRoom.participants
                              .contains(widget.currentUser)
                          ? showChatMembersSPU
                          : null)))
              .toList(),
        ));
  }

  void showChatMembersSPU() => SlidingPopUp.slidingPopUpBottom(context,
      height: SlidingPopUpHeight.half,
      child: ChatMembersSPU(
          database: database,
          usermodel: userModel,
          chatRoom: widget.chatRoom,
          chatId: widget.chatId));

  void _scrollListner() {
    avatarPosition = _getDisplacement -
        Dimensions.XXXLARGE_ICON_SIZE -
        Dimensions.LARGE_SPACE;
    avatarPosition =
        min(avatarPosition, widget.appBarMargin + Dimensions.XLARGE_SPACE);
    setState(() {});
    Future.delayed(Duration(milliseconds: 10), () {
      avatarPosition = _getDisplacement -
          Dimensions.XXXLARGE_ICON_SIZE -
          Dimensions.LARGE_SPACE;
      avatarPosition =
          min(avatarPosition, widget.appBarMargin + Dimensions.XLARGE_SPACE);
      setState(() {});
    });
    Future.delayed(Duration(milliseconds: 500), () {
      avatarPosition = _getDisplacement -
          Dimensions.XXXLARGE_ICON_SIZE -
          Dimensions.LARGE_SPACE;
      avatarPosition =
          min(avatarPosition, widget.appBarMargin + Dimensions.XLARGE_SPACE);
      setState(() {});
      bool isVisible = widget.isHeadVisible?.value ?? false;
      if (avatarPosition < -(Dimensions.XXXLARGE_ICON_SIZE - widget.appBarMargin)) {
        if (isVisible) {
          widget.isHeadVisible?.value = false;
        }
      } else if (!isVisible) {
        widget.isHeadVisible?.value = true;
      }
    });
    bool isVisible = widget.isHeadVisible?.value ?? false;
    if (avatarPosition < -(Dimensions.XXXLARGE_ICON_SIZE - widget.appBarMargin)) {
      if (isVisible) {
        widget.isHeadVisible?.value = false;
      }
    } else if (!isVisible) {
      widget.isHeadVisible?.value = true;
    }
  }

  double get _getDisplacement {
    final RenderBox? renderBox =
        widget.topBubbleKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return avatarPosition;
    final position = renderBox.localToGlobal(Offset.zero);
    return position.dy;
  }
}
