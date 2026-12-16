import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/chat_member.dart';
import 'package:mura/objects/program_poll.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/invite/invite_user_list_widget.dart';
import 'package:mura/widgets/chat/prop_model.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';

import 'widgets/chat_member_row/chat_member_row.dart';

class ChatMemberList extends StatefulWidget {
  const ChatMemberList(
      {super.key,
      required this.propModel,
      required this.currentUserIsChatCreator,
      required this.bcastedPoll,
      required this.nextPoll,
      required this.onPollChange});
  
  final PropModel1 propModel;
  final bool currentUserIsChatCreator;
  final ProgramPoll? bcastedPoll;
  final ProgramPoll? nextPoll;
  final Function(ProgramPoll) onPollChange;

  @override
  State<ChatMemberList> createState() => _ChatMemberListState();
}

class _ChatMemberListState extends State<ChatMemberList> {
  late UserModel userModel;
  late Database database;
  bool _showExpel = false;


  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    return DatabaseWidget(
      databaseCall: database.getSeshProgramChatParticipants(chatId: widget.propModel.chatId),
      isDownloadingCollection: true,
      pageGenerator: (rawData) {
        Iterable<ChatMemberInfo> chatMemberInfo = ((rawData[AppConstants.content] ?? []) as List).map((data) => ChatMemberInfo.fromMap(data));
        Iterable<ChatMemberInfo> adminList = chatMemberInfo.where((member) => member.userId == widget.propModel.authorId);
        List<ChatMemberInfo> sgList = chatMemberInfo.where((member) => member.isSpecialGuest).toList()..sort(_compareDate);
        List<ChatMemberInfo> remaningMembers = chatMemberInfo.where((member) => member.userId != widget.propModel.authorId && !member.isSpecialGuest).toList()..sort(_compareDate);
        Iterable<ChatMemberInfo> finalSortedList = adminList.followedBy([...sgList, ...remaningMembers]);
        if (finalSortedList.isEmpty) return SizedBox.shrink();
        return Expanded(
          child: ListView(
            children: finalSortedList
              .map((member) => _chatMemberListRow(member, finalSortedList))
              .toList(),
          ));
      },
      downloadMethod: DownloadMethod.stream);
  }

  Widget _chatMemberListRow(ChatMemberInfo member, Iterable<ChatMemberInfo> allMembers) => DatabaseWidget(
    databaseCall: database.getUserInfoStream(userId: member.userId),
    pageGenerator: (memberData) {
      UserInfo memberInfo = UserInfo.fromMap(memberData);

      return InkWell(
        onTap: () => setState(() { _showExpel = !_showExpel;}),
        child: ChatMemberListRow(
            propModel: widget.propModel,
            isExpel: false,
            expelOpenSPU: () => _onTapExpelButton(allMembers.where((member) => member.userId != widget.propModel.authorId).map((member) => member.userId)),
            expelFunction: (bool isSesh) async {
              await AppMethods.wrapActionInPopUpLoadingScreen(
                  context, () async => await _runExpelActions(memberInfo, isSesh: isSesh));          
              _showExpelledToast();
            },
            isAdmin: member.userId == widget.propModel.authorId,
            memberUserInfo: memberInfo,
            currentUserIsChatCreator: widget.currentUserIsChatCreator,
            showExpel: _showExpel,
            isSpecialGuest: member.isSpecialGuest,
            allMembers: allMembers.toList(),
            bcastedPoll: widget.bcastedPoll,
            nextPoll: widget.nextPoll,
            onPollChange: widget.onPollChange,
            ),
        );
      },
      downloadMethod: DownloadMethod.stream);

  int _compareDate(ChatMemberInfo a, ChatMemberInfo b) {
    if (a.dateJoinedChat == null && b.dateJoinedChat == null) return 0;
    if (a.dateJoinedChat == null) return -1;
    if (b.dateJoinedChat == null) return 1;
    return a.dateJoinedChat!.compareTo(b.dateJoinedChat!);
  }

  void _onTapExpelButton(Iterable<String> participants) {
    SlidingPopUp.baseSlidingPopUp(
        context,
        UserListView(
            isExpel:true,
            isSesh: widget.propModel.chatType.isSesh,
            onProgramChanged: (_) => {},
            seshProgram: widget.propModel.seshProgram,
            participants: participants.toList(),
            groupsCount: participants.length,
            currentUserInfo: widget.propModel.currentUserInfo,
            authorId: widget.propModel.authorId ?? userModel.userId,
            onExpel: (memberInfo) async{ 
                await AppMethods.wrapActionInPopUpLoadingScreen(
                  context, () async => await _runExpelActions(memberInfo, isSesh: false));
                _showExpelledToast();
             },
          
        ),
        SlidingPopUpHeight.almostFull,
    );
  }

  Future<void> _runExpelActions(UserInfo memberInfo, {required isSesh}) => _expelParticipant(memberInfo, isSesh);

  Future<void> _expelParticipant(UserInfo memberInfo, bool isSesh) async => isSesh
      ? await database.expelFromSesh(
          seshId: widget.propModel.seshProgram.id,
          seshChatId: widget.propModel.chatId,
          userToRemoveId: memberInfo.userId,
          userToRemoveName: memberInfo.firstName)
      : await database.expelFromProgram(
          program: widget.propModel.seshProgram as Program,
          programChatId: widget.propModel.chatId,
          userToRemoveId: memberInfo.userId,
          userToRemoveName: memberInfo.firstName
        );

  void _showExpelledToast() => AppMethods.showToast(context,
      message: AppLanguage.expelled);
}
