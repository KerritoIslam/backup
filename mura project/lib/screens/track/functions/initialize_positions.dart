import 'package:mura/controllers/location_methods.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mura/objects/sesh_program.dart';

void initializePositions({
  required context,
  required bool previousPageSesh,
  required bool previousPageProgram,
  required Sesh? sesh,
  required Program? program,
  required Function(LatLng) setSeshProgramLocation,
  required Function(Position) setCurrentPosition
}) {
    if (previousPageSesh) {
      if (sesh != null && sesh.location != null) {
        setSeshProgramLocation(LatLng(sesh.location!.latitude, sesh.location!.longitude));
      }
    }
    if (previousPageProgram) {
      if (program != null && program.location != null) {
        setSeshProgramLocation(LatLng(program.location!.latitude, program.location!.longitude));
      }
    }
    LocationMethods.currentPosition(context).then((Position? value) {
      if(value != null){
        setCurrentPosition(value);
      }
    });
  }