import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geoflutterfire3/geoflutterfire3.dart';

class Participant{
  Participant({
    required this.userId, 
    this.startedTracking = false, 
    this.time, 
    this.elevation, 
    this.distance,
    this.speed,
    this.heartRate,
    this.basedInPosition,
    this.pace,
    this.calories,
    this.isExpelled = false,
    this.isSpecialGuest = false,
    this.healthCardAddComments,
    this.healthCardWAICChecked = false,
    this.healthCardConversionRateChecked = false,
    //UserInfo properties (not saved on ChatMember object)
    this.firstName = "", 
    this.lastName = "", 
    this.selectedStepId,
    this.skyHealthCards
  });
  String userId;
  String? selectedStepId;
  bool startedTracking;
  Duration? time;
  double? elevation;
  double? distance;
  double? speed;
  int? heartRate;
  int? pace;
  Position? basedInPosition;
  double? calories;
  bool isExpelled;
  bool isSpecialGuest;
  String? healthCardAddComments;
  bool healthCardWAICChecked;
  bool healthCardConversionRateChecked;
  List<dynamic>? skyHealthCards;
  //UserInfo properties (not saved on ChatMember object)
  String firstName;
  String lastName;

  factory Participant.fromMap(Map<String, dynamic> json){
    final loc = json[AppConstants.basedInPosition] ?? {};
    final GeoPoint? point = loc['geopoint'];
    return Participant(
        basedInPosition: point != null
            ? Position(
                longitude: point.longitude,
                latitude: point.latitude,
                accuracy: 0,
                altitude: 0,
                heading: 0,
                speed: 0,
                speedAccuracy: 0,
                timestamp: DateTime.now(), 
                altitudeAccuracy: 0, 
                headingAccuracy: 0,
              )
            : null,
        selectedStepId: json[AppConstants.selectedStepId] ?? '',
        userId: json[AppConstants.userId],
        startedTracking: json[AppConstants.startedTracking] ?? false,
        time: json[AppConstants.time] != null ? Duration(seconds: json[AppConstants.time]) : null,
        elevation: json[AppConstants.elevation],
        distance: json[AppConstants.distance],
        speed: json[AppConstants.speed],
        heartRate: json[AppConstants.heartRate],
        pace: json[AppConstants.pace],
        calories: json[AppConstants.calories],
        isExpelled: json[AppConstants.isExpelled] ?? false,
        isSpecialGuest: json[AppConstants.isSpecialGuest] ?? false,
        healthCardAddComments: json[AppConstants.healthCardAddComments],
        healthCardWAICChecked: json[AppConstants.healthCardWAICChecked] ?? false,
        healthCardConversionRateChecked: json[AppConstants.healthCardConversionRateChecked] ?? false,
        skyHealthCards: json[AppConstants.skyHealthCards] ?? [],
    );
  }

  Map<String, dynamic> toMap(){
    final geo = GeoFlutterFire();
    return {
      AppConstants.basedInPosition: basedInPosition != null
          ? geo
              .point(latitude: basedInPosition!.latitude, longitude: basedInPosition!.longitude)
              .data
          : null,
      AppConstants.selectedStepId : selectedStepId,
      AppConstants.userId: userId,
      AppConstants.startedTracking: startedTracking,
      AppConstants.time: time?.inSeconds,
      AppConstants.elevation: elevation,
      AppConstants.distance: distance,
      AppConstants.speed: speed,
      AppConstants.heartRate: heartRate,
      AppConstants.pace: pace,
      AppConstants.calories: calories,
      AppConstants.isExpelled: isExpelled,
      AppConstants.isSpecialGuest: isSpecialGuest,
      AppConstants.healthCardAddComments: healthCardAddComments,
      AppConstants.healthCardWAICChecked: healthCardWAICChecked,
      AppConstants.healthCardConversionRateChecked: healthCardConversionRateChecked,
      AppConstants.skyHealthCards: skyHealthCards
    };
  }
}