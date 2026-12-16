import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';

String getlocationString(Sesh sesh, UserInfo userInfo) {
  List<String> resultList = [];
  if (!sesh.isVirtual) {
    resultList.add(
        "${sesh.distanceString(inMiles: userInfo.basedInUS)}${userInfo.basedInUS ? 'mi' : 'km'}");
  }
  return resultList.join("; ");
}
