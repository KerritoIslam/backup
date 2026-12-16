import 'package:geolocator/geolocator.dart';
import 'package:mura/objects/user_info.dart';

bool isPresent({required UserInfo member, required dynamic seshProgram})  {
  if (member.basedInPosition != null && seshProgram!.location != null) {
    double distance = Geolocator.distanceBetween(
        seshProgram!.location.latitude,
        seshProgram!.location.longitude,
        member.basedInPosition!.latitude,
        member.basedInPosition!.longitude);
    return distance <= 10 &&
        !seshProgram.isVirtual;
  } else {
    return false;
  }
}
