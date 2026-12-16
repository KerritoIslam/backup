import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';

List<String> highlightsList(Program program, UserInfo user) {
  List<String> focus = program.focus;
  List<String> pluses = program.pluses;
  List<String> highlights = [];
  

  // if (user.firstExperiencesUsed == null || !user.firstExperiencesUsed!.contains(program.id))
  if (program.userHasAvailableFirstExperience(user.userId)) highlights.add(AppLanguage.firstExperience);

  if (focus.length > 5) {
    highlights.addAll(focus.sublist(0, 5));
  } else {
    highlights.addAll(focus);
  }

  highlights.addAll(pluses);

  return highlights;
}