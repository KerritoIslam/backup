import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/tab_contents/main_profile_content/widgets/top_row/widgets/draggable_motivators_list/tabbed_user_list.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';

void showUserList(
  BuildContext context, {
  required String title,
  required UserInfo userInfo,
  required profileBelongsToUser,
  isDraggable = false,
  tabbed = false,
}) => SlidingPopUp.slidingPopUpBottom(
    context,
    height: title == AppLanguage.motivators ? SlidingPopUpHeight.half : SlidingPopUpHeight.almostFull,
    snapToPositions: true,
    child: TabbedUserListDialog(
      title: title,
      userInfo: userInfo,
      profileBelongsToUser: profileBelongsToUser),
  );