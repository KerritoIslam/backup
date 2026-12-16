import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/objects/social_links.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/widgets/social_row/social_row.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/dialogs/report_dialog.dart';

class SocialVillageFlagRow extends StatefulWidget {
  const SocialVillageFlagRow({
    super.key,
    required this.userInfo,
    required this.profileBelongsToUser,
    required this.tabController,
  });

  final UserInfo userInfo;
  final bool profileBelongsToUser;
  final TabController? tabController;

  @override
  State<SocialVillageFlagRow> createState() => _SocialVillageFlagRowState();
}

class _SocialVillageFlagRowState extends State<SocialVillageFlagRow> {
  late Database database;

  void _onFlagTap() => AppDialog.glassDialog(
      context,
      content: ReportDialog(
        itemId: widget.userInfo.userId,
        reportSourceType: ReportSourceType.profile,
      ),
      height: DialogPopUpHeight.small,
    );

  @override
  Widget build(BuildContext context) {
    database = Database(userId: widget.userInfo.userId);
    double cardSize = MediaQuery.of(context).size.height * .04;
    return Padding(
      padding: const EdgeInsets.only(right: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SocialRow(
            tabController: widget.tabController,
            userInfo: widget.userInfo,
            profileBelongsToUser: widget.profileBelongsToUser,
            onSave: (SocialLinks socialLinks) => database.updateUserLinks(socialLinks.toMap()),
            cardSize: cardSize,
            onFlagTap: _onFlagTap,
          ),
        ],
      ),
    );
  }
}
