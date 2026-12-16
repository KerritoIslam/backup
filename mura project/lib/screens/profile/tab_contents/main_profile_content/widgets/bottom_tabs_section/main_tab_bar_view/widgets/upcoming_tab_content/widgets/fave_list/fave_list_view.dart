import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/fave.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/tab_contents/main_profile_content/widgets/bottom_tabs_section/main_tab_bar_view/widgets/upcoming_tab_content/widgets/delete_private_upcoming_faved.dart';
import 'package:mura/widgets/program/program_view.dart';
import 'package:mura/widgets/sesh/sesh_view.dart';

import 'study_video_view.dart';

class FaveListView extends StatelessWidget {
  const FaveListView({
    super.key,
    required this.fave,
    required this.userInfo,
  });
  
  final Fave fave;
  final UserInfo userInfo;

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);
    switch (fave.type) {
      case FaveType.sesh:
        if (fave.sesh != null) {
          return SeshView(
            onTagClick: (value) => {},
            sesh: fave.sesh!,
            isFaved: true,
            profileView: true,
            checklist: userInfo.checklist!,
          );
        } else {
          return DeletedPrivateUpcomingFaved(
            faveId: fave.sesh?.id ?? fave.id, 
            database: database,
            object: AppConstants.sesh);
        }
      case FaveType.program:
        if (fave.program != null) {
          return ProgramView(
            program: fave.program!,
            userInfo: userInfo,
            profileView: true,
            isFave: true,
            checklist: userInfo.checklist!,
          );
        } else {
          return DeletedPrivateUpcomingFaved(
            faveId: fave.program?.id ?? fave.id, 
            database: database,
            object: AppConstants.program);
        }
      case FaveType.study:
        if (fave.study != null) {
          return _studyVideoView(userModel, true);
        } else {
          return DeletedPrivateUpcomingFaved(
            faveId: fave.study?.id ?? fave.id, 
            database: database,
            object: AppConstants.study);
        }
      case FaveType.video:
        if (fave.video != null) {
          return _studyVideoView(userModel, false);
        } else {
          return DeletedPrivateUpcomingFaved(
            faveId: fave.video?.id ?? fave.id, 
            database: database,
            object: AppConstants.video);
        }
    }
  }

  Widget _studyVideoView(UserModel userModel, bool isStudy) => StudyVideoView(
        studyVideo: isStudy ? fave.study! : fave.video!,
        isStudy: isStudy,
        currentUsersInfo: userInfo);
}
