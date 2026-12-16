import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/settings/pages/widgets/alerts/widgets/alert_row.dart';
import 'package:mura/screens/settings/pages/widgets/alerts/widgets/alert_setting_row.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/pages.dart';
import 'package:mura/widgets/space.dart';

class AlertSettings extends StatefulWidget {
  final UserInfo userInfo;
  const AlertSettings({super.key, required this.userInfo});

  @override
  State<AlertSettings> createState() => _AlertSettingsState();
}

class _AlertSettingsState extends State<AlertSettings> {
  late UserInfo currentUserInfo;
  bool viewHasLoaded = false;
  late Database database;
  late UserModel userModel;
  late final ScrollController _scrollController;
  
  @override
  initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    return BasePage(
        padding: EdgeInsets.only(
          left: Dimensions.SLIM_NORMAL_MARGIN,
          right: Dimensions.SLIM_NORMAL_MARGIN,
        ),
        onAppbarTap: () => _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeIn,
          ),
        leftAction: LeftAction.back,
        title: AppLanguage.alert,
        child: ListView(
          controller: _scrollController,
          children: const [
            Space(
              spacing: Spacing.large,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                BaseButton(
                  text: AppLanguage.save,
                  width: 100,
                  height: 30,
                ),
                Space(spacing: Spacing.small),
                BaseButton(
                  text: AppLanguage.revert,
                  color: AppColors.red,
                  width: 100,
                  height: 30,
                ),
              ],
            ),
            Space(
              spacing: Spacing.normal,
            ),
            AlertRow(title: AppLanguage.village),
            AlertSettingRow(title: AppLanguage.flexOnMyPosts),
            AlertSettingRow(title: AppLanguage.responsesToMyPost),
            AlertSettingRow(title: AppLanguage.repliesToMyResponse),
            AlertSettingRow(title: AppLanguage.bcastsToMyPost),
            Space(
              spacing: Spacing.normal,
            ),
            AlertRow(title: AppLanguage.profile),
            AlertSettingRow(title: AppLanguage.newFollower),
            AlertSettingRow(title: AppLanguage.motivatorRequest),
            AlertSettingRow(title: AppLanguage.needsMotivation),
            AlertSettingRow(title: AppLanguage.asDayReminder),
            AlertSettingRow(title: AppLanguage.upcoming),
            Space(
              spacing: Spacing.normal,
            ),
            AlertRow(title: AppLanguage.study),
            AlertSettingRow(title: AppLanguage.commentOnMyBlog),
            AlertSettingRow(title: AppLanguage.questionOnMyBlog),
            AlertSettingRow(title: AppLanguage.replyToMyBlogResponse),
            AlertSettingRow(title: AppLanguage.bcastsMyBlog),
            Space(
              spacing: Spacing.normal,
            ),
            AlertRow(title: AppLanguage.video),
            AlertSettingRow(title: AppLanguage.commentOnMyVideo),
            AlertSettingRow(title: AppLanguage.questionOnMyVideo),
            AlertSettingRow(title: AppLanguage.repliesToMyVideoResponse),
            AlertSettingRow(title: AppLanguage.bcastsMyVideo),
            Space(
              spacing: Spacing.normal,
            ),
            AlertRow(title: AppLanguage.seek),
            AlertSettingRow(title: AppLanguage.newClientInMyProgram),
            AlertSettingRow(title: AppLanguage.etSendsPlanForYourGoal),
            AlertSettingRow(title: AppLanguage.chatFromSesh),
            AlertSettingRow(title: AppLanguage.chatFromProgram),
            AlertSettingRow(title: AppLanguage.videoAddedToProgram),
            AlertSettingRow(title: AppLanguage.blogAddedToProgram),
            AlertSettingRow(title: AppLanguage.seshInvitation),
            AlertSettingRow(title: AppLanguage.programInvitation),
            AlertSettingRow(title: AppLanguage.infoTextFromSesh),
            AlertSettingRow(title: AppLanguage.infoTextFromProgram),
            Space(
              spacing: Spacing.normal,
            ),
            AlertRow(title: AppLanguage.pchat),
            AlertSettingRow(title: AppLanguage.chatFromPchat),

            Space(spacing: Spacing.large),
          ],
        ));
  }
}
