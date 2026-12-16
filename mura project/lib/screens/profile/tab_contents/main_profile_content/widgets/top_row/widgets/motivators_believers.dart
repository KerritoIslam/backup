import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/believer_motivator.dart';
import 'package:mura/objects/info_series.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/tab_contents/main_profile_content/widgets/top_row/functions/show_user_list.dart';
import 'package:mura/screens/profile/tab_contents/main_profile_content/widgets/top_row/widgets/motiovator_believer_invite_pu.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/popups/info_series_popup.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_image.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MotivatorsBelievers extends StatefulWidget {
  const MotivatorsBelievers({
    super.key,
    required this.isbelieversInfo,
    required this.userInfo,
    required this.profileBelongsToUser,
  });

  final bool isbelieversInfo;
  final UserInfo userInfo;
  final bool profileBelongsToUser;

  @override
  State<MotivatorsBelievers> createState() => _MotivatorsBelieversState();
}

class _MotivatorsBelieversState extends State<MotivatorsBelievers> {
  final Completer<void> _viewBuiltCompleter = Completer<void>();
  bool _userbelievingPageUser = false;
  bool _pageOwnerMotivatingUser = false;
  bool _pageOwnerHasPendingMotivatingRequest = false;
  bool _pageOwnerHasPendingbelieveRequest = false;
  late Database database;
  late UserModel userModel;
  late UserInfo currentUserInfo;
  bool motivatorsCheck = false;
  bool databaseDownloadCheck = false;
  late InfoSeries userInfoSeriesHolder;

  @override
  void initState() {
    super.initState();
    currentUserInfo = UserInfo();
    WidgetsBinding.instance.addPostFrameCallback((_) => _viewBuiltCompleter.complete());
  }

