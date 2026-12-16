import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/call_model.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/chat_member.dart';
import 'package:mura/objects/believer_motivator.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/utils/vaudeo_call_utils/call_utilities.dart';
import 'package:mura/widgets/avatar.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/user_list/user_list.dart';
import 'package:shimmer/shimmer.dart';

class HealthCardEmergencyContact extends StatefulWidget {
  const HealthCardEmergencyContact({
    super.key,
    required this.healthCardUserInfo,
    required this.currentUserIsHealthCardOwner,
    required this.onSelect,
    this.program,
    this.emergencyContact,
    this.isAuthor = false,
  });

  final UserInfo? healthCardUserInfo;
  final bool currentUserIsHealthCardOwner;
  final Function(String) onSelect;
  final String? emergencyContact;
  final bool isAuthor;
  final Program? program;

  @override
  State<HealthCardEmergencyContact> createState() => _HealthCardEmergencyContactState();
}

class _HealthCardEmergencyContactState extends State<HealthCardEmergencyContact> {
  List<BelieverMotivator>? _motivators;
  final iconHeight = 20.0;
  bool showCall = false;

  @override
  Widget build(BuildContext context) {
    Database database = Database(userId: "");
    if(widget.healthCardUserInfo?.motivatorsList?.isEmpty ?? true) {
      return redOutline(_mainContent());
    }
    return (widget.currentUserIsHealthCardOwner && widget.emergencyContact == null)
        ? FutureBuilder<dynamic>(
            future: database.downloadListOfUserInfos(
                userIds: widget.healthCardUserInfo!.motivatorsList ?? []),
            builder: (context, AsyncSnapshot snapshot) {
              if (!snapshot.hasData) return _emergencyContactDDShimmer;
              if (snapshot.data == null) return Container();
              _setMotivatorsData(snapshot.data);
              return _mainContent();
            })
        : (widget.isAuthor ? redOutline(_mainContent()) : _mainContent());
  }

