import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/models/call_model.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/believer_motivator.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/utils/chat_types.dart';
import 'package:mura/utils/vaudeo_call_utils/call_utilities.dart';
import 'package:mura/widgets/chat/chatmember_list/functions/is_chat_memeber_present.dart';
import 'package:mura/widgets/chat/chatmember_list/functions/not_believing_chat_member.dart';
import 'package:mura/widgets/chat/chatmember_list/widgets/chat_member_row/widgets/member_row_content/widgets/avatar.dart';
import 'package:mura/widgets/chat/chatmember_list/widgets/chat_member_row/widgets/member_row_content/widgets/name.dart';
import 'package:mura/widgets/chat/chatmember_list/widgets/chat_member_row/widgets/member_row_content/widgets/oga_tag.dart';
import 'package:mura/widgets/chat/chatmember_list/widgets/chat_member_row/widgets/member_row_content/widgets/sg_tag.dart';
import 'package:mura/widgets/chat/chatmember_list/widgets/chat_member_row/widgets/program_expel_icon.dart';
import 'package:mura/widgets/chat/chatmember_list/widgets/member_row_icon.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/popups/private_chat_popup.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/verified_certified_icon.dart';

class MainChatMemberRowContent extends StatefulWidget {
  const MainChatMemberRowContent(
      {super.key,
      this.isAdmin = false,
      required this.openExcel,
      this.chatType = ChatType.private,
      required this.seshProgram,
      required this.authorId,
      required this.currentUserInfo,
      required this.showExpel,
      required this.currentUserIsChatCreator,
      this.isSpecialGuest = false,
      this.normalGlass = false,
      required this.iconHeight,
      required this.memberUserInfo});
  
  final Function() openExcel;
  final dynamic seshProgram;
  final bool isAdmin;
  final UserInfo memberUserInfo;
  final ChatType chatType;
  final String authorId;
  final UserInfo? currentUserInfo; // Can use bang operator here
  final bool showExpel;
  final bool currentUserIsChatCreator;
  final bool isSpecialGuest;
  final double iconHeight;
  final bool normalGlass;

  @override
  State<MainChatMemberRowContent> createState() => _MainChatMemberRowContentState();
}

class _MainChatMemberRowContentState extends State<MainChatMemberRowContent> {
  bool showCall = false;
  late Database database;
  late UserModel userModel;
  bool isUserPresent = false;
  bool _pageOwnerHasPendingbelieveRequest = false;

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    double collapsedHeight = 47;
    isUserPresent = isPresent(member: widget.memberUserInfo, seshProgram: widget.seshProgram);

