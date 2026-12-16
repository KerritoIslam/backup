import 'package:flutter/material.dart';
import 'package:mura/controllers/app_preferences.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/num.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/track_model.dart';
import 'package:mura/objects/participant.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/track_data.dart';
import 'package:mura/objects/unit.dart';
import 'package:mura/screens/track/functions/initialize_track.dart';
import 'package:mura/screens/track/widgets/bottom_tray.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';

class TrackActivity extends StatefulWidget {
  const TrackActivity({
    super.key,
    this.isFeed = false,
    this.showAverages = false,
    this.previousPage,
    this.sesh,
    this.program,
    this.isBcast = false,
    this.trackData,
    this.scrollController, 
    required this.userId, 
    this.participants,
  });
  final bool isFeed;
  final String userId;
  final bool showAverages;
  final String? previousPage;
  final Sesh? sesh;
  final Program? program;
  final bool isBcast;
  final TrackData? trackData;
  final List? participants;
  final ScrollController? scrollController;

  @override
  State<TrackActivity> createState() => _TrackActivityState();
}

class _TrackActivityState extends State<TrackActivity> {
  late double _width;
  Duration? avgTime;
  double? avgElevation;
  double? avgDistance;
  double? avgSpeed;
  int? avgHeartRate;
  int? avgPace;
  int? avgCalories;
  late Database database;
  late TrackModel trackModel;

  @override
  void initState() {
    database = Database(userId: "");
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    trackModel = TrackModel.of(context);
    if (widget.isBcast) {
      getTrackInfoOrder(AppConstants.home, trackModel);
    }
    _width = MediaQuery.of(context).size.width / 2.55;

    if (widget.showAverages && widget.participants != null) {
      avgTime = _getSeshProgramAverage(AppConstants.avgTime);
      avgDistance = _getSeshProgramAverage(AppConstants.avgDistance);
      avgElevation = _getSeshProgramAverage(AppConstants.avgElevation);
      avgSpeed = _getSeshProgramAverage(AppConstants.avgSpeed);
      avgPace = _getSeshProgramAverage(AppConstants.avgPace);
      avgHeartRate = _getSeshProgramAverage(AppConstants.avgHeartRate);
      avgCalories = _getSeshProgramAverage(AppConstants.avgCalories);
    }
    return _mainPageContext();
  }

  dynamic _getSeshProgramAverage(String key) {
    Participant participant = widget.participants!
        .singleWhere((part) => part.userId == widget.userId);
    List activeParticipants = widget.participants!.where((e) => e.startedTracking).toList();
    if(widget.program != null) {
      activeParticipants = widget.participants!.where((e) => e.selectedStepId == participant.selectedStepId).toList();
    }
    double total = 0;
    switch (key) {
      case AppConstants.avgTime:
        Duration totalTime = const Duration(minutes: 0);
        for (var element in activeParticipants) {totalTime += element.time ?? const Duration(minutes: 0);}
        if (activeParticipants.isEmpty) {
          return Duration(milliseconds: 0);
        }
        return Duration(milliseconds: totalTime.inMilliseconds ~/ activeParticipants.length);
      case AppConstants.avgDistance:
        for (var element in activeParticipants) {total += (trackModel.metric ? element.distance : UnitConversions.conversion(UnitType.km, UnitType.mi, element.distance ?? 0)) ?? 0;}
      break;
      case AppConstants.avgElevation:
        for (var element in activeParticipants) {total += (trackModel.metric ? element.elevation : UnitConversions.conversion(UnitType.km, UnitType.mi, element.elevation ?? 0)) ?? 0;}
      break;
      case AppConstants.avgSpeed:
        for (var element in activeParticipants) {total += (trackModel.metric ? element.speed : UnitConversions.conversion(UnitType.km, UnitType.mi, element.speed ?? 0)) ?? 0;}
      break;
      case AppConstants.avgPace:
        for (var element in activeParticipants) {total += element.pace ?? 0;}
      break;
      case AppConstants.avgHeartRate:
        for (var element in activeParticipants) {total += element.heartRate ?? 0;}
      break;
      case AppConstants.avgCalories:
        for (var element in activeParticipants) {total += element.calories ?? 0;}
      break;
    }
    final int result = activeParticipants.isEmpty ? 0 : total ~/ activeParticipants.length;
    switch (key) {
      case AppConstants.avgDistance:
      case AppConstants.avgElevation:
      case AppConstants.avgSpeed:
        return result.toDouble();
      case AppConstants.avgCalories:
      case AppConstants.avgPace:
      case AppConstants.avgHeartRate:
        return result;
    }
  }

