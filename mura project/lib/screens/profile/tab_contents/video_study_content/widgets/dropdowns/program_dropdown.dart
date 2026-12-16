import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/video_study_content.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/dropdowns/widgets/dropdown_template.dart';

class ProfileVideoProgramDropdown extends StatelessWidget {
  const ProfileVideoProgramDropdown({
    super.key,
    required this.userInfo,
    required this.videoStudy,
    required this.onChanged,
    required this.programs,
    required this.selectedProgramIds
  });

  final UserInfo? userInfo;
  final VideoStudy videoStudy;
  final Function(VideoStudy, List<String>) onChanged;
  final List<Program> programs;
  final List<String> selectedProgramIds;
  @override
  Widget build(BuildContext context) {
        return ProfileVideoStudyUploadDropdownTemplate(
          newStudyVideo: true,
          hint: videoStudy is Video ? AppLanguage.viewableBy : AppLanguage.readableBy,
          listItems: programs,
          isPrograms: true,
          videoStudy: videoStudy,
          selectedProgramIds: selectedProgramIds,
          userInfo: userInfo,
          onProgramsChanged: (bool isPublic, bool isPrivate, List<String> selectedProgramIds) {
            VideoStudy updatedVideoStudy = videoStudy;
            updatedVideoStudy.isPublic = isPublic;
            updatedVideoStudy.isPrivate = isPrivate;
            onChanged(updatedVideoStudy, selectedProgramIds);
          },
          profileVideoStudyType: ProfileVideoStudyType.video,
        );
    //   }
    // );
  }
}