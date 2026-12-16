import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mura/controllers/location_methods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/models/track_model.dart';
import 'package:mura/objects/unit.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';

class MapFunctions {
  // This function calculates the Target Heart Rate Range (THRR).
  // It takes three parameters:
  // - age: the age of the individual
  // - restingHR: the resting heart rate of the individual
  // - trainingIntensity: the desired training intensity (as a decimal)
  static double calculateTHRR(int age, double trainingIntensity) {
    // Calculate the maximum heart rate using the formula 220 - age
    double hRmax = 220 - age.toDouble();
    // Calculate the resting heart rate based on age
    double restingHR;
    if (age >= 3 && age <= 4) {
      restingHR = (80 + 120) / 2;
    } else if (age >= 5 && age <= 6) {
      restingHR = (75 + 115) / 2;
    } else if (age >= 7 && age <= 9) {
      restingHR = (70 + 110) / 2;
    } else {
      restingHR = (60 + 100) / 2;
    }
    // Calculate the Heart Rate Reserve (HRR) using the formula HRmax - restingHR
    double hRR = hRmax - restingHR;

    // Calculate the Target Heart Rate Range (THRR) using the formula (HRR * trainingIntensity) + restingHR
    // Transform training intensity into percentage
    double trainingIntensityPercentage;
    if (trainingIntensity == AppConstants.highIntensityMets) {
      trainingIntensityPercentage = 0.8; // 80%
    } else if (trainingIntensity == AppConstants.midIntensityMets) {
      trainingIntensityPercentage = 0.65; // 65%
    } else if (trainingIntensity == AppConstants.lowIntensityMets) {
      trainingIntensityPercentage = 0.45; // 45%
    } else {
      trainingIntensityPercentage = 0;
    }

    // Calculate the Target Heart Rate Range (THRR) using the formula (HRR * trainingIntensityPercentage) + restingHR
    double tHRR = (hRR * trainingIntensityPercentage) + restingHR;

    // Return the THRR
    return tHRR;
  }

