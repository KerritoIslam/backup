import 'package:flutter/material.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/chat_member.dart';
import 'package:mura/objects/program_poll.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/chat/chatmember_list/widgets/chat_member_row/widgets/member_row_content/main_chat_member_row_content.dart';
import 'package:mura/widgets/chat/prop_model.dart';
import 'package:mura/widgets/glass_container.dart';

class ChatMemberListRow extends StatefulWidget {
  const ChatMemberListRow({
    super.key,
    this.isAdmin = false,
    required this.propModel,
    required this.isExpel,
    required this.expelOpenSPU,
    required this.expelFunction,
    required this.showExpel,
    required this.currentUserIsChatCreator,
    this.isSpecialGuest = false,
    required this.allMembers,
    required this.bcastedPoll,
    required this.nextPoll,
    required this.onPollChange,
    required this.memberUserInfo,
  });

  final Function() expelOpenSPU;
  final bool isExpel;
  final Function(bool isSesh) expelFunction;
  final bool isAdmin;
  final UserInfo memberUserInfo;
  final bool showExpel;
  final bool currentUserIsChatCreator;
  final bool isSpecialGuest;
  final List<ChatMemberInfo> allMembers;
  final ProgramPoll? bcastedPoll;
  final ProgramPoll? nextPoll;
  final Function(ProgramPoll) onPollChange;
  final PropModel1 propModel;
  
  @override
  State<ChatMemberListRow> createState() => _ChatMemberListRowState();
}

class _ChatMemberListRowState extends State<ChatMemberListRow> {
  late double iconHeight;
  late UserModel userModel;
  bool isExpanded = false;
  double collapsedHeight = 45;

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    double iconHeight =
        MediaQuery.of(context).size.height * (widget.propModel.chatType.isSeshOrProgram ? .036 : .05);
    bool memberIsCurrentUserOrCreater =
        widget.currentUserIsChatCreator || widget.memberUserInfo.userId == userModel.userId;
    if (widget.propModel.chatType.isProgram && !widget.isExpel) {
      return FlexibleGlass(
            expansionDisabled: true,
            height: collapsedHeight + 2,
            expandedHeight: collapsedHeight * 2.4,
            rounding: BorderRadius.zero,
            child: Column(
              children: [
                MainChatMemberRowContent(
                  memberUserInfo: widget.memberUserInfo,
                  authorId: widget.propModel.authorId ?? widget.memberUserInfo.userId,
                  currentUserInfo: widget.propModel.currentUserInfo,
                  showExpel: widget.showExpel,
                  currentUserIsChatCreator: widget.currentUserIsChatCreator,
                  isAdmin: widget.isAdmin,
                  seshProgram: widget.propModel.seshProgram,
                  chatType: widget.propModel.chatType,
                  isSpecialGuest: widget.isSpecialGuest,
                  iconHeight: iconHeight,
                  openExcel: _openExpelSurOnTap,
                  normalGlass: widget.propModel.seshProgram is Program && (widget.propModel.seshProgram as Program).userUnderFirstExperience(widget.memberUserInfo.userId),
                ),
              ],
            ),
          );
    }
    return MainChatMemberRowContent(
      seshProgram: widget.propModel.seshProgram,
      memberUserInfo: widget.memberUserInfo,
      authorId: widget.propModel.authorId ?? widget.memberUserInfo.userId,
      currentUserInfo: widget.propModel.currentUserInfo,
      showExpel: widget.showExpel,
      currentUserIsChatCreator: widget.currentUserIsChatCreator,
      isAdmin: widget.isAdmin,
      chatType: widget.propModel.chatType,
      isSpecialGuest: widget.isSpecialGuest,
      iconHeight: iconHeight,
      openExcel: _openExpelSurOnTap,
    );
  }

  void _openExpelSurOnTap() => widget.expelFunction(widget.propModel.chatType.isSesh);
}