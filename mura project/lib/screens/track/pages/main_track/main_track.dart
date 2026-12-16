import 'dart:async';
import 'package:app_settings/app_settings.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/objects/participant.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/style_map.dart';
import 'package:mura/objects/track_data.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/track/functions/initialize_positions.dart';
import 'package:mura/screens/track/functions/initialize_track.dart';
import 'package:mura/screens/track/functions/map_functions.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/models/track_model.dart';
import 'package:mura/screens/track/widgets/action_steps_tray_stream.dart';
import 'package:mura/screens/track/widgets/bottom_row.dart';
import 'package:mura/screens/track/widgets/header_row.dart';
import 'package:mura/screens/track/widgets/route_data_column.dart';
import 'package:mura/screens/track/widgets/track_activity.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/screens/track/widgets/action_step_tray.dart';
import 'package:mura/screens/track/widgets/google_map.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/rubber_effect.dart';
import 'package:mura/widgets/sliding_panel.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';

class MainTrack extends StatefulWidget {
  const MainTrack({
    super.key,
    required this.userId,
    required this.previousPage,
    this.sesh,
    this.program,
    required this.pageController,
    this.seshProgram,
    this.trackData,
  });

  final String previousPage;
  final String userId;
  final Sesh? sesh;
  final Program? program;
  final TrackData? trackData;
  final bool? seshProgram;
  final PageController pageController;

  @override
  State<MainTrack> createState() => _MainTrackState();
}

