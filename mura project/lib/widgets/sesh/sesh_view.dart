import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/checklist.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/sesh/widgets/expanded_view_content/expanded_view_content.dart';
import 'package:mura/widgets/sesh/widgets/expanded_view_content/functions/enter_button_on_tap.dart';
import 'package:mura/widgets/sesh/widgets/expanded_view_content/functions/join_button_validation.dart';
import 'package:mura/widgets/sesh/widgets/main_view_content/main_view_content.dart';
import '../../controllers/firebase/database.dart';
import 'widgets/expanded_view_content/functions/join_button_on_tap.dart';
import 'package:geolocator/geolocator.dart';

class SeshView extends StatefulWidget {
  const SeshView(
      {super.key, 
      this.currentPosition,
      required this.sesh,
      required this.checklist,
      this.onTap,
      this.reloadPage,
      this.inSeekScreen = false,
      this.profileView = false,
      this.isFaved = false,
      // this.onUnFave,
      this.isBcast = false,
      this.onTagClick});
  final Checklist checklist;
  final Position? currentPosition;
  final Sesh sesh;
  final VoidCallback? onTap;
  final Function(String value)? onTagClick;
  final Function()? reloadPage;
  final bool profileView;
  final bool inSeekScreen;
  final bool isFaved;
  // final Function(String)? onUnFave;
  final bool isBcast;

  @override
  State<SeshView> createState() => _SeshViewState();
}

class _SeshViewState extends State<SeshView> {
  late UserModel userModel;
  late Database database;
  bool showSeshBeVigilantWarning = true;
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final sesh = widget.sesh;
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    double screenHeight = MediaQuery.of(context).size.height;
    double height = screenHeight * .085;
    return DatabaseWidget(
      databaseCall: database.getUserInfoStream(userId: userModel.userId),
      assignId: true,
      downloadMethod: DownloadMethod.stream,
      pageGenerator: (userData) {
        UserInfo currentUserInfo = UserInfo.fromMap(userData, userId: userModel.userId);
        return FlexibleGlass(
          height: height,
          expandedHeight: widget.profileView || widget.isBcast ? height : height * 1.9,
          rounding: BorderRadius.zero,
          onTap: (isExpanded) {
            if (widget.isBcast) {
              Navigation.goToSeek(context, seshId: sesh.id);
            } else if (widget.profileView) {
              _onJoinEnterTap(sesh, currentUserInfo);
            } else {
              _onTapView(isExpanded);
            }
          },
          child: Column(children: [_mainViewContent(sesh, currentUserInfo), if (isExpanded) _expandedViewContent(sesh, currentUserInfo)]),
        );
      },
    );
  }

  Widget _mainViewContent(Sesh sesh, UserInfo currentUserInfo) => MainViewContent(
        onTagClick: widget.onTagClick,
        userInfo: currentUserInfo,
        sesh: sesh,
        reloadPage: widget.reloadPage,
        profileView: widget.profileView,
        isFaved: widget.isFaved,
        joinDisabled: userNotAllowed(widget.sesh, userModel, currentUserInfo),
        onTapEnter: () => enterButtonOnTap(context,
            currentPosition: widget.currentPosition,
            currentUserInfo: currentUserInfo,
            sesh: sesh,
            reloadPage: widget.reloadPage, 
            database: database),
        onTapJoin: () {
          if (widget.currentPosition == null) return;
          joinButtonOnTap(context,
            currentUserInfo: currentUserInfo,
            userModel: userModel,
            currentPosition: widget.currentPosition!,
            showSeshBeVigilantWarning: showSeshBeVigilantWarning,
            database: database,
            sesh: sesh,
            reloadPage: widget.reloadPage);
        },
        isBcast: widget.isBcast,
        inSeekScreen: widget.inSeekScreen,
        checklist: widget.checklist,
      );

  Widget _expandedViewContent(Sesh sesh, UserInfo currentUserInfo) => ExpandedViewContent(
        onTapEnter:()=> enterButtonOnTap(context,
            currentPosition: widget.currentPosition,
            currentUserInfo: currentUserInfo,
            sesh: sesh,
            reloadPage: widget.reloadPage, 
            database: database),
        currentPosition: widget.currentPosition,
        sesh: sesh,
        joinDisabled: userNotAllowed(widget.sesh, userModel, currentUserInfo),
        onTapJoin: () {
          if (widget.currentPosition == null) return;
          joinButtonOnTap(context,
            currentUserInfo: currentUserInfo,
            userModel: userModel,
            currentPosition: widget.currentPosition!,
            showSeshBeVigilantWarning: showSeshBeVigilantWarning,
            database: database,
            sesh: sesh,
            reloadPage: widget.reloadPage);
        },
        checklist: widget.checklist,
      );

  void _onTapView(bool isExpanded) {
    Future.delayed(Duration(milliseconds: isExpanded ? 300 : 100), () {
      if (widget.onTap != null) widget.onTap!();
      setState(() {
        this.isExpanded = isExpanded;
      });
    });
  }

  void _onJoinEnterTap(Sesh sesh, UserInfo currentUserInfo) async {
    bool checklistItemsLeft = widget.checklist.getFalseCount() > 0;
    if (checklistItemsLeft) {
      AppMethods.showToast(context, message: AppLanguage.checklistIncomplete);
      return;
    }
    bool userIsParticipantInSesh = sesh.participantIds.contains(userModel.userId);
    if (userIsParticipantInSesh) {
      enterButtonOnTap(context,
          currentPosition: widget.currentPosition,
          currentUserInfo: currentUserInfo,
          database: database,
          sesh: sesh,
          reloadPage: widget.reloadPage);
    } else {
      if (widget.currentPosition == null) return;
      joinButtonOnTap(context,
          currentUserInfo: currentUserInfo,
          userModel: userModel,
          currentPosition: widget.currentPosition!,
          showSeshBeVigilantWarning: showSeshBeVigilantWarning,
          database: database,
          sesh: sesh,
          reloadPage: widget.reloadPage);
    }
  }
}
