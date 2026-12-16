import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/video_study_content.dart';
import 'package:mura/widgets/database_widget.dart';

class ProgramStudy extends StatelessWidget {
  const ProgramStudy({
    super.key,
    required this.programStudyIds,
    required this.program,
    required this.programAuthorId,
    required this.onDeleteRemoveStudy,
  });

  final List<String> programStudyIds;
  final Program program;
  final String programAuthorId;
  final Function(String) onDeleteRemoveStudy;

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);
    return DatabaseWidget(
        databaseCall: database.getUserInfoStream(userId: userModel.userId),
        pageGenerator: (rawData) => VideoStudyContent(
              videoStudyType: ProfileVideoStudyType.study,
              isProgram: true,
              programVideoStudyIds: programStudyIds,
              program: program,
              userInfo: UserInfo.fromMap(rawData),
              programAuthorId: programAuthorId,
              onDeleteRemoveVideoStudy: onDeleteRemoveStudy),
        downloadMethod: DownloadMethod.stream);
  }
}
