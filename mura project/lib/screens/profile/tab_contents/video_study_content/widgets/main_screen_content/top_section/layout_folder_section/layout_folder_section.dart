import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/recent_read_view.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/video_study_content.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/main_screen_content/top_section/widgets/layout_icons.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/dropdowns/folder_dropdown.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/main_screen_content/main_screen_content.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class ProfileVideoStudysLayoutFolderSection extends StatelessWidget {
  const ProfileVideoStudysLayoutFolderSection(
      {super.key,
      required this.isProgram,
      required this.layoutNotifier,
      required this.onTapLayoutIcon,
      required this.userInfo,
      required this.onFilterFolderIdSelect,
      required this.onFilterFolderNonIdSelect,
      this.sortedByFolderName,
      required this.profileVideoStudyType,
      required this.recentlyViewedVideoStudys});

  final bool isProgram;
  final ValueNotifier<ProfileVideoStudysLayout> layoutNotifier;
  final Function(ProfileVideoStudysLayout) onTapLayoutIcon;
  final UserInfo? userInfo;
  final Function(String) onFilterFolderIdSelect;
  final Function(ProfileVideoStudyNonIdFolderFilter)? onFilterFolderNonIdSelect;
  final String? sortedByFolderName;
  final ProfileVideoStudyType profileVideoStudyType;
  final List<RecentReadView> recentlyViewedVideoStudys;

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.NORMAL_MARGIN,
        ),
        child: AnimatedContainer(
          height: Dimensions.SORT_TAG_HEIGHT,
          duration: Duration(milliseconds: 300),
          child: Row(
            children: [
              Expanded(
                child: Stack(
                  alignment: Alignment.centerRight,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: ProfileVideoStudyFolderDropdown(
                              userInfo: userInfo,
                              mainPageSort: true,
                              onFilterFolderIdSelect: onFilterFolderIdSelect,
                              onFilterFolderNonIdSelect: onFilterFolderNonIdSelect,
                              sortedByFolderName: sortedByFolderName,
                              profileVideoStudyType: profileVideoStudyType,
                              color: Colors.transparent,
                              borderColor: AppColors.mainAccent,
                              borderWidth: Dimensions.THICK_BORDER_WIDTH,
                              textColor: FontColor.black,
                              hintColor: FontColor.black,
                              borderRadius: Dimensions.SMALL_CARD_ROUNDING,
                              selectedItemColor: FontColor.black,
                              iconColor: Colors.black,
                              dropDownIcon: SizedBox.shrink(),
                              recentlyViewedVideoStudys: recentlyViewedVideoStudys),
                        ),
                      ],
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        border: Border.all(color: AppColors.mainAccent, width: Dimensions.THICK_BORDER_WIDTH),
                        borderRadius: BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING)
                      ),
                      child: Transform.rotate(
                        angle: pi/2,
                        child: Icon(Icons.play_arrow, color: AppColors.mainAccent)),
                    ),
                  ],
                ),
              ),
              Space(spacing: Spacing.large),
              if (!isProgram)
                ValueListenableBuilder<ProfileVideoStudysLayout>(
                  valueListenable: layoutNotifier,
                  builder: (context, selectedLayout, _) => ProfileVideoStudysLayoutIconButtons(
                    selectedLayout: selectedLayout, onTapLayoutIcon: onTapLayoutIcon),
                                )
            ],
          ),
        ));
  }
}
