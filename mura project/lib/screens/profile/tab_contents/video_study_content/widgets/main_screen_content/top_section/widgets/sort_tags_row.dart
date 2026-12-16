import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/video_study_content.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/main_screen_content/main_screen_content.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/main_screen_content/top_section/widgets/sort_tag.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/main_screen_content/top_section/widgets/layout_icons.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/widgets/text_display.dart';

class ProfileVideoStudysSortTagsRow extends StatelessWidget {
  const ProfileVideoStudysSortTagsRow({
    super.key,
    required this.profileVideoStudysType,
    required this.selectedSortMode,
    required this.onTap,
    required this.isProgram,
    required this.selectedLayout,
    required this.onTapLayoutIcon,
  });

  final ProfileVideoStudyType profileVideoStudysType;
  final ProfileVideoStudysSort selectedSortMode;
  final Function(ProfileVideoStudysSort) onTap;
  final bool isProgram;
  final ProfileVideoStudysLayout selectedLayout;
  final Function(ProfileVideoStudysLayout) onTapLayoutIcon;

  @override
  Widget build(BuildContext context) {
    bool isVideo = profileVideoStudysType == ProfileVideoStudyType.video;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sp.Space(spacing: sp.Spacing.small),
        TextDisplay(
          text: "${AppLanguage.most}:",
          fontWeight: FontWeight.w800,
          fontSize: FontSize.normal,
          fontColor: FontColor.black,
        ),
        sp.Space(),
        Expanded(
          child: ListView(
            shrinkWrap: true,
            scrollDirection: Axis.horizontal,
            children: ProfileVideoStudysSort.values
              .map((sortMode) => _sortTag(sortMode, isVideo))
              .toList()
          ),
        ),
        if (isProgram)
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: ProfileVideoStudysLayoutIconButtons(
                selectedLayout: selectedLayout,
                onTapLayoutIcon: onTapLayoutIcon),
          ),
      ],
    );
  }

  Widget _sortTag(ProfileVideoStudysSort sortMode, bool isVideo) => Padding(
    padding: EdgeInsets.only(right: Dimensions.SLIM_NORMAL_MARGIN),
    child: ProfileVideoStudysSortTag(
          sortMode: sortMode,
          selectedSortMode: selectedSortMode,
          onTap: onTap,
          isVideo: isVideo),
  );
}