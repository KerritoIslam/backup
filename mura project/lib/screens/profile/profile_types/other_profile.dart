import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/models/checklist_model.dart';
import 'package:mura/objects/profile_restriction.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/animated_bottom_tab_bar.dart';
import 'package:mura/screens/profile/tab_contents/main_profile_content/main_profile_content.dart';
import 'package:mura/screens/profile/tab_contents/dash_content/dash_content.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/video_study_content.dart';
import 'package:mura/widgets/pages.dart';

import '../../../controllers/firebase/user_authentication.dart';
import '../tab_contents/eval_content/eval_content.dart';

class OtherProfile extends StatefulWidget {
  const OtherProfile(
      {super.key,
      required this.userInfo,
      this.startPageIndex,
      this.initialIndex, 
      this.initialProgramId,
      this.initialSearchQuery,
      this.showback});
  final UserInfo userInfo;
  final int? startPageIndex;
  final String? initialSearchQuery;
  final int? initialIndex;
  final String? initialProgramId;
  final bool? showback;

  @override
  State<OtherProfile> createState() => _OtherProfileState();
}

class _OtherProfileState extends State<OtherProfile>
    with SingleTickerProviderStateMixin {
  late UserType userType;
  late UserModel userModel;
  late Database database;
  bool padTop = true;
  late final ScrollController _profileScrollController;
  late final ScrollController _dashScrollController;
  late final ScrollController _videoScrollController;
  late final ScrollController _studyScrollController;
  late final ScrollController _evalScrollController;
  late TabController _tabController;
  late final ValueNotifier<bool> _pressNotifier;
  late final ValueNotifier<CalenderNotifierObject> _calenderNotifier;

  handleTab(int tabIndex) {
    List unpaddedIndices =
        userType == UserType.expert ? [1, 2, 3, 4] : [1, 2, 3];
    if (!unpaddedIndices.contains(tabIndex) && !padTop) {
      setState(() {
        padTop = true;
      });
    } else if (unpaddedIndices.contains(tabIndex) && padTop) {
      setState(() {
        padTop = false;
      });
    }
  }

  @override
  void initState() {
    _profileScrollController = ScrollController();
    _dashScrollController = ScrollController();
    _videoScrollController = ScrollController();
    _studyScrollController = ScrollController();
    _evalScrollController = ScrollController();
    _pressNotifier = ValueNotifier<bool>(false);
    _calenderNotifier = ValueNotifier<CalenderNotifierObject>(CalenderNotifierObject(scrollToTop: false, isCalender: false, isCurrentMonth: false));
    userType = widget.userInfo.getUserType()!;
    _tabController = TabController(
        length: userType == UserType.expert ? 5 : 4,
        initialIndex: 0,
        vsync: this);
    super.initState();
  }

  @override
  void dispose() {
    _profileScrollController.dispose();
    _dashScrollController.dispose();
    _videoScrollController.dispose();
    _studyScrollController.dispose();
    _evalScrollController.dispose();
    _pressNotifier.dispose();
    _calenderNotifier.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    ChecklistModel checklistModel = ChecklistModel.of(context);

    bool profileBelongeToUser = widget.userInfo.userId == userModel.userId;
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        GestureDetector(
          onLongPressStart: (details) {
            _pressNotifier.value = true;
          },
          onLongPressEnd: (details) {
            _pressNotifier.value = false;
          },
          onVerticalDragStart: (details) {
            _pressNotifier.value = true;
          },
          onVerticalDragEnd: (details) {
            _pressNotifier.value = false;
          },
          child: TabbedPage(
            showTransparentMuraLogo: true,
            tabController: _tabController,
            showChecklist: !checklistModel.isChecklistComplete,
            initialTabIndex: _getInitialTabIndex,
            leftAction: (widget.showback ?? profileBelongeToUser) ? LeftAction.back : LeftAction.home,
            rightAction: RightAction.notifications,
            secondAction: SecondAction.pchat,
            tabHandler: handleTab,
            onAppbarTap: () => _scrollToTop(_getController),
            padding: EdgeInsets.only(bottom: Dimensions.SLIM_MARGIN),
            tabTitles: List.generate((userType == UserType.expert) ? 5 : 4,
                    (index) => Tab(height: 0, text: "")),
            tabHeight: 0,
            tabContent: [
              MainProfileContent(
                tabController: _tabController,
                userInfo: widget.userInfo,
                calenderNotifier: _calenderNotifier,
                scrollController: _profileScrollController,
                initialIndex: widget.initialIndex,
              ),
              if(userType != UserType.mura)
                DashContent(
                  userInfo: widget.userInfo,
                  scrollController: _dashScrollController,
                ),
              if (userType == UserType.expert || userType == UserType.business || userType == UserType.mura)
                _studyVideo(ProfileVideoStudyType.study, _studyScrollController),
              _studyVideo(ProfileVideoStudyType.video, _videoScrollController),
              if(userType != UserType.mura)
                EvalContent(userInfo: widget.userInfo, scrollController: _evalScrollController),
            ],
          ),
        ),
        AnimatedBottomTabBar(
          tabController: _tabController,
          pressNotifier: _pressNotifier,
          tabList: [
            Tab(text: AppLanguage.profile),
            Tab(text: AppLanguage.dash),
            if (userType == UserType.expert) Tab(text: AppLanguage.study),
            Tab(text: AppLanguage.video),
            Tab(text: AppLanguage.rt)
          ],
          scrollControllers: [
            _profileScrollController,
            _dashScrollController,
            if (userType == UserType.expert) _studyScrollController,
            _videoScrollController,
            _evalScrollController,
          ],
          onTap: (value) {
            WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
              switch (value) {
                case AppLanguage.profile:
                  if (_profileScrollController.hasClients) {
                    _scrollToTop(_profileScrollController);
                  }
                  break;
                case AppLanguage.dash:
                  if (_dashScrollController.hasClients) {
                    _scrollToTop(_dashScrollController);
                  }
                  break;
                case AppLanguage.video:
                  if (_videoScrollController.hasClients) {
                    _scrollToTop(_videoScrollController);
                  }
                  break;
                case AppLanguage.eval:
                  if (_evalScrollController.hasClients) {
                    _scrollToTop(_evalScrollController);
                  }
                  break;
                case AppLanguage.study:
                  if (_studyScrollController.hasClients) {
                    _scrollToTop(_studyScrollController);
                  }
                  break;
              }
            });
          },
        ),
      ],
    );
  }

  Widget _studyVideo(ProfileVideoStudyType type, ScrollController scrollController) => VideoStudyContent(
      scrollController: scrollController,
      videoStudyType: type,
      userInfo: widget.userInfo,
      initialSearchQuery: widget.initialSearchQuery,
      pressNotifier: _pressNotifier,
    );

  _scrollToTop(ScrollController controller) {
    if (_calenderNotifier.value.isCalender) {
      _calenderNotifier.value = CalenderNotifierObject(scrollToTop: true, isCalender: true, isCurrentMonth: false);
    } else {
      controller.animateTo(0.0, duration: AppConstants.animationDuration, curve: Curves.linear);
    }
  }

  int get _getInitialTabIndex {
    if (widget.startPageIndex != null) return widget.startPageIndex!;
    if (widget.userInfo.userId == userModel.userId) {
      return 0;
    } else if ([UserType.business, UserType.expert, UserType.trainer]
        .contains(userType)) {
      return 1;
    } else {
      return 0;
    }

  }
  ScrollController get _getController {
    switch (_tabController.index) {
      case 0:
        return _profileScrollController;
      case 1:
        return _dashScrollController;
      case 2:
        return _studyScrollController;
      case 3:
        return _videoScrollController;
      case 4:
        return _evalScrollController;
      default:
        return _profileScrollController;
    }
  }
}