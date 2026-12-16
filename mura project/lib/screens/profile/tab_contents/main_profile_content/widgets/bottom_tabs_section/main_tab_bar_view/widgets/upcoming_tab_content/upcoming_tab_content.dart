import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/user_info.dart';
import '../lower_tab_bar.dart';
import 'widgets/fave_list/fave_list.dart';
import 'widgets/sesh_program_list.dart';
import 'widgets/upcoming_tab_empty_faves.dart';
import 'widgets/upcoming_tab_empty_list.dart';

class UpcomingTabContent extends StatelessWidget {
  const UpcomingTabContent({
    super.key,
    required this.userType,
    required this.userInfo,
    required this.upcomingTabController,
    required this.scrollController, 
  });
  
  final UserType? userType;
  final UserInfo userInfo;
  final TabController upcomingTabController;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: lowerTabBar([
        Tab(text: AppLanguage.upcomingSesh),
        if (userType != UserType.business) Tab(text: AppLanguage.upcomingProgram),
        Tab(text: AppLanguage.faves)
      ],
      [
        _showSeshes(context),
        if (userType != UserType.business) _showPrograms(context),
        _showFaves
      ],
      upcomingTabController,
      isGoalsTab: false,
    ));
  }

  Widget _showSeshes(BuildContext context) {
    return (userInfo.seshes != null && userInfo.seshes!.isNotEmpty)
        ? UpcomingSeshProgramList(
        seshprogramIds: userInfo.seshes ?? [],
            isSesh: true,
            userInfo: userInfo,
            scrollController: scrollController)
        : UpcomingTabEmptyList(text: AppLanguage.noUpcomingSesh);
  }

  Widget _showPrograms(BuildContext context) {
    return (userInfo.programs != null && userInfo.programs!.isNotEmpty)
        ? UpcomingSeshProgramList(
            seshprogramIds: userInfo.programs ?? [],
            isSesh: false,
            userInfo: userInfo,
            scrollController: scrollController)
        : UpcomingTabEmptyList(text: AppLanguage.noUpcomingProgram);
  }

  Widget get _showFaves {
    return (userInfo.favesList != null && userInfo.favesList!.isNotEmpty)
        ? FaveList(
            userInfo: userInfo,
            scrollController: scrollController)
        : UpcomingTabEmptyFaves();
  }
}