    _pageOwnerHasPendingbelieveRequest = widget.memberUserInfo.pendingbelieveRequestsReceived?.contains(userModel.userId) ?? false;
    return Stack(
      children: [
        if (isUserPresent)
          Positioned(
            left: 0,
            top: 0,
            child: GestureDetector(
              onTap: () => AppMethods.showToast(context, message: AppLanguage.userPresent),
              child: Container(
                width: 15,
                height: collapsedHeight,
                color: AppColors.mainAccent,
              ),
            ),
          ),
        Padding(
          padding: isUserPresent ? EdgeInsets.only(left: 5) : EdgeInsets.zero,
          child: widget.normalGlass ? SizedBox(
            height: collapsedHeight,
            child: _contentRow(userModel, context),
          ) : SectionContainer(
            height: collapsedHeight,
            child: _contentRow(userModel, context),
          )
        ),
      ],
    );
  }

  Row _contentRow(UserModel userModel, BuildContext context) {
    return Row(
      children: [
        ChatMemberRowAvatar(member: widget.memberUserInfo),
        Space(spacing: Spacing.small),
        ChatMemberNameDisplay(
          member: widget.memberUserInfo,
          isAdmin: widget.isAdmin,
          isSpecialGuest: widget.isSpecialGuest,
          authorId: widget.authorId,
          chatType: widget.chatType),
        if (widget.isSpecialGuest) ...[Space(), ChatMemberSGTag()],
        if (widget.authorId == widget.memberUserInfo.userId || widget.isSpecialGuest) ...[
          if (widget.chatType.isSesh) ...[Space(), ChatMemberOgaTag()],
          if (widget.currentUserInfo != null && widget.chatType.isProgram) ...[
            Space(
              spacing: Spacing.small,
            ),
            VerifiedCertifiedIcon(userInfo: widget.currentUserInfo!, iconSize: 30)
          ]
        ],
        Space(
          spacing: Spacing.ambitious,
        ),
        if (widget.chatType.isProgram &&
            widget.currentUserIsChatCreator &&
            widget.memberUserInfo.userId != userModel.userId &&
            !widget.isAdmin )
         !showCall 
          ? GestureDetector(
            onTap: () {
              setState(() => showCall = true);
              Future.delayed(
                const Duration(seconds: 2),
                () => setState(() {
                  showCall = false;
                }));
            },
            child: Image.asset(Assets.vaudeo, height: widget.iconHeight * 0.8))
          : Row(
              children: [
                IconButton(
                  icon: Icon(Icons.videocam),
                  onPressed: () {
                    Future.delayed(
                      Duration.zero,
                      () => AppDialog.titleButtonDialog(
                        context,
                        title: AppLanguage.vaudeo,
                        message: AppLanguage.vaudeoCallWarningMessage,
                        buttonText: AppLanguage.connectVideoCall,
                        onOkClick: () => CallUtilities.dial(
                          isEmergency: false,
                          userModel: userModel,
                          member: widget.memberUserInfo,
                          context: context,
                          programTitle: widget.seshProgram.title,
                          programId: widget.seshProgram.id!,
                          callType: CallType.videoCall,
                        ),
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: Icon(Icons.phone),
                  onPressed: () {
                    Future.delayed(
                      Duration.zero,
                      () => AppDialog.titleButtonDialog(
                        context,
                        title: AppLanguage.vaudeo,
                        message: AppLanguage.vaudeoCallWarningMessage,
                        buttonText: AppLanguage.connectAudioCall,
                        onOkClick: () => CallUtilities.dial(
                          isEmergency: false,
                          userModel: userModel,
                          member: widget.memberUserInfo,
                          context: context,
                          programTitle: widget.seshProgram.title,
                          programId: widget.seshProgram.id!,
                          callType: CallType.voiceCall,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
        if (!widget.currentUserIsChatCreator && widget.chatType.isProgram && widget.isAdmin )
          MemberRowIcon(
            assetString: Assets.pchat_blue,
            onTap: () => AppDialog.glassDialog(
              context,
              content: PrivateMessagePU(
                isEllipse: false,
                currentUserInfo: widget.currentUserInfo!,
                isProgram: widget.chatType.isProgram,
                otherUserChatMember: widget.memberUserInfo,
              ),
            ),
            height: widget.iconHeight * 0.8,
          ),
        if (notbelievingChatMember(
                memberId: widget.memberUserInfo.userId, userModel: userModel, userInfo: widget.currentUserInfo) &&
            !widget.memberUserInfo.userNotAcceptingBelievers &&
            !_pageOwnerHasPendingbelieveRequest)
          Transform.translate(
            offset: Offset(0, widget.chatType.isSeshOrProgram ? -3.5 : 0),
            child: MemberRowIcon(
              assetString: Assets.add_believers,
              onTap: () => _believeIconOnTap(widget.memberUserInfo),
              height: widget.iconHeight,
            ),
          ),
        Space(),
      ],
    );
  }

  void _believeIconOnTap(UserInfo member) async {
    final BelieverMotivator userTobelieve = BelieverMotivator(
      avatar: member.avatar,
      firstName: member.firstName,
      title: member.title,
      userId: member.userId,
      status: member.status,
      sex: member.sex,
      believeTime: TimeStamp.now(),
      isChief: false,
      isMotivator: false,
      presence: member.presence,
    );
    final BelieverMotivator thisUser = BelieverMotivator(
      avatar: userModel.avatar,
      status: userModel.status,
      firstName: userModel.firstName,
      title: userModel.title,
      userId: userModel.userId,
      sex: userModel.gender ?? 'm',
      believeTime: TimeStamp.now(),
      isChief: false,
      isMotivator: false,
      presence: true,
    );
    // Believing User Icon on Tap Function
    if (member.isPrivate && !_pageOwnerHasPendingbelieveRequest) {
      widget.memberUserInfo.addPendingbelieveRequestsReceived(userModel.userId);
      database.sendbelieveRequest(
        requestedUserId: userTobelieve.userId,
        thisUserId: thisUser.userId);
      
      setState(() {});
      AppMethods.showToast(context, message: AppLanguage.believerRequestSend);
    } else {
      widget.memberUserInfo.addbeliever(userModel.userId);
      database.believeUser(userTobelieve: thisUser.toMap(), thisUser: userTobelieve.toMap());
      setState(() {});
      AppMethods.showToast(context, message: AppLanguage.believed);
    }
  }

}