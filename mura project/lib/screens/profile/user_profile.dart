import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/profile_types/individual_profile.dart';
import 'package:mura/screens/profile/profile_types/other_profile.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/popups/info_series_popup.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/widgets/text_display.dart';

class UserProfile extends StatefulWidget {
  const UserProfile(
      {super.key,
      required this.userId,
      this.startPageIndex,
      this.isSignUp,
      this.initialIndex,
      this.initialProgramId,
      this.initialSearchQuery,
      this.showBack,
      this.isDashPU = false});
  final String userId;
  final int? startPageIndex;
  final String? initialSearchQuery;
  final int? initialIndex;
  final String? initialProgramId;
  final bool? isSignUp;
  final bool? showBack;
  final bool isDashPU;

  @override
  State<UserProfile> createState() => _UserProfileState();
}

class _UserProfileState extends State<UserProfile> with SingleTickerProviderStateMixin {
  final Completer<void> _viewBuiltCompleter = Completer<void>();
  bool signUpPopUp = false;
  bool hasDashPu = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _viewBuiltCompleter.complete());
  }

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);
    return Container(
      height: double.infinity,
      width: double.infinity,
      decoration: BoxDecoration(image: DecorationImage(image: AssetImage(Assets.app_background), fit: BoxFit.cover)),
      child: DatabaseWidget(
        databaseCall: database.getUserInfoStream(userId: widget.userId),
        downloadMethod: DownloadMethod.stream,
        pageGenerator: (Map<String, dynamic> rawMap) {
          UserInfo userInfo = UserInfo.fromMap(rawMap, userId: widget.userId);
          _viewBuiltCompleter.future.then((_) {
            // Dash SPU
            if (widget.startPageIndex == 1 && widget.isDashPU && hasDashPu) {
              SlidingPopUp.baseSlidingPopUp(context,
                title: "Dash SPU",
                TextDisplay(text: "This is a Dummy text for Dash Pop Up"),
                SlidingPopUpHeight.half);
              hasDashPu = true;
            }
            // Info series PU
            Future.delayed(Duration(seconds: 1), () {
              bool profileCheck = userInfo.infoSeries?.profile ?? false;
                if (profileCheck == false && !signUpPopUp) {
                  signUpPopUp = true;
                  InfoSeriesPopup.showProfilePopUp(context, userInfo, database);
                }
            });
          });
          UserType? userType = userInfo.getUserType();
          if (userType?.isProvider ?? false) {
            return OtherProfile(
                initialSearchQuery: widget.initialSearchQuery,
                userInfo: userInfo,
                showback: widget.showBack,
                initialIndex: widget.initialIndex,
                initialProgramId: widget.initialProgramId,
                startPageIndex: widget.startPageIndex);
          }
          if (userType == UserType.individual) {
            return IndividualProfile(
              userInfo: userInfo,
              initialIndex: widget.initialIndex,
              showBack: widget.showBack,
              profileBelongsToUser: userInfo.userId == userModel.userId);
          }
          return Container();
        },
      ),
    );
  }

}