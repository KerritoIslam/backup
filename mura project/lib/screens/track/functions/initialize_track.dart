import 'package:mura/controllers/app_preferences.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/models/track_model.dart';

void getTrackInfoOrder(String previousPage, TrackModel trackModel) async {
    List<String> result = defaultTrackInfoOrder;
    if (AppConstants.homeProfile.contains(previousPage)) {
      await AppPreferences.getHomeProfileTrackInfoOrder().then((value) {
        if (value != null) {
          result = value;
        }
      });
    } else if (previousPage == AppConstants.sesh) {
      await AppPreferences.getSeshTrackInfoOrder().then((value) {
        if (value != null) {
          result = value;
        }
      });
    } else if (previousPage == AppConstants.program) {
      await AppPreferences.getProgramTrackInfoOrder().then((value) {
        if (value != null) {
          result = value;
        }
      });
    }
    trackModel.trackInfoOrder = result;
  }

  void setTrackVariables(trackModel, userModel, previousPage, sesh, train) {
    if (previousPage == AppConstants.sesh && sesh != null) {
      setMetsSeshTrain(sesh, trackModel);
    }
    if (previousPage == AppConstants.program && train != null) {
      setMetsSeshTrain(train, trackModel);
    }  
  }

  void setMetsSeshTrain(seshTrain, trackModel) {
    trackModel.metIntensity = 
      seshTrain.highIntensity ? AppConstants.highIntensityMets
      : seshTrain.midIntensity ? AppConstants.midIntensityMets
      : seshTrain.lowIntensity ? AppConstants.lowIntensityMets
      : AppConstants.midIntensityMets;
  }

  final List<String> defaultTrackInfoOrder = [
    AppConstants.time,
    AppConstants.distance,
    AppConstants.speed,
    AppConstants.elevation,
    AppConstants.pace,
    AppConstants.heartRate,
    AppConstants.calories
  ];