  Widget redOutline(Widget child) {
    return Container(
      padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING)),
        color: AppColors.redAccent,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextDisplay(
            text: AppLanguage.emergencyContact,
            fontColor: FontColor.white,
          ),
          Space(
            spacing: Spacing.small,
          ),
          child,
        ],
      ),
    );
  }

  Widget _mainContent() => TappableContainer(
        height: MediaQuery.of(context).size.height * .04,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING)),
            color: AppColors.white),
        child: _emergencyContactDD,
        onTap: () => widget.currentUserIsHealthCardOwner
            ? AppDialog.glassDialog(context,
                content: UserList(
                    userList: _motivators!,
                    onDone: (selectedUsers) {
                      Navigator.of(context).pop();
                      widget.onSelect(selectedUsers.first.userId);
                    }))
            : null,
      );

  Widget get _emergencyContactDD {
    return widget.emergencyContact != null
        ? _emergencyContactRow
        : _selectEmergencyContact;
  }

  Widget get _selectEmergencyContact {
    return Container(
          decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING)),
              color: AppColors.white),
          child: Row(
            children: [
              Space(),
              TextDisplay(
                text: widget.isAuthor ? AppLanguage.askYourClient : AppLanguage.selectEmergencyContact,
              ),
              Space(
                spacing: Spacing.ambitious,
              ),
              if(!widget.isAuthor)
              Icon(
                Icons.arrow_drop_down,
                color: AppColors.deepBlue,
              )
            ],
          ),
        );
  }

  Widget get _emergencyContactRow {
    final database = Database();
    return FutureBuilder(
      future: database.downloadUserInfo(userId: widget.emergencyContact!),
      builder: (context, AsyncSnapshot snapshot) {
        if (!snapshot.hasData) return _emergencyContactDDShimmer;
        final emergencyContactUserInfo = UserInfo.fromSnapshot(snapshot.data);
        final userModel = UserModel.of(context);
        final member = ChatMemberInfo(userId: widget.emergencyContact!, isAdmin: false, status: userModel.status,userType:emergencyContactUserInfo.userType, chatId: '', isActive: true, sex: emergencyContactUserInfo.sex);
        member.avatar = emergencyContactUserInfo.avatar;
        member.title = emergencyContactUserInfo.title;
        member.firstName = emergencyContactUserInfo.firstName;
        member.lastName = emergencyContactUserInfo.lastName;
        
        return Row(
          children: [
            Space(),
            ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(1)),
              child: Avatar(
                sourceUrl: emergencyContactUserInfo.avatar,
                height: iconHeight,
                width: iconHeight,
                tapDisabled: true,
              ),
            ),
            Space(),
            TextDisplay(
              text: '${emergencyContactUserInfo.firstName} ${emergencyContactUserInfo.lastName}',
            ),
            Space(
              spacing: Spacing.ambitious,
            ),
            widget.currentUserIsHealthCardOwner
                ? Icon(
                    Icons.arrow_drop_down,
                    color: AppColors.deepBlue,
                  )
                :  !showCall ? showCallButton() : 
                      callIcons(context, userModel, emergencyContactUserInfo),
            Space()
          ],
        );
      },
    );
  }

  Widget callIcons(
      BuildContext context, UserModel userModel, UserInfo member) {
    return Row(
      children: [
        GestureDetector(
          child: Icon(Icons.videocam,),
          onTap: () {
            Future.delayed(
              Duration.zero,
              () => AppDialog.titleButtonDialog(
                context,
                title: AppLanguage.vaudeo,
                message: AppLanguage.vaudeoCallWarningMessage,
                buttonText: AppLanguage.connectVideoCall,
                onOkClick: () => CallUtilities.dial(
                  firstNameEC: widget.healthCardUserInfo!.firstName,
                  isEmergency: true,
                  userModel: userModel,
                  member: member,
                  context: context,
                  programTitle: widget.program!.title,
                  programId: widget.program!.id!,
                  callType: CallType.videoCall,
                ),
              ),
            );
          },
        ),
        Space(),
        Space(),
        GestureDetector(
          child: Icon(Icons.phone),
          onTap: () {
            Future.delayed(
              Duration.zero,
              () => AppDialog.titleButtonDialog(
                context,
                title: AppLanguage.vaudeo,
                message: AppLanguage.vaudeoCallWarningMessage,
                buttonText: AppLanguage.connectAudioCall,
                onOkClick: () => CallUtilities.dial(
                  firstNameEC: widget.healthCardUserInfo!.firstName,
                  isEmergency: true,
                  userModel: userModel,
                  member: member,
                  context: context,
                  programTitle: widget.program!.title,
                  programId: widget.program!.id!,
                  callType: CallType.voiceCall,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget showCallButton() {
    return GestureDetector(
      onTap: (){
        setState(() {
          showCall = true;
        });
        Future.delayed(const Duration(seconds: 2), () {
          setState(() {
            showCall = false;
          });
        });
      },
    child: Image.asset(Assets.vaudeo, height: iconHeight ));
  }

  _setMotivatorsData(Map<String, dynamic> rawData) {
    rawData.forEach((userId, userInfoMap) {
      UserInfo currUserInfo = UserInfo.fromMap(userInfoMap);
      int index = _motivators!.indexWhere((e) => e.userId == userId);
      BelieverMotivator currbelieverMotivator = _motivators![index];
      currbelieverMotivator.avatar = currUserInfo.avatar;
      currbelieverMotivator.title = currUserInfo.title;
      currbelieverMotivator.firstName = currUserInfo.firstName;
      currbelieverMotivator.presence = currUserInfo.presence;
      _motivators![index] = currbelieverMotivator;
    });
  }

  Widget get _emergencyContactDDShimmer {
    return Container(
      height: 32,
      padding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING)),
          color: AppColors.white),
      alignment: Alignment.center,
      child: Row(
        children: [
          Shimmer.fromColors(
            baseColor: AppColors.feinterDark.withOpacity(0.7),
            highlightColor: AppColors.white,
            period: Duration(milliseconds: 1500),
            child: Container(
              height: iconHeight,
              width: iconHeight,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(Dimensions.SMALL_CARD_ROUNDING)),
                color: AppColors.feinterDark.withOpacity(0.7),
              ),
            ),
          ),
          Space(),
          Shimmer.fromColors(
            baseColor: AppColors.feinterDark.withOpacity(0.7),
            highlightColor: AppColors.white,
            period: Duration(milliseconds: 1500),
            child: Container(
              height: iconHeight,
              width: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(Dimensions.SMALL_CARD_ROUNDING)),
                color: AppColors.feinterDark.withOpacity(0.7),
              ),
            ),
          ),
          Space(
            spacing: Spacing.ambitious,
          ),
          Shimmer.fromColors(
              baseColor: AppColors.feinterDark.withOpacity(0.7),
              highlightColor: AppColors.white,
              period: Duration(milliseconds: 1500),
              child: Icon(
                Icons.arrow_drop_down,
                color: AppColors.feinterDark.withOpacity(0.7),
                size: 30,
              )),
          Space(),
        ],
      ),
    );
  }

}
