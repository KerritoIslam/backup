import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/profile_restriction.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/goal/goal_list.dart';
import 'package:mura/widgets/program/program_view.dart';
import 'package:mura/widgets/text_display.dart';
import 'widgets/goals_tab_content/goals_tab_content.dart';
import 'widgets/pad_tab_content/pad_tab_content.dart';
import 'widgets/upcoming_tab_content/upcoming_tab_content.dart';

class MainTabBarView extends StatelessWidget {
  const MainTabBarView({
    super.key,
    required this.userType,
    required this.upcomingTabController,
    required this.userInfo,
    required this.goalKey,
    required this.goalTabController,
    required this.profileBelongsToUser,
    required this.scrollController,
    required this.topTabsController,
    required this.calenderNotifier,
  });

  final UserType? userType;
  final UserInfo userInfo;

  final ValueNotifier<CalenderNotifierObject> calenderNotifier;
  final TabController upcomingTabController;
  final GlobalKey<GoalListState> goalKey;
  final bool profileBelongsToUser;
  final TabController goalTabController;
  final ScrollController scrollController;
  final TabController topTabsController;

  @override
  Widget build(BuildContext context) {
    bool isMura = userType == UserType.mura;
    return Expanded(
      child: TabBarView(
        controller: topTabsController,
        children: <Widget>[
          if (isMura) _programSeshView,
          if (!isMura)
            GoalsTabContent(
              userType: userType,
              goalKey: goalKey,
              userInfo: userInfo,
              profileBelongsToUser: profileBelongsToUser,
              goalTabController: goalTabController,
              scrollController: scrollController, calenderNotifier: calenderNotifier,
            ),
          UpcomingTabContent(
            userType: userType,
            userInfo: userInfo,
            upcomingTabController: upcomingTabController,
            scrollController: scrollController,
          ),
          if (profileBelongsToUser)
            PadTabContent(),
          SizedBox.expand()
    ]));
  }

  Widget get _programSeshView {
    Database database = Database(userId: userInfo.userId);

    return Expanded(
      child: DatabaseWidget(
          databaseCall: database.getUsersProgramsStream(),
          isDownloadingCollection: true,
          pageGenerator: (rawData) {
            List programsList = rawData[AppConstants.content];
            return ListView.builder(
              itemCount: programsList.isEmpty ? 1 : programsList.length,
              itemBuilder: (context, index) {
                return programsList.isEmpty
                    ? SizedBox(
                        height: MediaQuery.of(context).size.height * 0.25,
                        child: Center(
                            child: TextDisplay(
                          text: userInfo.userId == userInfo.userId
                              ? AppLanguage.youHaventCreatedAProgram
                              : AppLanguage.noProgramPublished,
                          fontSize: FontSize.xlarge,
                          fontWeight: FontWeight.bold,
                        )),
                      )
                    : ProgramView(
                        onTagClick: (value) {},
                        program: programsList[index],
                        userInfo: userInfo,
                        checklist: userInfo.checklist!,
                      );
              },
            );
          },
          downloadMethod: DownloadMethod.stream),
    );
  }
}
