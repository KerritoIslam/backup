import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/chat_member.dart';
import 'package:mura/objects/program_poll.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/utils/chat_types.dart';
import 'package:mura/widgets/chat/chatmember_list/widgets/chat_member_row/widgets/member_row_content/widgets/avatar.dart';
import 'package:mura/widgets/chat/chatmember_list/widgets/chat_member_row/widgets/member_row_content/widgets/name.dart';
import 'package:mura/widgets/chat/chatmember_list/widgets/chat_member_row/widgets/member_row_content/widgets/sg_tag.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/program_poll/chat_poll/chat_program_poll.dart';
import 'package:mura/widgets/space.dart';

class VillagersTab extends StatefulWidget {
  const VillagersTab({
    super.key,
    required this.poll,
    required this.members,
    required this.authorId
  });

  final ProgramPoll? poll;
  final List<ChatMemberInfo> members;
  final String authorId;

  @override
  State<VillagersTab> createState() => _VillagersTabState();
}

class _VillagersTabState extends State<VillagersTab> {
  List<bool> _isExpanded = [];

  @override
  Widget build(BuildContext context) {
    Database database = Database();
    List<ChatMemberInfo> votingMembers = [];
    if (widget.poll != null) {
      votingMembers = widget.members.where((member) => widget.poll!.memberHasVoted(member.userId)).toList();
      if (_isExpanded.isEmpty) {
        _isExpanded = List.generate(votingMembers.length, (index) => false);
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: Dimensions.NORMAL_MARGIN),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: votingMembers.length,
              itemBuilder: (context, index) {
                ChatMemberInfo member = votingMembers.elementAt(index);
                return DatabaseWidget(
                  databaseCall: database.getUserInfoStream(userId: member.userId),
                  pageGenerator: (rawData) {
                    UserInfo memberInfo = UserInfo.fromMap(rawData);
                    return FlexibleGlass(
                      height: 48 + 4,
                      rounding: BorderRadius.zero,
                      onTap: (bool isExpanded) => _onTapView(index, isExpanded),
                      child: Column(
                        children: [
                          SectionContainer(
                            child: Row(
                              children: [
                                ChatMemberRowAvatar(member: memberInfo),
                                Space(spacing: Spacing.small,),
                                if (member.isSpecialGuest)
                                  ChatMemberSGTag(),
                                ChatMemberNameDisplay(
                                  member: memberInfo,
                                  authorId: widget.authorId,
                                  chatType: ChatType.program, 
                                  isAdmin: member.isAdmin, 
                                  isSpecialGuest: member.isSpecialGuest, 
                                ),
                              ]
                            )
                          ),
                          if(_isExpanded[index])
                            ChatProgramPoll(
                              pollId: widget.poll?.id,
                              fullDisplay: true,
                              villagersView: true,
                              villagerId: member.userId,
                              expiredView: widget.poll?.pollHasEnded ?? false,
                            )
                        ]
                      )
                    );         
                  },
                  downloadMethod: DownloadMethod.stream);
              }
            )
          )
        )
      ]
    );
  }

  void _onTapView(int index, bool isExpanded) {
    Future.delayed(Duration(milliseconds: 100), () {
      setState(() {
        _isExpanded[index] = isExpanded;
      });
    });
  }
}