import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/avatar.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/verified_certified_icon.dart';

class SGSearchUserCard extends StatefulWidget {
  const SGSearchUserCard({
    super.key,
    required this.userInfo,
    required this.program,
    required this.onLoadChange
  });

  final UserInfo userInfo;
  final Program program;
  final VoidCallback onLoadChange;

  @override
  State<SGSearchUserCard> createState() => _SGSearchUserCardState();
}

class _SGSearchUserCardState extends State<SGSearchUserCard> {
  bool _inviteAllowed = false;

  @override
  void initState() {
    _inviteAllowed = !widget.program.userIsInvitedParticipantSG(widget.userInfo.userId);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    Database database = Database(userId: "");

    return SectionContainer(
      padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Avatar(sourceUrl: widget.userInfo.avatar, height: 40, width: 40,),
                Space(),
                TextDisplay(text: widget.userInfo.generateFullName(andTitle: true), fontSize: FontSize.xlarge,),
                Space(spacing: Spacing.small,),
                VerifiedCertifiedIcon(userInfo: widget.userInfo, iconSize: 40)
              ],
            ),
          ),
          Expanded(
            child: BaseButton(
              text: AppLanguage.invite,
              color: _inviteAllowed ? AppColors.mainAccent : AppColors.glassColor,
              fontColor: _inviteAllowed ? FontColor.white : FontColor.darkest,
              height: 40,
              onTap: () async {
                if (_inviteAllowed) {
                  widget.onLoadChange();
                  await database.inviteSGToProgram(programId: widget.program.id!, sgUserId: widget.userInfo.userId)
                  .then((_) {
                    AppMethods.showToast(context, message: AppLanguage.specialGuestInvited);
                    setState(() => _inviteAllowed = false);
                    widget.onLoadChange();
                  });
                }
              }
            )
          )
        ]
      )
    );
  }
}