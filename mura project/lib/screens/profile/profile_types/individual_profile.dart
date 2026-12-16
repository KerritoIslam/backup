import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/profile_restriction.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/tab_contents/main_profile_content/main_profile_content.dart';
import 'package:mura/widgets/pages.dart';

class IndividualProfile extends StatefulWidget {
  const IndividualProfile({
    super.key,
    required this.userInfo,
    required this.showBack,
    required this.profileBelongsToUser,
    required this.initialIndex,
  });
  final UserInfo userInfo;
  final bool? showBack;
  final bool profileBelongsToUser;
  final int? initialIndex;

  @override
  State<IndividualProfile> createState() => _IndividualProfileState();
}

class _IndividualProfileState extends State<IndividualProfile> {

  late final ScrollController _profileScrollController;
  late final ValueNotifier<CalenderNotifierObject> _calenderNotifier;

  @override
  void initState() {
    _profileScrollController = ScrollController();
    _calenderNotifier = ValueNotifier<CalenderNotifierObject>(CalenderNotifierObject(
      isCalender: false, scrollToTop: false, isCurrentMonth: false,
    ));
    super.initState();
  }

  @override
  void dispose() {
    _profileScrollController.dispose();
    _calenderNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BasePage(
      leftAction: (widget.showBack ?? widget.profileBelongsToUser) ? LeftAction.back : LeftAction.home,
      rightAction: RightAction.notifications,
      secondAction: SecondAction.pchat,
      hasDropdownShadow: false,
      onAppbarTap: () {
        if (_calenderNotifier.value.isCalender) {
          _calenderNotifier.value = CalenderNotifierObject(
            isCalender: true,
            scrollToTop: true,
            isCurrentMonth: false,
          );
        } else {
          _profileScrollController.animateTo(0.0, duration: AppConstants.animationDuration, curve: Curves.linear);
        }
      },
      padding: EdgeInsets.only(
        top: Dimensions.PAGE_PADDING,
        bottom: Dimensions.SLIM_MARGIN,
      ),
      showAppBar: true,
      child: MainProfileContent(
        userInfo: widget.userInfo,
        calenderNotifier: _calenderNotifier,
        initialIndex: widget.initialIndex,
        scrollController: _profileScrollController));
  }
}
