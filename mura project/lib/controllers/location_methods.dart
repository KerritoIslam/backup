import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mura/models/location_model.dart';

class LocationMethods {
  static Future<Position?> currentPosition(context) async {
    try {
      bool serviceEnabled;
      LocationPermission permission;
      
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;
      
      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return null;
      }
      
      if (permission == LocationPermission.deniedForever) {
        debugPrint('Location Permission Denied');
        return null;
      }
      
      final LocationModel locationModel = LocationModel.of(context);
      
      return locationModel.currentPosition ?? await Geolocator.getCurrentPosition(
          forceAndroidLocationManager: true, desiredAccuracy: LocationAccuracy.low);
    } catch (e) {
      // pass
    }
    return null;
  }

  static Stream<Position?> locationStream() {
    return Geolocator.getPositionStream(
        locationSettings: LocationSettings(accuracy: LocationAccuracy.low));
  }
}
