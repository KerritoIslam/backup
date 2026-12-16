import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/video_study.dart';

bool isVideoStudyLockedForUser({
  required VideoStudy videoStudy,
  required UserModel userModel,
  required List<Program> programsList
}) {
  if (videoStudy.author == userModel.userId) {
    return false;
  } else {
    if (videoStudy.isPublic) {
      return false;
    } else if (videoStudy.isPrivate) {
      return true;
    } else {
      if (_isUserPermanentParticipantInAProgramWithTheVideoStudy(videoStudy, userModel, programsList)) {
        return false;
      }
      return true;
    }
  }
}

bool _isUserPermanentParticipantInAProgramWithTheVideoStudy(
  VideoStudy videoStudy, 
  UserModel userModel, 
  List<Program> programsList
) {
  List<Program> programsWithVideoStudy = programsList
    .where((program) => (videoStudy is Video ? program.linkedVideos : program.linkedStudys)
    .contains(videoStudy.id)).toList();
  return programsWithVideoStudy.any((program) =>
    program.isUserParticipantAndCompletedFE(userModel.userId)
  );
}

