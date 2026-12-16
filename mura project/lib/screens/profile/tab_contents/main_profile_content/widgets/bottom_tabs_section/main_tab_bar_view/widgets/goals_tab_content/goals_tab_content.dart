import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/objects/profile_restriction.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/tab_contents/main_profile_content/widgets/bottom_tabs_section/main_tab_bar_view/widgets/goals_tab_content/widgets/calendar/calendar.dart';
import 'package:mura/screens/profile/tab_contents/main_profile_content/widgets/bottom_tabs_section/main_tab_bar_view/widgets/lower_tab_bar.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/goal/goal_list.dart';

import 'widgets/goal_list/goals_tab_member_list.dart';
import 'widgets/goal_list/members_list_w_drop.dart';

class GoalsTabContent extends StatelessWidget {
  const GoalsTabContent(
      {super.key,
      required this.userType,
      required this.userInfo,
      required this.goalKey,
      required this.profileBelongsToUser,
      required this.goalTabController,
      required this.scrollController, 
      required this.calenderNotifier});

  final UserType? userType;
  final UserInfo userInfo;
  final GlobalKey<GoalListState> goalKey;
  final bool profileBelongsToUser;
  final TabController goalTabController;
  final ScrollController scrollController;
  final ValueNotifier<CalenderNotifierObject> calenderNotifier;

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);
    bool viewerIsMotivator =
        userInfo.motivatorsList!.contains(userModel.userId);
    if (userType == UserType.business) {
      return Column(children: memberListWithDropdown(userType: userType));
    }
    return DatabaseWidget(
      databaseCall: database.getUserGoalsStream(userId: userInfo.userId),
      pageGenerator: (rawData) {
        List goals = rawData[AppConstants.goals] ?? [];
        List completedGoals = rawData[AppConstants.completedGoals] ?? [];
        List deletedGoals = rawData[AppConstants.deletedGoals] ?? [];

        Iterable<Goal> allGoals = goals.map((goal) => Goal.fromMap(goal as Map<String, dynamic>));
        Iterable<Goal> userGoals = allGoals.where((goal) => goal.programId == null);
        return FutureBuilder<List<Goal>>(
          future: _loadProgramGoals(allGoals, database),
          builder: (context, snapshot) {
            List<Goal> programGoals = snapshot.data ?? [];
            List<Goal> goalList = userGoals.followedBy(programGoals).toList();

            // Sort the goals by startDate in descending order
            goalList.sort((a, b) => b.startDate!.compareTo(a.startDate!));
            return Column(
              children: lowerTabBar(
                [
                  Tab(icon: Icon(Icons.list, size: Dimensions.MEDIUM_ICON_SIZE)),
                  Tab(icon: Icon(Icons.calendar_today_rounded, size: Dimensions.MEDIUM_ICON_SIZE)),
                  if (userType == UserType.family) Tab(text: AppLanguage.members),
                ],
                [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: Dimensions.XLARGE_MARGIN),
                    child: GoalList(
                      key: goalKey,
                      goals: goalList,
                      showPU: userType != UserType.mura,
                      scrollController: scrollController,
                      hasAccess: profileBelongsToUser || viewerIsMotivator,
                      profileView: true,
                      upsert: (int index, Goal? goal, bool isEdit) async {
                        if (goal != null) {
                          if (!isEdit) {
                            await database.uploadNewGoal(goal.toMap());
                          } else {
                            await database.updateGoal(goal.toMap());
                          }
                        }
                      },
                      userInfo: userInfo,
                    )),
                  Calendar(
                    calenderNotifier: calenderNotifier,
                    scrollController: scrollController,
                    userInfo: userInfo,
                    goalList: goalList,
                    completedGoalList: completedGoals.map((goal) => Goal.fromMap(goal as Map<String, dynamic>)).toList(),
                    deletedGoalList: deletedGoals.map((goal) => Goal.fromMap(goal as Map<String, dynamic>)).toList(),
                  ),
                  if (userType == UserType.family) GoalsTabMemberList(userType: userType),
                ],
                goalTabController,
                labelPadding: userType == UserType.family
                    ? Dimensions.XLARGE_MARGIN
                    : Dimensions.XXLARGE_MARGIN,
                isGoalsTab: true),
            );
          });
      },
      downloadMethod: DownloadMethod.stream);
  }

  Future<List<Goal>> _loadProgramGoals(Iterable<Goal> allGoals, Database database) async {
    List<Goal> programGoals = allGoals.where((goal) => goal.programId != null).toList();
    List<Goal> tempProgramGoals = [];
    for (Goal goal in programGoals) {
      await database.downloadProgram(goal.programId!).then((snapshot) {
        if (snapshot.data() != null) {
          Program goalProgram = Program.fromMap(snapshot.data() as Map<String, dynamic>);
          Goal programGoal = goalProgram.goal!;
          programGoal.programId = goal.programId!;
          programGoal.programJoinedDate = goal.programJoinedDate;
          // Change start date of goal and any action steps that already began
          if (programGoal.startDate != null && goal.programJoinedDate != null) {
            if (programGoal.startDate!.isBefore(goal.programJoinedDate!)) {
              programGoal.startDate = goal.programJoinedDate!;
            }
            for (ActionStep step in programGoal.steps ?? []) {
              if (step.startDate!.isBefore(goal.programJoinedDate!)) {
                step.startDate = goal.programJoinedDate!;
              }
            }
            tempProgramGoals.add(programGoal);
          }
        }
      });
    }
    return tempProgramGoals;
  }
}
