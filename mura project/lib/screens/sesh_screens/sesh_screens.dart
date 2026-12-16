import 'package:flutter/material.dart';
import 'package:geoflutterfire3/geoflutterfire3.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/pages.dart';
import 'package:geolocator/geolocator.dart';

import 'pages/sesh_chat.dart';
import 'pages/sesh_track.dart';

class SeshScreens extends StatefulWidget {
  const SeshScreens(
      {super.key,
      required this.sesh,
      required this.showPopUpOnEnter,
      this.lastOpened,
      this.currentPosition});

  final Position? currentPosition;
  final Sesh sesh;
  final DateTime? lastOpened;
  final Function()? showPopUpOnEnter;

  @override
  State<SeshScreens> createState() => _SeshScreensState();
}

class _SeshScreensState extends State<SeshScreens> {
  PageController pageController = PageController();
  bool loading = true;
  Position? _currentPosition;
  late Database database;
  late UserModel userModel;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.showPopUpOnEnter != null) widget.showPopUpOnEnter?.call();
      userModel = UserModel.of(context);
      database = Database(userId: userModel.userId);
      _getCurrentLocationAndUpdateMember();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if (!loading) {
      return PopScope(
        onPopInvoked: (didPop) async {
          if(widget.sesh.chatId !=null){
              await database.updateMemberInSeshProgramChat(
              chatId: widget.sesh.chatId!,
              updatedChatMember: {
                AppConstants.userId: userModel.userId,
                AppConstants.basedInPosition: null,
              },
              memberUserId: userModel.userId,
            );
          }
        },
        child: SeshSwipeablePage(
          pageController: pageController,
          showPageCircles: true,
          title: AppLanguage.sesh,
          rightAction: RightAction.none,
          secondAction: SecondAction.none,
          backgroundImage: Assets.sesh_program_chat_background,
          userId: userModel.userId,
          sesh: widget.sesh,
          pages: [
            if (widget.sesh.chatId != null)
              SeshChat(
                  chatId: widget.sesh.chatId!,
                  sesh: widget.sesh,
                  lastOpened: widget.lastOpened,
                  pageController: pageController),
            SeshTrack(
              sesh: widget.sesh,
              pageController: pageController,
            ),
          ],
        ),
      );
    } else {
      return LoadingIndicator(
        color: AppColors.mainAccent,
      );
    }
  }

  _getCurrentLocationAndUpdateMember() async {
    final geo = GeoFlutterFire();
    if (widget.currentPosition != null) {
      _currentPosition = widget.currentPosition!;
      await updateChatMember(geo);
      setState(() {
        loading = false;
      });
    } else {
      setState(() {
        loading = false;
      });
    }
  }

  Future<dynamic> updateChatMember(GeoFlutterFire geo) async {
    return await database.updateMemberInSeshProgramChat(
        chatId: widget.sesh.chatId!,
        updatedChatMember: {
          AppConstants.userId: userModel.userId,
          AppConstants.basedInPosition: geo
              .point(
                  latitude: _currentPosition!.latitude,
                  longitude: _currentPosition!.longitude)
              .data,
        },
        memberUserId: userModel.userId);
  }
}
