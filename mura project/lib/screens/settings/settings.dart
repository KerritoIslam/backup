import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mura/controllers/app_preferences.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/pages.dart';
import 'package:mura/widgets/popups/info_series_popup.dart';
import 'package:mura/widgets/text_display.dart';
import '../../miscellaneous/constants/app_language.dart';
import '../../widgets/space.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/screens/sign_in/pin_login.dart';

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> with TickerProviderStateMixin {
  final Completer<void> _viewBuiltCompleter = Completer<void>();
  late UserInfo currentUserInfo;
  bool viewHasLoaded = false;
  bool settingsPopUp = false;
  bool settingsCheck = false;
  bool databaseDownloadCheck = false;
  late Database database;
  late UserModel userModel;
  late TabController tabController;
  late String userPin;
  String userID = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewBuiltCompleter.complete();
    });
    tabController = TabController(length: 3, vsync: this);
    getUserPin();
    getUserID();
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  void getUserPin() async {
    userPin = await AppPreferences.getPin() ?? "";
  }

  void getUserID () async {
    userID = await AppPreferences.getUserId();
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
          await getUserInfo(context);
        }
      }
    });
    return DatabaseWidget(
      databaseCall: database.getUserInfoStream(userId: userModel.userId),
      pageGenerator: (userInfoMap) {
        UserInfo currentUserInfo = UserInfo.fromMap(userInfoMap, 
            userId: userModel.userId);
        return BasePage(
          padding: EdgeInsets.only(top: Dimensions.XXLARGE_MARGIN),
          leftAction: LeftAction.back,
          title: AppLanguage.settings,
          showChecklist: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _settingsCategory(
                Icons.person,
                "Your Account",
                () {
                  AppDialog.glassDialog(
                    fullScreen: true,
                    context, 
                    useSafeArea: false,
                    content: PinLoginContent(
                      userPinEncrypted: userPin, 
                      userid: userID,
                      onPinSucess: () {
                        Navigation.goToAccountPage(context, currentUserInfo: currentUserInfo);
                    }),
                  );
                },
              ),
              _settingsCategory(
                  Icons.lock_rounded,
                  "Privacy",
                  () => Navigation.goToPrivacyPage(context,
                      userInfo: currentUserInfo)),
              _settingsCategory(
                  Icons.help,
                  "Help",
                  () => Navigation.goToHelpPage(
                        context,
                      )),
              SizedBox(
                height: Dimensions.NORMAL_MARGIN,
              ),
              if (currentUserInfo.dateJoinedMura != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: "Villager since ",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          TextSpan(
                            text: DateFormat('MMMM d, yyyy').format(
                                  currentUserInfo.dateJoinedMura!,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: Dimensions.NORMAL_MARGIN,
                    )
                  ],
                ),
              Space(spacing: Spacing.ambitious),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  SignOutButton(),
                ],
              ),
              Space(),
            ],
          ),
        );
      },
      downloadMethod: DownloadMethod.stream,
    );
  }

  Future<void> getUserInfo(BuildContext context) async {
    currentUserInfo = UserInfo();

    databaseDownloadCheck = true;
    DocumentSnapshot snapshot =
        await database.downloadUserInfo(userId: userModel.userId);
    currentUserInfo = UserInfo.fromSnapshot(snapshot);
    Future.delayed(Duration(seconds: 0), () {
      settingsCheck = currentUserInfo.infoSeries?.settings ?? false;
      if (settingsCheck == false && settingsPopUp == false) {
        settingsPopUp = true;
        InfoSeriesPopup.showSettingsPopUp(context, currentUserInfo, database);
      }
    });
  }

  _settingsCategory(IconData icon, String title, onTap) {
    return InkWell(
      onTap: onTap,
      child: SectionContainer(
        height: 45,
        isCircle: false,
        width: double.infinity,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: AppColors.feintDark,
            ),
            Space(),
            Expanded(
              child: TextDisplay(
                text: title,
                fontSize: FontSize.xlarge,
                fontWeight: FontWeight.w600,
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: AppColors.feintDark),
          ],
        ),
      ),
    );
  }
}