  Widget _mainPageContext() {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;

    return ListView(
      padding: EdgeInsets.only(top: 3),
      controller: widget.scrollController,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        if(!widget.isFeed)
          Padding(
            padding: EdgeInsets.only(right: screenWidth / 40),
            child: UnitToggle(),
          ),
        Space(
          customHeight: screenWidth * 0.16,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _trackActivityDraggable(0),
            _trackActivityDraggable(1),
          ],
        ),
        Space(
          customHeight: widget.showAverages == true ? screenHeight * .078 : screenHeight * .087,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _trackActivityDraggable(2),
            _trackActivityDraggable(4),
          ],
        ),
        Space(
          customHeight: widget.showAverages == true ? screenHeight * .078 : screenHeight * .087,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _trackActivityDraggable(5),
            _trackActivityDraggable(6),
          ],
        ),
      ],
    );
  }

  Widget _trackActivityDraggable(int index) {
    return widget.isBcast
        ? _getInfoItem(index)
        : DragTarget<int>(
            builder: (BuildContext context, List<dynamic> accepted, List<dynamic> rejected) {
              final info = _getInfoItem(index);
              return Draggable<int>(feedback: info, data: index, child: info);
            },
            onAcceptWithDetails: (data) {
              String temp = trackModel.trackInfoOrder[data.data];
              trackModel.trackInfoOrder[data.data] = trackModel.trackInfoOrder[index];
              trackModel.trackInfoOrder[index] = temp;
              _setTrackInfoPrefs();
              setState(() {});
            },
          );
  }

  Widget _getInfoItem(int index) {
    final orders = trackModel.trackInfoOrder;
    final String? item = index >= orders.length ? null : orders[index];
    switch (item) {
      case AppConstants.time:
        return _infoItem(
            key: AppLanguage.time,
            value: TrackModel.timeElapsedAsString(
                widget.isBcast ? widget.trackData!.duration : trackModel.timeElapsed),
            unit: AppLanguage.timeUnit);
      case AppConstants.distance:
        return _infoItem(
          key: AppLanguage.distanceTrackCard,
          value: widget.isBcast
              ? widget.trackData!.distance.toStringAsPrecision(3)
              : trackModel.metric
                  ? widget.showAverages ? trackModel.crossedDistanceMetricAsString : trackModel.distanceMetricAsString
                  : widget.showAverages ? trackModel.crossedDistanceImperialAsString : trackModel.distanceImperialAsString,
          unit: widget.isBcast
              ? AppLanguage.distanceMetricUnit
              : trackModel.metric
                  ? AppLanguage.distanceMetricUnit
                  : AppLanguage.distanceImperialUnit,
        );
      case AppConstants.speed:
        return _infoItem(
          key: AppLanguage.speedTrackCard,
          value: widget.isBcast
              ? widget.trackData!.maxSpeed.toStringAsPrecision(3)
              : trackModel.metric
                  ? trackModel.speedMetricAsString
                  : trackModel.speedImperialAsString,
          unit: widget.isBcast
              ? AppLanguage.speedMetricUnit
              : trackModel.metric
                  ? AppLanguage.speedMetricUnit
                  : AppLanguage.speedImperialUnit,
        );
      case AppConstants.elevation:
        return _infoItem(
          key: AppLanguage.elevationTrackCard,
          value: widget.isBcast
              ? widget.trackData!.maxElevation.toStringAsPrecision(3)
              : trackModel.metric
                  ? trackModel.elevationMetricAsString
                  : trackModel.elevationImperialAsString,
          unit: widget.isBcast
              ? AppLanguage.elevationMetricUnit
              : trackModel.metric
                  ? AppLanguage.elevationMetricUnit
                  : AppLanguage.elevationImperialUnit,
        );
      case AppConstants.pace:
        return _infoItem(
            key: AppLanguage.paceTrackCard,
            value: widget.isBcast ? widget.trackData!.pace.toString() : trackModel.paceAsString,
            unit: AppLanguage.paceUnit);
      case AppConstants.calories:
        return _infoItem(
            key: AppLanguage.calories,
            value: widget.isBcast
                ? widget.trackData!.calories.toStringAsPrecision(3)
                : trackModel.caloriesAsString,
            unit: AppLanguage.caloriesUnit);
      case AppConstants.heartRate:
        return _infoItem(
            key: AppLanguage.heartRateTrackCard,
            value: widget.isBcast
                ? widget.trackData!.maxHeartRate.toString()
                : trackModel.heartRateAsString,
            unit: AppLanguage.heartRateUnit);
      default:
        return Container();
    }
  }

  Widget _infoItem({required String key, required String value, required String unit}) {
    return Container(
      decoration: BoxDecoration(
            boxShadow: const [
              BoxShadow(
                color: Colors.white,
                blurRadius: 25.0,
              )
            ],
          shape: BoxShape.rectangle,
          border: Border.all(color: Colors.white),
          color: AppColors.offWhite.withAlpha(150),
          borderRadius: BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING))
        ),
      child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(35),
              child: SizedBox(
                height: widget.showAverages == true ? _width * .85 : _width * .97,
                width: widget.showAverages == true ? _width * .85 : _width * .97,
                child: Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Column(children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: TextDisplay(
                          text: key.toUpperCase(),
                          fontWeight: FontWeight.w900,
                          fontSize:
                              widget.showAverages == true ? FontSize.large : FontSize.xlargeplus,
                        ),
                      ),
                      Expanded(
                          child: FittedBox(
                        fit: BoxFit.fitWidth,
                        child: TextDisplay(
                          text: value,
                          fontWeight: FontWeight.bold,
                          fontSize: FontSize.large,
                        ),
                      )),
                      TextDisplay(
                        text: unit,
                        fontColor: FontColor.unit,
                        fontWeight: FontWeight.w900,
                        fontSize: FontSize.large,
                      ),
                    ])),
              ),
            ),
            Space(
              spacing: Spacing.xsmall,
            ),
            if (widget.showAverages)
              TextDisplay(
                text: AppLanguage.grpAvg + _getAverage(key),
                fontWeight: FontWeight.w900,
                fontSize: FontSize.large,
              ),
          ]),
    );
  }

  String _getAverage(String key) {
    if (key == AppLanguage.time) {
      return avgTime != null ? TrackModel.timeElapsedAsString(avgTime!) : "";
    }
    if ([AppLanguage.distanceMetric, AppLanguage.distanceImperial, AppLanguage.distanceTrackCard]
        .contains(key)) {
      return avgDistance != null ? avgDistance!.toFormatString() : 9999.0.toFormatString();
    }
    if ([AppLanguage.speedMetric, AppLanguage.speedImperial, AppLanguage.speedTrackCard]
        .contains(key)) {
      return avgSpeed != null ? avgSpeed!.toFormatString() : 9999.0.toFormatString();
    }
    if ([AppLanguage.elevationMetric, AppLanguage.elevationImperial].contains(key)) {
      return avgElevation != null ? avgElevation!.toFormatString() : 9999.toFormatString();
    }
    if (key == AppLanguage.paceTrackCard) {
      return avgPace != null ? avgPace!.toFormatString(100000) : 90000.toFormatString(100000);
    }
    if (key == AppLanguage.calories) {
      return avgCalories != null ? avgCalories!.toFormatString(10000) : 9000.0.toFormatString(10000);
    }
    if (key == AppLanguage.heartRateTrackCard) {
      return avgHeartRate != null ? avgHeartRate!.toFormatString() : 999.toFormatString();
    }
    return "";
  }

  void _setTrackInfoPrefs() {
    List<String> newOrder = trackModel.trackInfoOrder;
    if (AppConstants.homeProfile.contains(widget.previousPage)) {
      AppPreferences.setHomeProfileTrackInfoOrder(newOrder);
    } else if (widget.previousPage == AppConstants.sesh) {
      AppPreferences.setSeshTrackInfoOrder(newOrder);
    } else if (widget.previousPage == AppConstants.program) {
      AppPreferences.setProgramTrackInfoOrder(newOrder);
    }
  }
}
