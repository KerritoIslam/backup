import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mura/controllers/app_preferences.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/pages.dart';
import 'package:mura/widgets/popups/info_series_popup.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../miscellaneous/constants/app_language.dart';
import '../../../widgets/space.dart';

class Account extends StatefulWidget {
  final UserInfo userInfo;

  const Account({super.key, required this.userInfo});

  @override
  State<Account> createState() => _AccountState();
}

class _AccountState extends State<Account> {
  final Completer<void> _viewBuiltCompleter = Completer<void>();
  late UserInfo currentUserInfo;
  bool viewHasLoaded = false;
  bool accountPopUp = false;
  bool accountCheck = false;
  bool databaseDownloadCheck = false;
  late Database database;
  late UserModel userModel;
  late String userPin;
// initstate

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getUserPin();
      _viewBuiltCompleter.complete();
    });
  }

  void getUserPin() async {
    userPin = await AppPreferences.getPin() ?? "";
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
          Future.delayed(Duration(seconds: 0), () {
            accountCheck = currentUserInfo.infoSeries?.account ?? false;
            if (accountCheck == false && accountPopUp == false) {
              accountPopUp = true;
              InfoSeriesPopup.showAccountPopUp(
                  context, currentUserInfo, database);
            }
          });
        }
      }
    });
    return BasePage(
        padding: EdgeInsets.only(
          top: Dimensions.XXLARGE_MARGIN,
        ),
        isSubsection: true,
        preview: () {
          Navigation.goToSettings(
            context,
            replaceCurrent: true
          );
        },
        leftAction: LeftAction.back,
        title: AppLanguage.account,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _settingsCategory(
                icon: Icons.person,
                isProfile: true,
                AppLanguage.profile,
                isUnlocked: true, onTap: () {
              Navigation.goToProfileInformation(context,
                  currentUserInfo: widget.userInfo);
            }),
            _settingsCategory(onTap: () {
              Navigation.goToAlertsSettings(context,
                  currentUserInfo: widget.userInfo);
            }, icon: Icons.crisis_alert, AppLanguage.alerts, isUnlocked: true),
            _settingsCategory(
                icon: Icons.shopping_bag_rounded,
                AppLanguage.purse,
                isUnlocked: true, onTap: () {
              Navigation.goToPurseProfile(context,
                  currentUserInfo: widget.userInfo);
            }),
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
      bool isProfile = false}) {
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
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.feintDark,
            ),
          if (trailing != null) trailing
        ],
      ),
    );
  }
}