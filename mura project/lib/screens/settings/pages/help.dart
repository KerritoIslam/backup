import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/widgets/social_row/social_card/functions/launch_url.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/pages.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class HelpPage extends StatefulWidget {
  const HelpPage({super.key});

  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage>
    with SingleTickerProviderStateMixin {
  final Completer<void> _viewBuiltCompleter = Completer<void>();
  late UserInfo currentUserInfo;
  bool viewHasLoaded = false;
  bool accountPopUp = false;
  bool accountCheck = false;
  late AnimationController _controller;
  bool databaseDownloadCheck = false;
  late Database database;
  late UserModel userModel;

// initstate
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewBuiltCompleter.complete();
    });
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);

    _viewBuiltCompleter.future.then((_) async {
      if (!viewHasLoaded) {
        viewHasLoaded = true;
        await Future.delayed(Duration(seconds: 2));

        if (!databaseDownloadCheck) {
          currentUserInfo = UserInfo();
          databaseDownloadCheck = true;
          DocumentSnapshot snapshot =
              await database.downloadUserInfo(userId: userModel.userId);
          currentUserInfo = UserInfo.fromSnapshot(snapshot);
        }
      }
    });
    return BasePage(
        padding: EdgeInsets.only(
          top: Dimensions.XXLARGE_MARGIN,
        ),
        leftAction: LeftAction.back,
        title: AppLanguage.help,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _settingsCategory(
                icon: Icons.question_answer,
                AppLanguage.qnA,
                isUnlocked: true,
                isExternal: true,
                onTap: () =>
                    launchWebViewUrl(context, url: "www.mura.fit/help")),
            _settingsCategory(
                icon: Icons.policy_outlined,
                AppLanguage.policies,
                isUnlocked: true,
                isExternal: true,
                onTap: () =>
                    launchWebViewUrl(context, url: "www.mura.fit/policies")),
            _settingsCategory(
                icon: Icons.account_circle_sharp,
                AppLanguage.accountTypes,
                isUnlocked: true,
                isExternal: true,
                onTap: () =>
                    launchWebViewUrl(context, url: "www.mura.fit/accounts")),
            _settingsCategory(
                icon: Icons.tour,
                AppLanguage.tour,
                isUnlocked: true,
                onTap: () => _controller.forward()),
            Space(spacing: Spacing.ambitious),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [SignOutButton()],
            ),
            Space(),
          ],
        ));
  }

  _settingsCategory(String title,
      {VoidCallback? onTap,
      isUnlocked = false,
      Widget? trailing,
      IconData? icon,
      bool isProfile = false,
      bool isExternal = false}) {
    return SectionContainer(
      onTap: onTap,
      height: 45,
      rounding: BorderRadius.all(Radius.zero),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null)
            isProfile
                ? ImageIcon(
                    AssetImage(Assets.home_profile_icon),
                    color: AppColors.feintDark,
                  )
                : Icon(
                    icon,
                    color: AppColors.feintDark,
                  ),
          Space(),
          TextDisplay(
              text: title,
              fontSize: FontSize.xlarge,
              fontWeight: FontWeight.w600),
          if (!isUnlocked) ...[
            Space(
              spacing: Spacing.small,
            ),
            Icon(
              Icons.lock_rounded,
              color: AppColors.feintDark,
            ),
          ],
          Space(
            spacing: Spacing.ambitious,
          ),
          if (trailing == null)
            isExternal
                ? Icon(
                    Icons.open_in_new,
                    color: AppColors.feintDark,
                  )
                : RotationTransition(
                  turns: Tween(begin: 0.25, end: 0.75).animate(_controller),
                  child: Icon(
                    Icons.arrow_forward_ios,
                    color: AppColors.feintDark,
                  ),
                  ),
          if (trailing != null) trailing
        ],
      ),
    );
  }
}