  // Returns difference between 2 points in km
  static double calculateDistance(lat1, lon1, lat2, lon2) {
    var p = 0.017453292519943295;
    var a = 0.5 -
        cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a));
  }

  static double calculateTravelTime(lat1, lon1, lat2, lon2, double speed) {
    double distance = calculateDistance(lat1, lon1, lat2, lon2);
    return distance / speed;
  }

  static double calculateBearing(
      double lat1, double lon1, double lat2, double lon2) {
    // Convert degrees to radians
    lat1 = lat1 * pi / 180.0;
    lon1 = lon1 * pi / 180.0;
    lat2 = lat2 * pi / 180.0;
    lon2 = lon2 * pi / 180.0;

    // Calculate the bearing
    final y = sin(lon2 - lon1) * cos(lat2);
    final x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(lon2 - lon1);
    var bearing = atan2(y, x);

    // Convert the bearing from radians to degrees and normalize it to 0-360
    bearing = bearing * 180.0 / pi;
    bearing = (bearing + 360.0) % 360.0;

    return bearing;
  }

  static getPolyline(
      bool isSesh,
      GoogleMapController controller,
      BuildContext context,
      LatLng source,
      LatLng dest,
      TrackModel trackModel,
      TravelMode travelMode,
      {isInit = false}) async {
    try {
      PolylineResult result = await PolylinePoints(
        apiKey: AppConstants.googleAPIKey,
      ).getRouteBetweenCoordinates(
          request: PolylineRequest(
              origin: PointLatLng(source.latitude, source.longitude),
              destination: PointLatLng(dest.latitude, dest.longitude),
              mode: travelMode)
      );
      trackModel.locationGo = false;
      trackModel.locationError = false;
      List<LatLng> polylineCoordinates = result.points
          .map((PointLatLng point) => LatLng(point.latitude, point.longitude))
          .toList();
      trackModel.setRoute(polylineCoordinates);
      double totalDistance = 0;
      for (var i = 0; i < polylineCoordinates.length - 1; i++) {
        totalDistance += MapFunctions.calculateDistance(
            polylineCoordinates[i].latitude,
            polylineCoordinates[i].longitude,
            polylineCoordinates[i + 1].latitude,
            polylineCoordinates[i + 1].longitude);
      }
      trackModel.distance = totalDistance;
      trackModel.pace = trackModel.pace +
          UnitConversions.conversion(UnitType.km, UnitType.step, totalDistance)
              .round();
      // Calculate travel times
      double averageSpeedWalk = 5.0; // km/h
      double averageSpeedBicycle = 15.0; // km/h
      double averageSpeedCar = 60.0; // km/h

      double travelTimeWalk = calculateTravelTime(source.latitude,
          source.longitude, dest.latitude, dest.longitude, averageSpeedWalk);
      double travelTimeBicycle = calculateTravelTime(source.latitude,
          source.longitude, dest.latitude, dest.longitude, averageSpeedBicycle);
      double travelTimeCar = calculateTravelTime(source.latitude,
          source.longitude, dest.latitude, dest.longitude, averageSpeedCar);

      int travelTimeWalkTotalMinutes = (travelTimeWalk * 60).toInt();
      trackModel.travelTimeWalk = Duration(
          hours: travelTimeWalkTotalMinutes ~/ 60,
          minutes: travelTimeWalkTotalMinutes % 60);

      int travelTimeBicycleTotalMinutes = (travelTimeBicycle * 60).toInt();
      trackModel.travelTimeBicycle = Duration(
          hours: travelTimeBicycleTotalMinutes ~/ 60,
          minutes: travelTimeBicycleTotalMinutes % 60);

      int travelTimeCarTotalMinutes = (travelTimeCar * 60).toInt();
      trackModel.travelTimeCar = Duration(
          hours: travelTimeCarTotalMinutes ~/ 60,
          minutes: travelTimeCarTotalMinutes % 60);
      if (isInit) {
        if (trackModel.travelTimeWalk.inMinutes <= 10) {
          trackModel.travelMode = TravelMode.walking;
        } else if (trackModel.travelTimeWalk.inMinutes > 10 &&
            trackModel.travelTimeWalk.inMinutes <= 15) {
          trackModel.travelMode = TravelMode.bicycling;
        } else {
          trackModel.travelMode = TravelMode.driving;
        }
      }
    } catch (e) {
      // handle no route find error here
      String error = e.toString();
      if (error.trim() ==
              "Exception: Unable to get route: Response ---> ZERO_RESULTS" &&
          trackModel.locationGo) {
        LatLngBounds bounds = MapFunctions.refocusMapScreen([
          source,
          dest,
        ]);
        // zoom the map to view both source and destination
        controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 0));
        AppDialog.titleButtonDialog(
          context,
          title: AppLanguage.alert,
          message: AppLanguage.zeroRouteError(isSesh),
          buttonText: AppLanguage.close,
        );
      }
      // make locationError to prevent displaying it again untill go is pressed another time
      trackModel.locationError = true;
      trackModel.locationGo = false;
    }
  }

  static LatLngBounds refocusMapScreen(List<LatLng> list) {
    double? x0, x1, y0, y1;
    for (LatLng latLng in list) {
      if (x0 == null) {
        x0 = x1 = latLng.latitude;
        y0 = y1 = latLng.longitude;
      } else {
        if (latLng.latitude > x1!) x1 = latLng.latitude;
        if (latLng.latitude < x0) x0 = latLng.latitude;
        if (latLng.longitude > y1!) y1 = latLng.longitude;
        if (latLng.longitude < y0!) y0 = latLng.longitude;
      }
    }
    return LatLngBounds(
        northeast: LatLng(x1! + .001, y1! + .001),
        southwest: LatLng(x0! - .001, y0! - .001));
  }

  static CameraUpdate repositionMapCamera(Position position, double zoom,
      {double tilt = 0}) {
    return CameraUpdate.newCameraPosition(CameraPosition(
        bearing: position.heading,
        target: LatLng(position.latitude, position.longitude),
        tilt: tilt,
        zoom: zoom));
  }

  static void goToLocation(
      bool isSesh,
      BuildContext context,
      LatLng? initialPosition,
      LatLng? seshProgramLocation,
      TrackModel trackModel,
      int keyIndex,
      GoogleMapController controller,
      {required VoidCallback setState}) async {
    // Calculate the bearing from the initial position to the destination
    final bearing = calculateBearing(
      initialPosition!.latitude,
      initialPosition.longitude,
      seshProgramLocation!.latitude,
      seshProgramLocation.longitude,
    );
    BitmapDescriptor.asset(
      ImageConfiguration(size: const Size.square(60.0)),
      Assets.destinationMarker)
        .then((onValue) async {
      trackModel.markers = {
        Marker(
          markerId: MarkerId("Destination"),
          position: seshProgramLocation,
          draggable: false,
          infoWindow: InfoWindow(title: "Destination"),
          icon: onValue,
        ),
      };
    });

    MapFunctions.getPolyline(isSesh, controller, context, initialPosition,
        seshProgramLocation, trackModel, TravelMode.driving,
        isInit: true);
    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: initialPosition,
          zoom: 16.5,
          tilt: 45.0,
          bearing: bearing,
        ),
      ),
    );
    setState();
  }

  static void getCurrentLocation(
      {required VoidCallback cancelLocationSubscription,
      required Function(Position) updateLocation,
      required context}) async {
    Position? location = await LocationMethods.currentPosition(context);
    cancelLocationSubscription();
    if (location != null) {
      updateLocation(location);
    }
  }

  static void updateCircleAndPolyLine(
    bool isSesh,
    BuildContext context,
    bool hasArrivedAtLocation,
    bool began,
    TrackModel trackModel,
    Position newLocation,
    LatLng? lastPosition,
    LatLng? programRoute,
    String previousPage,
    LatLng initialLocation,
    GoogleMapController controller, {
    required VoidCallback cancelSubscription,
    required Function(LatLng) addNewPoint,
    required VoidCallback updateSeshProgram,
  }) async {
    if (hasArrivedAtLocation && !began) {
      trackModel.clearTrack();
      cancelSubscription();
      return;
    }

    LatLng latlng = LatLng(newLocation.latitude, newLocation.longitude);
    LatLng? programDest = programRoute == null
        ? null
        : LatLng(programRoute.latitude, programRoute.longitude);
    trackModel.crossedDistance = MapFunctions.calculateDistance(
        newLocation.latitude,
        newLocation.longitude,
        initialLocation.latitude,
        initialLocation.longitude);
    if (trackModel.selectedStep != null && lastPosition != latlng) {
      trackModel.routePoints.add(latlng);
      trackModel.setRoute(trackModel.routePoints);
    }
    if (trackModel.selectedStep == null && programDest != null) {
      await MapFunctions.getPolyline(isSesh, controller, context,
          initialLocation, programDest, trackModel, trackModel.travelMode);
    } else {
      trackModel.pace = UnitConversions.conversion(
              UnitType.km, UnitType.step, trackModel.crossedDistance)
          .round();
    }
    if (lastPosition != latlng || trackModel.polylines.isEmpty) {
      final bearing = calculateBearing(
        lastPosition!.latitude,
        lastPosition.longitude,
        latlng.latitude,
        latlng.longitude,
      );
      controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: latlng,
            zoom: 16.5,
            tilt: 45.0,
            bearing: bearing,
          ),
        ),
      );
    }
    if ((lastPosition != latlng || trackModel.markers.isEmpty) &&
        programDest != null) {
      await trackModel.updatePosition(latlng, programDest,
          isTraveling: true, heading: newLocation.heading);
    }
    trackModel.distance = MapFunctions.calculateDistance(
        newLocation.latitude,
        newLocation.longitude,
        programRoute != null ? programRoute.latitude : initialLocation.latitude,
        programRoute != null
            ? programRoute.longitude
            : initialLocation.longitude);
    addNewPoint(latlng);
    trackModel.speed = newLocation.speed;
    trackModel.elevation = newLocation.altitude;
    if (newLocation.speed > 10) {
      trackModel.metIntensity = AppConstants.highIntensityMets;
    } else if (newLocation.speed > 5) {
      trackModel.metIntensity = AppConstants.midIntensityMets;
    } else if (newLocation.speed > 0) {
      trackModel.metIntensity = AppConstants.lowIntensityMets;
    } else {
      trackModel.metIntensity = 0;
    }
    trackModel.heartRate =
        calculateTHRR(trackModel.userAge, trackModel.metIntensity).toInt();
    if (trackModel.speed != 0 && programRoute != null) {
      double travelTimeWalk = trackModel.speed / trackModel.distance;
      int hoursWalk = travelTimeWalk.floor();
      int minutesWalk = ((travelTimeWalk - hoursWalk) * 60).round();
      trackModel.travelTimeWalk =
          (Duration(hours: hoursWalk, minutes: minutesWalk));

      double travelTimeBicycle = trackModel.speed / trackModel.distance;
      int hoursBicycle = travelTimeBicycle.floor();
      int minutesBicycle = ((travelTimeBicycle - hoursBicycle) * 60).round();
      trackModel.travelTimeBicycle =
          (Duration(hours: hoursBicycle, minutes: minutesBicycle));

      double travelTimeCar = trackModel.speed / trackModel.distance;
      int hoursCar = travelTimeCar.floor();
      int minutesCar = ((travelTimeCar - hoursCar) * 60).round();
      trackModel.travelTimeCar =
          (Duration(hours: hoursCar, minutes: minutesCar));
    }
    if (AppConstants.seshProgram.contains(previousPage)) updateSeshProgram();
  }
}
