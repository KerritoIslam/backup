import 'dart:io';

import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/profile_restriction.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/tab_contents/main_profile_content/social_village_flag_row.dart';
import 'package:mura/screens/profile/tab_contents/main_profile_content/widgets/basedin_row.dart';

import '../../../../controllers/firebase/storage.dart';
import '../../../../widgets/space.dart';
import 'widgets/bottom_tabs_section/bottom_tabs_section.dart';
import 'widgets/name_row.dart';
import 'widgets/top_row/top_row.dart';

class MainProfileContent extends StatefulWidget {
  const MainProfileContent({
    super.key,
    required this.userInfo,
    required this.initialIndex,
    this.tabController,
    required this.scrollController,
    required this.calenderNotifier,
  });

  final UserInfo userInfo;
  final int? initialIndex;
  final ScrollController scrollController;
  final ValueNotifier<CalenderNotifierObject> calenderNotifier;
  final TabController? tabController;

  @override
  State<MainProfileContent> createState() => _MainProfileContentState();
}

class _MainProfileContentState extends State<MainProfileContent> with TickerProviderStateMixin {
  late TabController _goalTabController;
  late TabController _upcomingTabController;
  late UserType? userType;
  late UserType? familyType;
  late Database database;
  late UserModel userModel;
  double offset = 0;
  final double _snapHeight = 185;

  @override
  void initState() {
    userType = widget.userInfo.getUserType();
    familyType = widget.userInfo.getFamilyType();
    _goalTabController =
        TabController(length: userType != UserType.family ? 2 : 3, vsync: this);
    _upcomingTabController = TabController(
        length: userType != UserType.business ? 3 : 2, vsync: this);
    widget.scrollController.addListener(_scrollListner);
    widget.calenderNotifier.addListener(() {
      if (widget.calenderNotifier.value.canTopOpen) {
        offset = 0;
        widget.calenderNotifier.value.scrollToTop = false;
        widget.calenderNotifier.value.isCurrentMonth = false;
        setState(() {});
      }
    });
    if (userType == UserType.family) {
      userType = familyType;
    }
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    widget.scrollController.removeListener(_scrollListner);
    _goalTabController.dispose();
    _upcomingTabController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    bool profileBelongsToUser = userModel.userId == widget.userInfo.userId;
    return Stack(
        children: [
          Column(
            children: [
              Space(customHeight: Dimensions.NORMAL_SPACE_PLUS),
              AnimatedContainer(
                height: _snapHeight - offset,
                duration: Duration(milliseconds: 100),
                alignment: Alignment.bottomCenter,
                curve: Curves.linear,
                child: SingleChildScrollView(
                    physics: NeverScrollableScrollPhysics(),
                    child: Column(
                      children: [
                        TopRow(
                          avatar: widget.userInfo.avatar,
                          profileBelongsToUser: profileBelongsToUser,
                          uploadAvatar: _uploadAvatar,
                          userType: userType,
                          userInfo: widget.userInfo),
                        NameRow(
                          userType: userType,
                          userInfo: widget.userInfo,
                        ),
                        BasedInRow(userInfo: widget.userInfo, userType: userType),
                        Space(spacing: Spacing.xsmall),
                        SocialVillageFlagRow(
                          tabController: widget.tabController,
                          userInfo: widget.userInfo,
                          profileBelongsToUser: profileBelongsToUser),
                      ],
                    ))),
              Expanded(
                child: BottomTabsSection(
                    profileBelongsToUser: profileBelongsToUser,
                    userType: userType,
                    calenderNotifier: widget.calenderNotifier,
                    userInfo: widget.userInfo,
                    upcomingTabController: _upcomingTabController,
                    goalTabController: _goalTabController,
                    scrollController: widget.scrollController,
                    initialIndex: widget.initialIndex)),
          ]),
        ],
    );
  }

  _uploadAvatar(File? imageFile) async {
    if (imageFile != null) {
      final downloadUrl = await Storage.uploadUserAvatar(
          userId: widget.userInfo.userId, filename: imageFile.path);
      setState(() {
        widget.userInfo.avatar = downloadUrl ?? "";
      });
      if (downloadUrl != null) {
        database.updateUserAvatar(downloadUrl);
      }
    }
  }

  void _scrollListner() {
    if (mounted && widget.scrollController.offset <= _snapHeight) {
      setState(() {
        offset = widget.scrollController.offset;
      });
    }
    if (mounted && widget.scrollController.offset >= _snapHeight && offset < _snapHeight) {
      setState(() {
        offset = _snapHeight;
      });
    }
  }
}
