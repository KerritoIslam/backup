import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:mura/controllers/app_preferences.dart';
import 'package:mura/extensions/num.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/objects/unit.dart';
import 'package:scoped_model/scoped_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:intl/intl.dart';

class TrackModel extends Model{

  static TrackModel of(BuildContext context, {bool listen = true}) => ScopedModel.of<TrackModel>(context, rebuildOnChange: listen);

  Timer? _timer;
  List<String> _trackInfoOrder = [];
  bool _locationError = false;
  bool _locationGo = false;
  ActionStep? _selectedStep;
  // BitmapDescriptor? _navBitmap;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  Uint8List? _routeSnapshot;
  File? _bcastImage;
  TravelMode _travelMode = TravelMode.driving;
  String _arrivalTimeUnit = "";
  List<String> _travelTimeUnit = [];
  List<LatLng> _routePoints = [];
  Duration _durationTravelTime = const Duration(minutes: 0);
  Duration _travelTimeWalk = const Duration(minutes: 0);
  Duration _travelTimeBicycle = const Duration(minutes: 0);
  Duration _travelTimeCar = const Duration(minutes: 0);
  double _distance = 0;
  double _crossedDistance = 0;
  Duration _timeElapsed = const Duration(seconds: 0);
  double _speed = 0;
  double _elevation = 0;
  int _pace = 0;
  double _calories = 0;
  int _heartRate = 0;
  bool _metric = true;
  double _metIntensity = 0;
  double _userWeight = AppConstants.defaultUserWeightKg;
  int _userAge = 18; //default user age
  Unit _userWeightUnit = Unit(unit: UnitType.kg);

  DateTime? _calendarSelectedStepDate;
  bool get locationError => _locationError;
  List<LatLng> get routePoints => _routePoints;
  bool get locationGo => _locationGo;
  int get userAge => _userAge;
  double get metIntensity => _metIntensity;
  ActionStep? get selectedStep => _selectedStep;
  Set<Marker> get markers => _markers;
  Set<Polyline> get polylines => _polylines;
  Uint8List? get routeSnapshot => _routeSnapshot;
  File? get bcastImage => _bcastImage;
  TravelMode get travelMode => _travelMode;
  String get distanceMetricAsString => _distance.toFormatString();
  String get distanceImperialAsString =>
      UnitConversions.conversion(UnitType.km, UnitType.mi, _distance).toFormatString();
  String get crossedDistanceMetricAsString => _crossedDistance.toFormatString();
  String get crossedDistanceImperialAsString =>
      UnitConversions.conversion(UnitType.km, UnitType.mi, _crossedDistance).toFormatString();
  double get distance => _distance;
  double get crossedDistance =>_crossedDistance;
  String get speedMetricAsString => _speed.toFormatString();
  String get speedImperialAsString =>
      UnitConversions.conversion(UnitType.km, UnitType.mi, _speed).toFormatString();
  double get speed => _speed;
  String get elevationMetricAsString =>_elevation.toFormatString();
  String get elevationImperialAsString =>
      UnitConversions.conversion(UnitType.km, UnitType.mi, _elevation).toFormatString();
  double get elevation => _elevation;
  String get paceAsString => _pace.toFormatString(100000);
  int get pace => _pace;
  String get caloriesAsString => _calories.floor().toFormatString(10000);
  double get calories => _calories;
  String get heartRateAsString => _heartRate.toFormatString();
  int get heartRate => _heartRate;
  bool get metric => _metric;
  List<String> get trackInfoOrder => _trackInfoOrder;
  Duration get timeElapsed => _timeElapsed;
  Unit get userWeightUnit => _userWeightUnit;
  double get userWeightInKg => _userWeightUnit.equals(UnitType.kg)
      ? _userWeight
      : UnitConversions.conversion(UnitType.lb, UnitType.kg, _userWeight);
  List<String> get travelTimeUnit => _travelTimeUnit;
  String get arrivalTimeUnit => _arrivalTimeUnit;
  DateTime? get calendarSelectedStepDate => _calendarSelectedStepDate;
  Duration get travelTimeWalk => _travelTimeWalk;
  Duration get durationTravelTime => _durationTravelTime;

  static String timeElapsedAsString(Duration time) {
    String duration = time.toString();
    return duration.substring(0, duration.indexOf('.'));
  }

  set markers(Set<Marker> markers){
    _markers = markers;
    notifyListeners();
  }

  set travelTimeWalk(Duration time) {
    _travelTimeWalk = time;
    notifyListeners();
  }

  set durationTravelTime(Duration time) {
    _durationTravelTime = time;
    notifyListeners();
  }

  set locationError(bool value){
    _locationError = value;
    notifyListeners();
  }
  set routePoints(List<LatLng> value){
    _routePoints = value;
    notifyListeners();
  }

  set locationGo(bool value){
    _locationGo = value;
    notifyListeners();
  }

  set travelTimeBicycle(Duration time) {
    _travelTimeBicycle = time;
    notifyListeners();
  }

  set travelTimeUnit(List<String> value){
    _travelTimeUnit = value;
    notifyListeners();
  }

  set arrivalTimeUnit(String value){
    _arrivalTimeUnit = value;
    notifyListeners();
  }

  set travelTimeCar(Duration time) {
    _travelTimeCar = time;
    notifyListeners();
  }
  
  set travelMode(TravelMode mode) {
    _travelMode = mode;
    notifyListeners();
  }
  
  startTimer() {
    _timer = Timer.periodic(
      const Duration(seconds: 1), 
      (Timer timer) {
        _timeElapsed += const Duration(seconds: 1);
        _calories = calcCaloriesBurned;
        notifyListeners();
      }
    );
  }

