import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/video_study_content.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/main_screen_content/main_screen_content.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/main_screen_content/top_section/widgets/search_input.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/main_screen_content/top_section/widgets/sort_tags_row.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/main_screen_content/top_section/widgets/upload_button.dart';
import 'package:mura/widgets/space.dart';

class TopProfileVideoStudySearchUploadSection extends StatelessWidget {
  const TopProfileVideoStudySearchUploadSection({
    super.key,
    required this.profileVideoStudyType,
    required this.onSearchQueryChanged,
    required this.onVideoStudyUpload,
    required this.profileBelongsToUser,
    required this.selectedSortMode,
    required this.onTapSortTag,
    required this.userInfo,
    required this.isProgram,
    required this.layoutNotifier,
    required this.onTapLayoutIcon,
    this.allUserStudys,
    this.userFavedStudys,
    this.initialSearchQuery, 
  });

  final ProfileVideoStudyType profileVideoStudyType;
  final Function(String) onSearchQueryChanged;
  final Function(dynamic, bool) onVideoStudyUpload;
  final String? initialSearchQuery;
  final bool profileBelongsToUser;
  final ProfileVideoStudysSort selectedSortMode;
  final Function(ProfileVideoStudysSort) onTapSortTag;
  final UserInfo? userInfo;
  final bool isProgram;
  final ValueNotifier<ProfileVideoStudysLayout> layoutNotifier;
  final Function(ProfileVideoStudysLayout) onTapLayoutIcon;
  final List<StudyPost>? allUserStudys;
  final List<StudyPost>? userFavedStudys;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: Dimensions.SMALL_SPACE),
          child: AnimatedContainer(
            height: Dimensions.SEARCHBAR_HEIGHT,
            duration: Duration(milliseconds: 300),
            child: Row(
              children: [
                Expanded(
                  child: ProfileVideoStudySearchInput(
                    containerHeight: Dimensions.SEARCHBAR_HEIGHT,
                    initialSearchQuery: initialSearchQuery,
                    hintText: profileVideoStudyType == ProfileVideoStudyType.study
                        ? AppLanguage.searchStudy
                        : AppLanguage.searchVideo,
                    onChanged: onSearchQueryChanged,
                  ),
                ),
                if (profileBelongsToUser)
                  Padding(
                    padding: const EdgeInsets.only(left: 5),
                    child: ProfileVideoStudyUploadButton(
                      createIconSize: Dimensions.MEDIUM_SMALL_ICON_SIZE,
                      uploadIconSize: Dimensions.MEDIUM_ICON_SIZE,
                      profileBelongsToUser: profileBelongsToUser,
                      profileVideoStudyType: profileVideoStudyType,
                      onVideoStudyUpload: onVideoStudyUpload,
                      userInfo: userInfo,
                      allUserStudys: allUserStudys,
                      userFavedStudys: userFavedStudys,
                      isProgram: isProgram,
                    ),
                  ),
              ],
            ),
          ),
        ),
        Space(),
        AnimatedContainer(
          height: Dimensions.TABBAR_HEIGHT,
          duration: Duration(milliseconds: 300),
          child: ValueListenableBuilder<ProfileVideoStudysLayout>(
            valueListenable: layoutNotifier,
            builder: (context, selectedLayout, _) => ProfileVideoStudysSortTagsRow(
              profileVideoStudysType: profileVideoStudyType,
              selectedSortMode: selectedSortMode,
              onTap: onTapSortTag,
              isProgram: isProgram,
              onTapLayoutIcon: onTapLayoutIcon,
              selectedLayout: selectedLayout,
            ), 
          )
        ),
        Container(
          height: 1,
          width: MediaQuery.of(context).size.width,
          color: AppColors.white,
        ),
      ],
    );
  }
}
