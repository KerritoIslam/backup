import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/objects/goal.dart';

class TrackData {
  TrackData(
      {required this.distance,
      required this.duration,
      required this.maxSpeed,
      required this.maxElevation,
      required this.pace,
      required this.calories,
      required this.maxHeartRate,
      required this.actionStep});

  final double distance;
  final Duration duration;
  final double maxSpeed;
  final double maxElevation;
  final int pace;
  final double calories;
  final int maxHeartRate;
  final ActionStep actionStep;

  factory TrackData.fromMap(Map<String, dynamic> json) {
    int durationMilliseconds = json[AppConstants.duration];
    Map<String, dynamic> actionStepMap = json[AppConstants.actionStep] ?? {};
    return TrackData(
        distance: json[AppConstants.distance],
        duration: Duration(milliseconds: durationMilliseconds),
        maxSpeed: json[AppConstants.maxSpeed],
        maxElevation: json[AppConstants.maxElevation],
        pace: json[AppConstants.pace],
        calories: json[AppConstants.calories],
        maxHeartRate: json[AppConstants.maxHeartRate],
        actionStep: ActionStep.fromMap(actionStepMap));
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.distance: distance,
      AppConstants.duration: duration.inMilliseconds,
      AppConstants.maxSpeed: maxSpeed,
      AppConstants.maxElevation: maxElevation,
      AppConstants.pace: pace,
      AppConstants.calories: calories,
      AppConstants.maxHeartRate: maxHeartRate,
      AppConstants.actionStep: actionStep.toMap()
    };
  }
}
