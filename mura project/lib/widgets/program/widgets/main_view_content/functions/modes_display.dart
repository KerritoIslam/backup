
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/sesh_program.dart';

String getModesString(Program program) {
  List<String> modeList = [];
  if (program.isGroup != null && program.isGroup!) modeList.add(AppLanguage.group);
  if (program.isGroup != null && !program.isGroup!) modeList.add(AppLanguage.personal);
  if (program.inPerson) modeList.add(AppLanguage.inPerson);
  if (program.isVirtual) modeList.add(AppLanguage.virtual);
  if (program.inGym) modeList.add(AppLanguage.inGym);
  if (program.inPool) modeList.add(AppLanguage.inPool);
  if (program.inStudio) modeList.add(AppLanguage.inStudio);
  if (program.isOutdoors) modeList.add(AppLanguage.isOutdoors);
  if (program.isOnField) modeList.add(AppLanguage.isOnField);
  if (program.isIndoors) modeList.add(AppLanguage.isIndoors);
  if (program.homeVisit) modeList.add(AppLanguage.homeVisit);
  if (program.onCourt) modeList.add(AppLanguage.onCourt);

  return modeList.join(", ");
}