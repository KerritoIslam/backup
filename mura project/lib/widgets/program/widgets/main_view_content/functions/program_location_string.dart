import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';

String getlocationString(Program program, UserInfo userInfo) {
  List<String> resultList = [];
  if (program.homeVisit) resultList.add(AppLanguage.yours);
  if (program.isVirtual) resultList.add(userInfo.basedIn);
  if (!program.isOnlyVirtual) {
    resultList.add(
        "${program.distanceString(inMiles: userInfo.basedInUS)}${userInfo.basedInUS ? 'mi' : 'km'} away");
  }
  return resultList.join("; ");
}