class _MainTrackState extends State<MainTrack> with WidgetsBindingObserver {
  final Completer<void> _viewBuiltCompleter = Completer<void>();
  late UserInfo currentUserInfo;
  bool viewHasLoaded = false;
  bool trackPopUp = false;
  bool trackCheck = false;
  bool trackSeshPopUp = false;
  bool trackSeshCheck = false;
  bool trackProgramPopUp = false;
  bool trackProgramCheck = false;
  bool databaseDownloadCheck = false;
  GoogleMapController? _controller;
  Circle? _circle;
  final double _zoom = 15.5;
  List<ActionStep> _todaysSteps = [];
  List<Goal> _userGoals = [];
  DateTime _currentDay = DateTime.now();
  StreamSubscription? _locationSubscription;
  LatLng? _initialPosition;
  LatLng? _lastPosition;
  LatLng? _seshProgramLocation;
  bool _began = false;
  bool _paused = false;
  bool _stopped = false;
  bool _isDragging = false;
  bool _headedToLocation = false;
  String _beginButtonText = AppLanguage.begin;
  Timer? _beginTimer;
  int _timeRemaining = AppConstants.trackBeginTimerLength;
  bool _isLocatonActivated = true;
  int _keyIndex = -1;
  late TrackModel trackModel;
  late UserModel userModel;
  late Database database;
  bool _isOpen = false;
  List _participants = [];
  bool isBcast = false;
  String headerRowText = AppLanguage.todayAS;
  bool get hasActiveStep => trackModel.selectedStep != null;
  bool isDark = false;
  String selectedMap = streetModeMap;
  bool checklistItemsLeft = false;
  MapType _mapType = MapType.normal;
  Timer? _timer;
  @override
  void initState() {
    WidgetsBinding.instance.addObserver(this);
    _initializePositions();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getTrackInfoOrder(widget.previousPage, trackModel);
      setTrackVariables(trackModel, userModel, widget.previousPage, widget.sesh,
          widget.program);
      if (trackModel.calendarSelectedStepDate != null) {
        _currentDay = trackModel.calendarSelectedStepDate!;
      }
    });
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewBuiltCompleter.complete();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this); 
    trackModel.locationError = false;
    _disposal();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      // The app is resumed (brought to foreground)
      _initializePositions();
    }
  }

  /// There is no way to listen to changes of brigthness from the Theme because there are no themes implemented in main
  Future<void> changeMapStyle() async {
    final isDarkMode =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    isDark = isDarkMode;
    await _controller?.setMapStyle(isDark ? darkModeMap : streetModeMap);
    setState(() {
      selectedMap = isDark ? darkModeMap : streetModeMap;
    });
  }

  Future<void> updateMapStyle(String? style) async {
    if (style == AppConstants.satellites) {
      _mapType = MapType.satellite;
    } else {
      _mapType = MapType.normal;
      await _controller?.setMapStyle(style);
    }
  }

  List<Map<String, String>> maps = [
    {"image": Assets.default_map, "map": AppConstants.satellites},
    {"image": Assets.street_map, "map": streetModeMap},
    {"image": Assets.dark_map, "map": darkModeMap},
  ];

  @override
  Widget build(BuildContext context) {
    trackModel = TrackModel.of(context);
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
            child: _seshProgram
                ? DatabaseWidget(
                    databaseCall: _previousPageProgram
                        ? database.downloadProgramParticipantsStream(
                            programId: widget.program!.id!)
                        : database.downloadSeshParticipantsStream(
                            seshId: widget.sesh!.id!),
                    downloadMethod: DownloadMethod.stream,
                    isDownloadingCollection: true,
                    pageGenerator: (rawData) {
                      _participants = rawData[AppConstants.content]
                          .map((dataMap) => Participant.fromMap(dataMap))
                          .toList();
                      return _mainContent;
                    },
                  )
                : _mainContent),
      ],
    );
  }

  Widget get _mainContent {
    double muraLogoPosition = MediaQuery.of(context).padding.top * .85;
    return Stack(
      children: [
        TrackTitleText(
            screenWidth: _screenWidth,
            title: "",
            previousPage: widget.previousPage),
        _isLocatonActivated
            ? _trackGoogleMap
            : Center(
                child: Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: Dimensions.LARGE_MARGIN),
                  child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(children: [
                        TextSpan(
                            text: AppLanguage.turnOnLocationTrack,
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: FontSize.xlarge.fontSize,
                                fontFamily: FontFamily.primary.name,
                                color: FontColor.primary.color)),
                        TextSpan(
                          text: '\n', 
                        ),
                        TextSpan(
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                AppSettings.openAppSettings(
                                    type: AppSettingsType.location);
                              },
                            text: AppLanguage.turnOn,
                            style: TextStyle(
                              decoration: TextDecoration.underline,
                              fontWeight: FontWeight.bold,
                              fontSize: FontSize.xlarge.fontSize,
                              fontFamily: FontFamily.primary.name,
                              color: FontColor.hyperlink.color,
                            )),
                      ])),
                ),
              ),
        Padding(
          padding: EdgeInsets.only(
              top: muraLogoPosition, left: Dimensions.SLIM_MARGIN),
          child: TrackLogo(
              onTap: () => {
                    Navigation.clearRoute(context),
                    trackModel.clearTrack(clearRoute: true)
                  },
              previousPage: widget.previousPage),
        ),
        if (_headedToLocation)
          Positioned(
            bottom: 8,
            left: Dimensions.SLIM_MARGIN,
            child: Row(
              children: List.generate(3, (i) => _buildMapOption(i)),
            ),
          ),
        if (!_headedToLocation)
          Positioned(
            bottom: kToolbarHeight * 1.6,
            left: Dimensions.SLIM_MARGIN * 2.2,
            child: Column(
              children: [
                if (_isOpen) ...List.generate(3, (i) => _buildMapOption(i)),
                GestureDetector(
                  onTap: () {
                    if (_timer != null) {
                      _timer!
                          .cancel(); // Cancel the previous timer if it exists
                    }
                    setState(() {
                      _isOpen = !_isOpen;
                    });
                    _timer = Timer(AppConstants.longReverseAction, () {
                      setState(() {
                        _isOpen = false;
                      });
                    });
                  },
                  child: Container(
                    height: 50,
                    width: 50,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Icon(
                      Icons.map,
                      color: AppColors.feintDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (!_headedToLocation && _isLocatonActivated) ...[
          _actionStepsTray,
          _trackBottomTray,
        ] else ...[
          Positioned(
              top: muraLogoPosition + kToolbarHeight * 1.1,
              width: kToolbarHeight * 1.625,
              left: Dimensions.SLIM_MARGIN,
              child: GlassContainer(
                width: kToolbarHeight * 5,
                border: const Border(),
                rounding: const BorderRadius.all(Radius.circular(4.0)),
                child: RouteDataWidget(
                  isDark: isDark,
                ),
              )),
          Positioned(
            top: muraLogoPosition + kToolbarHeight * 2.2 + 8,
            left: Dimensions.SLIM_MARGIN * 1.8 + kToolbarHeight * 1.625,
            child: travelMethod(),
          )
        ],
        _buttonBottomRow,
      ],
    );
  }

  Widget travelMethod() {
    return GlassContainer(
      height: kToolbarHeight * 1.25,
      width: kToolbarHeight * .4,
      border: const Border(),
      rounding: const BorderRadius.all(Radius.circular(4.0)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          GestureDetector(
            onTap: () {
              trackModel.travelMode = TravelMode.walking;
            },
            child: Container(
              decoration: BoxDecoration(
                color: trackModel.travelMode == TravelMode.walking
                    ? isDark
                        ? AppColors.black
                        : AppColors.white
                    : AppColors.transparent,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Icon(
                Icons.directions_walk,
                size: 18,
                color: !isDark ? AppColors.black : AppColors.white,
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              trackModel.travelMode = TravelMode.bicycling;
            },
            child: Container(
              decoration: BoxDecoration(
                color: trackModel.travelMode == TravelMode.bicycling
                    ? isDark
                        ? AppColors.black
                        : AppColors.white
                    : AppColors.transparent,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Icon(
                Icons.directions_bike,
                size: 18,
                color: !isDark ? AppColors.black : AppColors.white,
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              trackModel.travelMode = TravelMode.driving;
            },
            child: Container(
              decoration: BoxDecoration(
                color: trackModel.travelMode == TravelMode.driving
                    ? isDark
                        ? AppColors.black
                        : AppColors.white
                    : AppColors.transparent,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Icon(
                Icons.directions_car,
                size: 18,
                color: !isDark ? AppColors.black : AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _initializePositions() {
    Permission.locationWhenInUse.serviceStatus.isEnabled.then((value) {
      _isLocatonActivated = value;
    });
    initializePositions(
        context: context,
        previousPageSesh: _previousPageSesh,
        previousPageProgram: _previousPageProgram,
        sesh: widget.sesh,
        program: widget.program,
        setSeshProgramLocation: (LatLng location) =>
            setState(() => _seshProgramLocation = location),
        setCurrentPosition: (Position value) {
          if (mounted) {
            setState(() {
              _lastPosition = LatLng(value.latitude, value.longitude);
              _initialPosition = LatLng(value.latitude, value.longitude);
              _circle = Circle(
                  circleId: CircleId(AppConstants.circle),
                  center: LatLng(value.latitude, value.longitude),
                  radius: value.accuracy,
                  strokeColor: AppColors.mainAccent);
              _controller?.animateCamera(
                  MapFunctions.repositionMapCamera(value, _zoom));
            });
          }
        });
  }

  Widget get _buttonBottomRow {
    return TrackBottomRow(
      onBegin: _beginButtonOnTap,
      onPause: _pauseButtonOnTap,
      onStop: _stopButtonOnTap,
      onClear: _clearPage,
      onGo: () {
        trackModel.locationGo = true;
        MapFunctions.goToLocation(
            widget.sesh != null,
            context,
            _initialPosition,
            _seshProgramLocation,
            trackModel,
            _keyIndex,
            _controller!, setState: () {
          setState(() {
            _headedToLocation = true;
            _isOpen = false;
          });
          AppMethods.showToast(
            context,
            message: _previousPageSesh
                ? AppLanguage.onRouteSesh
                : AppLanguage.onRouteProgram,
          );
          _getCurrentLocation();
        });
      },
      isActive: hasActiveStep && !checklistItemsLeft,
      hasInitialPosition: _initialPosition != null,
      hasArrivedAtLocation: _hasArrivedAtLocation,
      isOnRoute: _headedToLocation,
      hasBegun: _began,
      isPaused: _paused,
      isStopped: _stopped,
      isSeshOrProgram: _seshProgram,
      timer: _beginTimer,
      remaining: _timeRemaining,
      trackModel: trackModel,
      beginText: _beginButtonText,
      seshId: widget.sesh?.id,
      programId: widget.program?.id,
    );
  }

  Widget get _actionStepsTray {
    double trayHeight = (AppConstants.seshProgram.contains(widget.previousPage) ? MediaQuery.of(context).size.height * .95 : MediaQuery.of(context).size.height) * Dimensions.TRACK_MAP_REL_WIDTH_HALF;
    return  SlidingPanel(
      width: MediaQuery.of(context).size.width * Dimensions.TRACK_AS_TRAY_REL_WIDTH + Dimensions.SWIPEABLE_CONTAINER_BAR_HEIGHT +Dimensions.THIN_MARGIN*200,
      child: GlassContainer(
                            width: MediaQuery.of(context).size.width * Dimensions.TRACK_AS_TRAY_REL_WIDTH,
                            height: trayHeight,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    ActionStepTrayHeaderRow(
                                        headerRowText: _currentDay.dayName != DateTime.now().dayName
                                        ? '${_currentDay.dayName}\'s AS'
                                        : AppLanguage.todayAS,
                                        headerTextColor: FontColor.darkBlue,
                                        previousPage: widget.previousPage,
                                        actionStepDay: _actionStepDay,
                                        currentDay: _currentDay,
                                        onClick: (bool left) => setState(() {
                                          _clearPage(resetMap: false);
                                          _currentDay = left
                                              ? _currentDay.subtract(const Duration(days: 1))
                                              : _currentDay.add(const Duration(days: 1));
                                        })),
                                        Expanded(
                                          child: _asStreamBuilder(),
                                        )
                                      ],
                                    ),
                                ],
                              ),
                          ),
    );
  }

  Widget _buildMapOption(int i) {
    return GestureDetector(
      onTap: () {
        if (_timer != null) {
          _timer!.cancel(); // Cancel the previous timer if it exists
        }
        _timer = Timer(AppConstants.longReverseAction, () {
          setState(() {
            _isOpen = false;
          });
        });
        setState(() {
          selectedMap = maps[i]['map']!;
        });
        if (maps[i]['map'] == darkModeMap) {
          setState(() {
            isDark = true;
          });
        } else {
          setState(() {
            isDark = false;
          });
        }
        updateMapStyle(maps[i]['map']);
      },
      child: Container(
        margin: EdgeInsets.symmetric(
            horizontal: _headedToLocation ? 2 : 0,
            vertical: _headedToLocation ? 0 : 6),
        width: _headedToLocation ? 40 : 50,
        height: _headedToLocation ? 35 : 50,
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.white,
            width: maps[i]['map'] == selectedMap
                ? (_headedToLocation ? 3 : 5.0)
                : 0,
          ),
          borderRadius: BorderRadius.circular(8.0),
          image: DecorationImage(
            image: AssetImage(maps[i]['image']!),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  Widget _asStreamBuilder() {
    return ActionStepsTrayStreamBuilder(
      isDark: isDark,
      isTracking: _began && !_stopped,
      userId: widget.userId,
      clearGoalsAndSteps: () {
        _userGoals = [];
        _todaysSteps = [];
      },
      todaysSteps: _todaysSteps,
      addSteps: (Iterable<ActionStep> steps) => _todaysSteps.addAll(steps),
      addCurrentGoal: (Goal currentGoal) => _userGoals.add(currentGoal),
      previousPageProgram: _previousPageProgram,
      program: widget.program,
      currentDay: _currentDay,
      onSelectActionStep: (ActionStep step) => setState(() {
        bool tapAgain = step.id == trackModel.selectedStep?.id;
        if ((!_began && !_paused) || _stopped) {
          trackModel.clearTrack();
          _clearPage();
          if (tapAgain) {
            _clearPage(resetMap: false);
          } else {
            trackModel.selectedStep = step;
          }
        } else {
          AppMethods.showToast(context, message: AppLanguage.asTracking);
        }
      }),
      markStepDone: (goalIndex, stepIndex) => setState(() {
        int index = _todaysSteps.indexWhere(
            (e) => e.goalIndex == goalIndex && e.stepIndex == stepIndex);
        if (index != -1) {
          _todaysSteps[index].markDoneXday(context, xday: _currentDay);
        }
      }),
      updateActionStep: (int goalIndex, int index, ActionStep step) async {
        List<Goal> updatedGoals = _userGoals;
        updatedGoals[goalIndex].updateActionStep(index, step);
        _userGoals = [];
        _todaysSteps = [];
        setState(() {});
        await database
            .updateUserGoals(updatedGoals.map((goal) => goal.toMap()).toList());
        setState(() {});
      },
      participants: _participants,
    );
  }

  Widget get _trackGoogleMap {
    return TrackGoogleMap(
      mapType: _mapType,
      mapWidth: _began || (_seshProgram && !_hasArrivedAtLocation)
          ? _screenWidth
          : _screenWidth,
      mapHeight: _screenHeight,
      initialPosition: _initialPosition,
      zoom: _zoom,
      circle: _headedToLocation ? null : _circle,
      onMapCreated: (GoogleMapController controller) {
        _controller = controller;
        changeMapStyle();
      },
      previousPage: widget.previousPage,
    );
  }

  Widget get _trackBottomTray {

    return GestureDetector(
      onHorizontalDragUpdate: (moveEvent) {
        if (moveEvent.delta.dx > 0) {
          widget.pageController.previousPage(
              duration: AppConstants.animationDuration,
              curve: Curves.easeInOut);
        }
        if (moveEvent.delta.dx < 0) {
          widget.pageController.nextPage(
              duration: AppConstants.animationDuration,
              curve: Curves.easeInOut);
        }
      },
      child: RubberEffect(
        type: RubberEffectType.scroll,
        child: NotificationListener<ScrollNotification>(
            onNotification: (scrollNotification) {
              if (scrollNotification.metrics.pixels != 0) {
                // The sheet has been swiped up.
                setState(() {
                  _isDragging = true;
                });
              } else {
                // The sheet is in the default position.
                setState(() {
                  _isDragging = false;
                });
              }
              return true;
            },
            child: GlassContainer(
              border: const Border(),
              rounding: const BorderRadius.only(
                topLeft: Radius.circular(40),
                topRight: Radius.circular(40),
              ),
              child: Stack(
                children: [
                  AnimatedOpacity(
                    opacity: _isDragging ? 0.0 : 1.0,
                    duration: Duration(milliseconds: 300),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Container(
                          height: Dimensions.SWIPEABLE_CONTAINER_BAR_HEIGHT,
                          width: 55,
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.all(
                                Radius.circular(Dimensions.CARD_ROUNDING)),
                            border:
                                Border.all(width: 1, color: AppColors.black),
                          )),
                    ),
                  ),
                  TrackActivity(
                    userId: userModel.userId,
                    scrollController: ScrollController(),
                    showAverages: _seshProgram,
                    previousPage: isBcast ? null : widget.previousPage,
                    sesh: widget.sesh,
                    program: widget.program,
                    isBcast: isBcast,
                    trackData: widget.trackData,
                    participants: _participants,
                  ),
                ],
              ),
            ),
          ),
        ),  
    );
  }

  void _getCurrentLocation() {
    MapFunctions.getCurrentLocation(
      context: context,
      cancelLocationSubscription: () {
        if (_locationSubscription != null) _locationSubscription?.cancel();
      },
      updateLocation: (Position location) {
        MapFunctions.updateCircleAndPolyLine(
          widget.sesh != null,
          context,
          _hasArrivedAtLocation,
          _began,
          trackModel,
          location,
          _lastPosition,
          _seshProgramLocation,
          widget.previousPage,
          _initialPosition!,
          _controller!,
          cancelSubscription: () => _locationSubscription?.cancel(),
          addNewPoint: (LatLng latlng) => _addNewPoint(latlng, location),
          updateSeshProgram: () => updateParticipantStats(location),
        );
        _locationSubscription =
            Geolocator.getPositionStream().listen((Position newLocationData) {
          if (!mounted) {
            return;
          } else if (_headedToLocation && _hasArrivedAtLocation) {
            setState(() => _headedToLocation = false); 
          }
          if (_controller != null) {
            if (_lastPosition !=
                LatLng(newLocationData.latitude, newLocationData.longitude)) {
              _controller!.animateCamera(MapFunctions.repositionMapCamera(
                  newLocationData, 18.5,
                  tilt: 45));
            }
            MapFunctions.updateCircleAndPolyLine(
              widget.sesh != null,
              context,
              _hasArrivedAtLocation,
              _began,
              trackModel,
              newLocationData,
              _lastPosition,
              _seshProgramLocation,
              widget.previousPage,
              _initialPosition!,
              _controller!,
              cancelSubscription: () => _locationSubscription?.cancel(),
              addNewPoint: (LatLng latlng) =>
                  _addNewPoint(latlng, newLocationData),
              updateSeshProgram: () => updateParticipantStats(newLocationData),
            );
          }
        });
      },
    );
  }

  void _addNewPoint(LatLng latlng, Position location) {
    setState(() {
      _circle = Circle(
        circleId: const CircleId("circle"),
        radius: location.accuracy,
        strokeColor: Colors.blue,
        center: latlng,
      );
      _lastPosition = latlng;
      _keyIndex++;
    });
  }

  void updateParticipantStats(Position location) {
    Participant participant = _participants
        .singleWhere((part) => part.userId == userModel.userId) as Participant;
    participant.speed = location.speed;
    participant.elevation = location.altitude;
    participant.distance = trackModel.crossedDistance;
    participant.calories = trackModel.calories;
    participant.heartRate = trackModel.heartRate;
    participant.pace = trackModel.pace;
    participant.time = trackModel.timeElapsed != Duration(seconds: 0)
        ? trackModel.timeElapsed
        : participant.time;
    _previousPageSesh
        ? database.updateSeshParticipant(
            seshId: widget.sesh!.id!, participantMap: participant.toMap())
        : database.updateProgramParticipant(
            programId: widget.program!.id!,
            participantMap: participant.toMap());
  }

  void _beginButtonOnTap() {
    if (checklistItemsLeft) {
      AppMethods.showToast(context, message: AppLanguage.checklistIncomplete);
    } else if (!hasActiveStep) {
      AppMethods.showToast(context, message: AppLanguage.pleaseSelectAnAs);
    } else {
      if (_beginTimer != null && _beginTimer!.isActive) {
        _stopCountdown();
        return;
      } else {
        setState(() {
          _beginButtonText = _timeRemaining.toString();
        });
      }
      _countdown();
      Future.delayed(const Duration(milliseconds: 3010), () async {
        if (_began) {
          _getCurrentLocation();
          trackModel.startTimer();
          final userDate = await database.downloadCurrentUserInfo();
          UserInfo userInfo = UserInfo.fromSnapshot(userDate);
          trackModel.userWeight =
              userInfo.healthCard!.weight ?? AppConstants.defaultUserWeightKg;
          trackModel.userAge = userInfo.age ?? 18;
          if (_previousPageSesh) {
            Participant participant = _participants.singleWhere(
                (part) => part.userId == userModel.userId) as Participant;
            participant.startedTracking = true;
            database.updateSeshParticipant(
                seshId: widget.sesh!.id!, participantMap: participant.toMap());
          }
          if (_previousPageProgram) {
            Participant participant = _participants.singleWhere(
                (part) => part.userId == userModel.userId) as Participant;
            participant.startedTracking = true;
            participant.selectedStepId = trackModel.selectedStep!.id;
            database.updateProgramParticipant(
                programId: widget.program!.id!,
                participantMap: participant.toMap());
          }
        }
      });
    }
  }

  void _countdown() {
    _beginTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (_timeRemaining > 0) {
        setState(() {
          _timeRemaining -= 1;
        });
        if (_timeRemaining == 0) {
          setState(() {
            _began = true;
          });
        }
      } else {
        _stopCountdown();
      }
    });
  }

  void _stopCountdown() {
    _beginTimer?.cancel();
    setState(() {
      _beginButtonText = AppLanguage.begin;
      _timeRemaining = AppConstants.trackBeginTimerLength;
    });
  }

  void _disposal() {
    if (_locationSubscription != null) {
      _locationSubscription?.cancel();
    }
    if (_beginTimer != null) {
      _beginTimer?.cancel();
    }
  }

  void _pauseButtonOnTap() {
    _paused ? trackModel.startTimer() : trackModel.stopTimer();
    setState(() {
      _paused
          ? _locationSubscription?.resume()
          : _locationSubscription?.pause();
      _paused = !_paused;
    });
  }

  void _stopButtonOnTap() async {
    List<LatLng> pointsList = [];
    for (Polyline line in trackModel.polylines) {
      for (LatLng point in line.points) {
        pointsList.add(point);
      }
    }
    if (pointsList.isNotEmpty) {
      await _controller?.animateCamera(CameraUpdate.newLatLngBounds(
          MapFunctions.refocusMapScreen(pointsList), 1));
    } else {
      _controller?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: _initialPosition!,
            zoom: _zoom,
          ),
        ),
      );
    }
    Future.delayed(
        const Duration(milliseconds: 1000),
        () => _controller?.takeSnapshot().then((value) {
              trackModel.routeSnapshot = value;
            }));
    setState(() {
      _stopped = true;
      _paused = false;
      _locationSubscription?.cancel();
      if (!_hasArrivedAtLocation) {
        _headedToLocation = false;
      }
    });
    _locationSubscription?.pause();
    trackModel.stopTimer();
    if (_previousPageSesh) {
      Participant participant =
          _participants.singleWhere((part) => part.userId == userModel.userId)
              as Participant;
      participant.startedTracking = false;
      database.updateSeshParticipant(
          seshId: widget.sesh!.id!, participantMap: participant.toMap());
    }
    if (_previousPageProgram) {
      Participant participant =
          _participants.singleWhere((part) => part.userId == userModel.userId)
              as Participant;
      participant.startedTracking = false;
      database.updateProgramParticipant(
          programId: widget.program!.id!, participantMap: participant.toMap());
    }
  }

  void _clearPage({bool resetMap = true, bool clearTrack = false}) {
    setState(() {
      _began = false;
      _paused = false;
      _stopped = false;
      trackModel.selectedStep = null;
    });
    if (clearTrack) trackModel.clearTrack(clearRoute: true);
    if (resetMap) _initializePositions();
  }

  bool get _hasArrivedAtLocation {
    if (_seshProgramLocation != null && _lastPosition != null) {
      return MapFunctions.calculateDistance(
              _lastPosition?.latitude,
              _lastPosition?.longitude,
              _seshProgramLocation?.latitude,
              _seshProgramLocation?.longitude) <
          .4;
    } else {
      return false;
    }
  }

  bool get _seshProgram =>
      AppConstants.seshProgram.contains(widget.previousPage);

  bool get _previousPageSesh => widget.previousPage == AppConstants.sesh;

  bool get _previousPageProgram => widget.previousPage == AppConstants.program;

  double get _screenHeight => MediaQuery.of(context).size.height;

  double get _screenWidth => MediaQuery.of(context).size.width;

  int get _actionStepDay => _currentDay.weekday - 1;
}
