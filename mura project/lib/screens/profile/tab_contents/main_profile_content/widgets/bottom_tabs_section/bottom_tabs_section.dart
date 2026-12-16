import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/profile_restriction.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/tab_contents/main_profile_content/widgets/bottom_tabs_section/top_row_tabs/top_row_tabs.dart';
import 'package:mura/widgets/goal/goal_list.dart';

import 'main_tab_bar_view/tab_bar_view.dart';

class BottomTabsSection extends StatefulWidget {
  const BottomTabsSection(
      {super.key,
      required this.profileBelongsToUser,
      required this.userType,
      required this.userInfo,
      required this.upcomingTabController,
      required this.goalTabController,
      required this.scrollController,
      this.initialIndex,
      required this.calenderNotifier});

  final bool profileBelongsToUser;
  final UserType? userType;
  final UserInfo userInfo;
  final ValueNotifier<CalenderNotifierObject> calenderNotifier;
  final TabController upcomingTabController;
  final TabController goalTabController;
  final int? initialIndex;
  final ScrollController scrollController;

  @override
  State<BottomTabsSection> createState() => _BottomTabsSectionState();
}

class _BottomTabsSectionState extends State<BottomTabsSection> with TickerProviderStateMixin {
  late TabController _controller;
  final GlobalKey<GoalListState> goalKey = GlobalKey(debugLabel: "goal_list");

  @override
  void initState() {
   _controller = TabController(
        length: widget.profileBelongsToUser ? 4 : 3,
        vsync: this,
        initialIndex:
            widget.initialIndex ?? (widget.profileBelongsToUser ? 0 : 2));
    _controller.addListener(() => setState(() {}));
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String? initialSelection;
    if (widget.profileBelongsToUser) {
      initialSelection = AppLanguage.goals;
    } else {
      switch (widget.initialIndex) {
        case 0:
          initialSelection = AppLanguage.goals;
          break;
        case 1:
          initialSelection = AppLanguage.upcoming;
          break;
        case 2:
          initialSelection = AppLanguage.pad;
          break;
      }
    }
    return Column(
      children: [
        TopRowTabs(
            userType: widget.userType!,
            userInfo: widget.userInfo,
            initialSelection: initialSelection,
            profileBelongsToUser: widget.profileBelongsToUser,
            goalKey: goalKey,
            scrollController: widget.scrollController,
            controller: _controller),
        MainTabBarView(
            userType: widget.userType,
            userInfo: widget.userInfo,
            calenderNotifier: widget.calenderNotifier,
            upcomingTabController: widget.upcomingTabController,
            goalKey: goalKey,
            goalTabController: widget.goalTabController,
            profileBelongsToUser: widget.profileBelongsToUser,
            scrollController: widget.scrollController,
            topTabsController: _controller)
      ],
    );
  }
}