import 'package:mura/controllers/location_methods.dart';
import 'package:geolocator/geolocator.dart';

void initializePositions({
  required context,
  required Function(Position) setCurrentPosition
}) {
    LocationMethods.currentPosition(context).then((Position? value) {
      if(value != null){
        setCurrentPosition(value);
      }
    });
  }