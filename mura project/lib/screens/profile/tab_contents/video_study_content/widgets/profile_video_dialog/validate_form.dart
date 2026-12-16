import 'package:mura/extensions/string.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/video_study.dart';

String? profileVideoValidate(Video video, List<String> selectedProgramIds) {
  if (video.sourceUrl.isEmpty) {
    return AppLanguage.mustAttachVideoError;
  } else if (video.title.isBlank) {
    return AppLanguage.titleError;
  } else if (video.description.isBlank) {
    return AppLanguage.descriptionError;
  } else if (video.folderIds!.isEmpty) {
    return AppLanguage.foldersError;
  } else if (selectedProgramIds.isEmpty && !video.isPrivate && !video.isPublic) {
    return AppLanguage.viewableByError;
  }
  return null;
}