  stopTimer() {
    if (_timer != null && _timer!.isActive) {
      _timer?.cancel();
    }
  }

  double get calcCaloriesBurned {
    double kcal = (_timeElapsed.inSeconds / 60) * ((_metIntensity * 3.5 * userWeightInKg) / 200);
    return kcal * 4.184; // Convert kcal to kJ
  }
  
String get arrivalTime {
  Duration travelTime;
  switch (_travelMode) {
    case TravelMode.walking:
      travelTime = _travelTimeWalk;
      break;
    case TravelMode.bicycling:
      travelTime = _travelTimeBicycle;
      break;
    case TravelMode.driving:
      travelTime = _travelTimeCar;
      break;
    default:
      travelTime = _travelTimeWalk;
      break;
  }
  DateTime arrivalTime = DateTime.now().add(travelTime);
  String formattedTime = DateFormat('hh:mm').format(arrivalTime);
  arrivalTimeUnit = DateFormat('a').format(arrivalTime).toLowerCase();
  return formattedTime;
}

  String get travelTime {
    switch (_travelMode) {
      case TravelMode.walking:
        _durationTravelTime = _travelTimeWalk;
        break;
      case TravelMode.bicycling:
        _durationTravelTime = _travelTimeBicycle;
        break;
      case TravelMode.driving:
        _durationTravelTime = _travelTimeCar;
        break;
      default:
        _durationTravelTime = _travelTimeWalk;
        break;
    }
    if (_durationTravelTime.inMinutes < 60) {
      travelTimeUnit = ["min"];
      return '${_durationTravelTime.inMinutes}';
    } else if (_durationTravelTime.inHours < 24) {
      int hours = _durationTravelTime.inHours;
      int minutes = _durationTravelTime.inMinutes % 60;
      travelTimeUnit = ["hr ","min"];
      return '$hours hr $minutes min';
    } else if (_durationTravelTime.inDays < 7) {
      travelTimeUnit = ["dy"];
      return '${_durationTravelTime.inDays}';
    } else if (_durationTravelTime.inDays < 28) {
      travelTimeUnit = ["wk"];
      return '${_durationTravelTime.inDays ~/ 7}';
    } else {
      travelTimeUnit = ["mo"];
      return '${_durationTravelTime.inDays ~/ 30} mo';
    }
  }
  set trackInfoOrder(List<String> value) {
    _trackInfoOrder = value;
    notifyListeners();
  }
  set selectedStep(ActionStep? value) {
    _selectedStep = value;
    notifyListeners();
  }

  updatePosition(LatLng position,LatLng dest,{
    double heading = 0.0,
    bool isTraveling = false,
  }) async {
   if (isTraveling) {
       BitmapDescriptor.asset(
            ImageConfiguration(size: const Size.square(60.0)), Assets.destinationMarker)
        .then((onValue) async {
        _markers = {
          Marker(
            markerId: MarkerId("Destination"),
            position: dest,
            draggable: false,
            infoWindow: InfoWindow(title: "Destination"),
            icon: onValue,
          ),
          // Marker(
          //     markerId: MarkerId("My Position"),
          //     position: position,
          //     draggable: false,
          //     zIndex: 1,
          //     infoWindow: InfoWindow(
          //       title: "My Position",
          //     ),
          //     icon: _navBitmap ??= await BitmapDescriptor.fromAssetImage(
          //       ImageConfiguration(size: const Size.square(24.0)),
          //       Assets.navigationArrow,
          //     ),
          //     rotation: heading,
          //   )
        };
      });
    }
    notifyListeners();
  }

  void setRoute(List<LatLng> lines) {
    if (lines.isEmpty) {
      _polylines = {};
      notifyListeners();
      return;
    }
    final polyline = Polyline(
      width: 5,
      polylineId: const PolylineId('route'),
      color: AppColors.mainAccent,
      points: lines,
    );
    _polylines = {polyline};
    notifyListeners();
  }

  set routeSnapshot(Uint8List? value) {
    _routeSnapshot = value;
    notifyListeners();
  }
  set bcastImage(File? value) {
    _bcastImage = value;
    notifyListeners();
  }
  set crossedDistance(double value) {
    _crossedDistance = value;
    notifyListeners();
  }
  set distance(double value) {
    _distance = value;
    notifyListeners();
  }
  set speed(double value) {
    _speed = value;
    notifyListeners();
  }
  set elevation(double value) {
    _elevation = value;
    notifyListeners();
  }
  set pace(int value) {
    _pace = value;
    notifyListeners();
  }
  set calories(double value) {
    _calories = value;
    notifyListeners();
  }
  set heartRate(int value) {
    _heartRate = value;
    notifyListeners();
  }
  set metIntensity(double value) {
    _metIntensity = value;
    notifyListeners();
  }
  set userWeight(double value) {
    _userWeight = value;
    notifyListeners();
  }
  set userAge(int value) {
    _userAge = value;
    notifyListeners();
  }
  set userWeightUnit(Unit value) {
    _userWeightUnit = value;
    notifyListeners();
  }
  set metric(bool value) {
    _metric = value;
    AppPreferences.setTrackScreenUnits(value);
    notifyListeners();
  }

  set calendarSelectedStepDate(DateTime? value) {
    _calendarSelectedStepDate = value;
    notifyListeners();
  }
  
  clearTrack({bool clearRoute = false}) {
    _markers = {};
    if (clearRoute) _polylines = {};
    _distance = 0;
    _crossedDistance = 0;
    _timeElapsed = const Duration(seconds: 0);
    _speed = 0;
    _elevation = 0;
    _pace = 0;
    _calories = 0;
    _heartRate = 0;
    _metric = true;
    if (_timer != null && _timer!.isActive) {
      stopTimer();
    }
  }
}