  @override
  void didChangeDependencies() {
    _viewBuiltCompleter.future.then((_) async {
      if (!databaseDownloadCheck) {
        databaseDownloadCheck = true;
        DocumentSnapshot snapshot =
            await database.downloadUserInfo(userId: userModel.userId);
        currentUserInfo = UserInfo.fromSnapshot(snapshot);
        userInfoSeriesHolder = currentUserInfo.infoSeries!;
        setState(() {});
      }
    });
    userModel = UserModel.of(context);
    userInfoSeriesHolder = InfoSeries();
    database = Database(userId: userModel.userId);
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    final key =
        widget.isbelieversInfo ? AppLanguage.believers : AppLanguage.motivators;
    
    _userbelievingPageUser = widget.userInfo.believingList?.contains(userModel.userId) ?? false;
    _pageOwnerMotivatingUser =
        widget.userInfo.motivatingList?.contains(userModel.userId) ?? false;
    bool reducedOpacity = false;
    _pageOwnerHasPendingMotivatingRequest = widget.userInfo
        .pendingMotivatorRequestsReceived
        ?.contains(userModel.userId) ?? false;
    _pageOwnerHasPendingbelieveRequest =
        widget.userInfo.pendingbelieveRequestsReceived?.contains(userModel.userId) ?? false;
    switch (_getImage) {
      case Assets.add_motivators:
        reducedOpacity = _pageOwnerHasPendingMotivatingRequest;
        break;
      case Assets.add_believers:
        reducedOpacity = _pageOwnerHasPendingbelieveRequest;
        break;
      default: break;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
      Space(
        spacing: Spacing.large,
      ),
      TappableImage(
          assetPath: _getImage,
          opacity: reducedOpacity ? 0.5 : null,
          height: 35,
          width: 45,
          onTap: _onTapImage),
      Space(
        spacing: Spacing.small,
      ),
      GestureDetector(
          onTap: () => _onTapNumWords(key),
          child: Column(children: [
            TextDisplay(
              text: (widget.isbelieversInfo
                      ? widget.userInfo.believersList
                      : widget.userInfo.motivatorsList)
                  ?.length
                  .toString() ?? '0',
              fontFamily: FontFamily.dashCredentials,
              fontWeight: FontWeight.bold,
              fontSize: FontSize.xlarge,
              fontColor: FontColor.darkest,
            ),
            TextDisplay(
              text: key,
              fontFamily: FontFamily.dashCredentials,
              fontSize: FontSize.normal,
              fontWeight: FontWeight.w600,
              fontColor: FontColor.hintText,
            ),
          ]))
    ]);
  }

  void _onTapImage() async {
    debugPrint("State1 -> ${widget.userInfo.status}");
    debugPrint("State2 -> ${userModel.status}");
    if (widget.profileBelongsToUser) {
      AppDialog.glassDialog(context,
        content: FutureBuilder<String?>(
          future: getAlpha2Code(widget.userInfo.basedInPosition!.latitude,widget.userInfo.basedInPosition!.longitude),
          builder: (context, snapshot) {
            return MotivatorbelieverInvitePU(
              alpha2Code: snapshot.data,
              isbeliever: widget.isbelieversInfo,
              currentUserInfo: widget.userInfo,
            );
          }
        ),
        );
    } else {
      final BelieverMotivator pageOwner = BelieverMotivator(
          avatar: widget.userInfo.avatar,
          firstName: widget.userInfo.firstName,
          title: widget.userInfo.title,
          userId: widget.userInfo.userId,
          sex: widget.userInfo.sex,
          believeTime: TimeStamp.now(),
          isChief: false,
          isMotivator: false,
          presence: widget.userInfo.presence);
      final BelieverMotivator thisUser = BelieverMotivator(
          avatar: userModel.avatar,
          firstName: userModel.firstName,
          title: userModel.title,
          userId: userModel.userId,
          sex: userModel.gender ?? 'm',
          believeTime: TimeStamp.now(),
          isChief: false,
          isMotivator: false,
          presence: true);
      if (widget.isbelieversInfo) {
        // Believe User Icon Tap Function
        if (_userbelievingPageUser) {
          _showMessage(AppLanguage.removeBeliever);
          widget.userInfo.removebeliever(thisUser.userId);
          database.disbelieveUser(userIdToDisbelieve: pageOwner.userId);
          setState(() {});
        } else {
          // Believing User Icon on Tap Function
          if (widget.userInfo.userNotAcceptingBelievers) {
            _showMessage(AppLanguage.notAcceptingbelieversWarning);
          } else if (widget.userInfo.isPrivate && _pageOwnerHasPendingbelieveRequest) {
            _showMessage(AppLanguage.awatingUsersPendingRequest(widget.userInfo.firstName));
          } else if (widget.userInfo.isPrivate && !_pageOwnerHasPendingbelieveRequest) {
            _showMessage(AppLanguage.believerRequestSend);
            widget.userInfo.addPendingbelieveRequestsReceived(userModel.userId);
            database.sendbelieveRequest(
              requestedUserId: pageOwner.userId,
              thisUserId: thisUser.userId);
            setState(() {});
          } else {
            // Believe user add user believe
            database
              .believeUser(userTobelieve: thisUser.toMap(), thisUser: pageOwner.toMap());
              widget.userInfo.addbeliever(thisUser.userId);
              setState(() {});
              _showMessage(AppLanguage.believed);
          }
        }
      } else {
        // Motivating user Icon Tap Function
        if (_pageOwnerMotivatingUser) {
          AppDialog.yesNoDialog(context,
            message: AppLanguage.removeMotivatorMessage,
            onYesClick: () {
              _showMessage(AppLanguage.removeMotivating);
              widget.userInfo.removeMotivating(thisUser.userId);
              setState(() {});
              database.unmotivateUser(
                  userIdToUnmotivate: thisUser.userId,
                  unMotivatingUserId: pageOwner.userId);
            });
        } else {
          // Not Motivating User Icon on Tap Function
          int motivatingLength = widget.userInfo.motivatingList?.length ?? 0;
          int motivatorsLength = currentUserInfo.motivatorsList?.length ?? 0;
          if (_pageOwnerHasPendingMotivatingRequest) {
            _showMessage(AppLanguage.awatingUsersPendingRequest(widget.userInfo.firstName));
          } else if (widget.userInfo.userNotAcceptingMotivators) {
            _showMessage(AppLanguage.notAcceptingMotivatorRequestsWarning);
          } else if (motivatingLength >= AppConstants.maxTotalMotivating) {
            _showMessage(AppLanguage.alreadyHaveMaxMotivatingWarning);  
          } else if (motivatorsLength >= AppConstants.maxTotalMotivators) {
            _showMessage(AppLanguage.alreadyHaveMaxMotivatorsWarning);
          } else {
            _showMessage(AppLanguage.motivatorRequestSend);
            widget.userInfo.addPendingMotivatorRequestsReceived(userModel.userId);
            setState(() {});
            database.sendMotivateRequest(
                requestedUserId: pageOwner.userId,
                thisUserId: thisUser.userId);
          }
        }
      }
    }
  }

  _onTapNumWords(key) {
    if (_privateMotivatorsbelievers) {
      _showMessage(AppLanguage.villagerIsPrivateWarning);
    } else {
      showUserList(context,
          title: key,
          userInfo: widget.userInfo,
          profileBelongsToUser: widget.profileBelongsToUser,
          tabbed: true);

      motivatorsCheck = currentUserInfo.infoSeries?.motivators ?? false;
      userInfoSeriesHolder = currentUserInfo.infoSeries!;
      if (motivatorsCheck == false) {
        InfoSeriesPopup.showMotivatorsPopUp(context, userInfoSeriesHolder,
            currentUserInfo, database, userModel);
      }
    }
  }

  String get _getImage {
    if (widget.isbelieversInfo) {
      if (_userbelievingPageUser || widget.profileBelongsToUser) {
        return Assets.believer_added;
      }
      if (widget.userInfo.userNotAcceptingBelievers) {
        return Assets.believers_blocked;
      }
      return Assets.add_believers;
    }
    int motivatingLength = widget.userInfo.motivatingList?.length ?? 0;
    int motivatorsLength = currentUserInfo.motivatorsList?.length ?? 0;
    if (_pageOwnerMotivatingUser || widget.profileBelongsToUser) {
      return Assets.motivator_added;
    }
    if (_pageOwnerHasPendingMotivatingRequest) {
      return Assets.add_motivators;
    }
    if (motivatingLength >= AppConstants.maxTotalMotivating || motivatorsLength >= AppConstants.maxTotalMotivators || widget.userInfo.userNotAcceptingMotivators) {
      return Assets.motivators_blocked;
    }
    return Assets.add_motivators;
  }

  _showMessage(String text) => AppMethods.showToast(context, message: text);

  bool get _privateMotivatorsbelievers {
    if (widget.userInfo.isPrivate && !widget.profileBelongsToUser) {
      bool viewerIsMotivator =
          (widget.userInfo.motivatorsList ?? []).contains(userModel.userId);
      bool viewerIsbeliever =
          (widget.userInfo.believersList ?? []).contains(userModel.userId);
      bool viewerIsMotivatorBeliever = viewerIsMotivator || viewerIsbeliever;
      if (!viewerIsMotivatorBeliever) return true;
    }
    return false;
  }
}
