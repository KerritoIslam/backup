import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/video_study_content.dart';
import 'package:mura/widgets/database_widget.dart';

class ProgramVideos extends StatelessWidget {
  const ProgramVideos({
    super.key,
    required this.programVideoIds,
    required this.program,
    required this.programAuthorId,
    required this.onDeleteRemoveVideo,
    required this.onAddVideo,
  });

  final List<String> programVideoIds;
  final Program program;
  final String programAuthorId;
  final Function(String) onDeleteRemoveVideo;
  final Function(String) onAddVideo;

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);
    return DatabaseWidget(
      databaseCall: database.getUserInfoStream(userId: userModel.userId),
      pageGenerator: (rawData) => VideoStudyContent(
        videoStudyType: ProfileVideoStudyType.video,
        isProgram: true,
        programVideoStudyIds: programVideoIds,
        userInfo: UserInfo.fromMap(rawData),
        program: program,
        programAuthorId: programAuthorId,
        onDeleteRemoveVideoStudy: onDeleteRemoveVideo,
        onAddVideoStudy: onAddVideo,
      ),
      downloadMethod: DownloadMethod.stream,
    );
  }
}
