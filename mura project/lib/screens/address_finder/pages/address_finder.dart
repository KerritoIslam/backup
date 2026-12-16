import 'dart:async';
import 'package:app_settings/app_settings.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/objects/style_map.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/address_finder/widget/location_input.dart';
import 'package:mura/screens/address_finder/functions/init_position.dart';
import 'package:mura/screens/address_finder/widget/selected_location.dart';
import 'package:mura/screens/track/functions/map_functions.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/screens/track/widgets/google_map.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:permission_handler/permission_handler.dart';

class AddressFinder extends StatefulWidget {
  const AddressFinder({
    super.key,
    this.clearLocation,
    this.isBasicInfo = false,
    this.defaultPlace,
    required this.isSesh,
    required this.seshProgram,
    required this.onChanged,
    required this.onSubmit,
  });
  final Function(String value) onSubmit;
  final bool isSesh;
  final Function()? clearLocation;
  final Place? defaultPlace;
  final bool isBasicInfo;
  final dynamic seshProgram;
  final Function(dynamic seshProgram) onChanged;
  @override
  State<AddressFinder> createState() => _AddressFinderState();
}

class _AddressFinderState extends State<AddressFinder>
    with WidgetsBindingObserver {
  // State variables
  bool viewHasLoaded = false;
  bool trackPopUp = false;
  bool trackCheck = false;
  bool trackSeshPopUp = false;
  bool trackSeshCheck = false;
  bool trackProgramPopUp = false;
  bool trackProgramCheck = false;
  bool databaseDownloadCheck = false;
  GoogleMapController? _controller;
  final double _zoom = 15.5;
  LatLng? _initialPosition;
  LatLng? _lastPosition;
  Place? _selectedPlace;
  Timer? _timer;
  bool _isLocatonActivated = true;
  late Database database;
  late UserModel userModel;
  bool isDark = false;
  String? selectedMap;
  UserInfo? userInfo;
  bool _isOpen = false;
  bool loading = true;
  MapType _mapType = MapType.normal;

  @override
  void initState() {
    WidgetsBinding.instance.addObserver(this);
    _selectedPlace = widget.defaultPlace;
    _initializePositions();
    super.initState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this); // Remove observer
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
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
    if (!widget.isBasicInfo) {
      userModel = UserModel.of(context);
      database = Database(userId: userModel.userId);
      _downloadUserInfo();
    } else {
      loading = false;
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: !loading
              ? _mainContent
              : Center(
                  child: CircularProgressIndicator(),
                ),
        ),
      ],
    );
  }

  Widget get _mainContent {
    return Stack(children: [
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
                          text: AppLanguage.turnOnLocationAddressFinder,
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: FontSize.xlarge.fontSize,
                              fontFamily: FontFamily.primary.name,
                              color: FontColor.primary.color)),
                      TextSpan(
                        text: '\n', // Newline character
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
      Positioned(
        bottom:
            _selectedPlace == null ? kToolbarHeight * .5 : kToolbarHeight * 1.3,
        left: Dimensions.SLIM_MARGIN * 2.2,
        child: Column(
          children: [
            if (_isOpen) ...List.generate(3, (i) => _buildMapOption(i)),
            GestureDetector(
              onTap: () {
                if (_timer != null) {
                  _timer!.cancel(); // Cancel the previous timer if it exists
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
      if (_isLocatonActivated)
        Center(
          child: Image.asset(
            Assets.location,
            height: 80,
          ),
        ),
      Padding(
        padding: const EdgeInsets.only(top: 30.0, right: 25, left: 25),
        child: LocationInput(
          isBasicInfo: widget.isBasicInfo,
          userInfo: userInfo,
          removeFromFavorites: (place) async {
            userInfo!.removeLocation(place);
            await database.removeUserFaveLocation(
                faveLocationToRemove: _selectedPlace!.placeId);
            setState(() {});
          },
          goToLocation: (value) async {
            if (!widget.isBasicInfo) {
              widget.seshProgram.location = value.location;
              widget.seshProgram.address = value.description;
              widget.onChanged(widget.seshProgram);
              animateToLocation(
                  LatLng(value.location!.latitude, value.location!.longitude));
            } else {
              animateToLocation(
                  LatLng(value.location!.latitude, value.location!.longitude));
            }
            _selectedPlace = value;
            setState(() {});
          },
          onSubmit: widget.onSubmit,
          isDark: isDark,
          onSelect: (Map<String, dynamic> value) {
            final selectedPlace = Place(
                city: value[AppConstants.basedInCity],
                country: value[AppConstants.country],
                state: value[AppConstants.basedInStateRegion],
                description: value[AppConstants.address],
                placeId: value[AppConstants.placeId],
                location: value[AppConstants.location]);
            animateToLocation(LatLng(selectedPlace.location!.latitude,
                selectedPlace.location!.longitude));
            _selectedPlace = selectedPlace;
            if (!widget.isBasicInfo) {
              widget.seshProgram.location = value[AppConstants.location];
              widget.seshProgram.address = value[AppConstants.address];
              widget.onChanged(widget.seshProgram);
            } else {
              widget.onChanged(_selectedPlace);
            }

            setState(() {});
          },
        ),
      ),
      if (_selectedPlace != null)
        Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.all(Dimensions.SLIM_MARGIN * 2.2),
              child: SelectedLocation(
                clearLocation: () {
                  widget.clearLocation!();
                  Navigator.pop(context);
                },
                isBasicInfo: widget.isBasicInfo,
                userInfo: userInfo,
                goToLocation: () {
                  if (!widget.isBasicInfo) {
                    widget.seshProgram.location = _selectedPlace!.location;
                    widget.seshProgram.address = _selectedPlace!.description;
                    widget.onChanged(widget.seshProgram);
                    widget.onSubmit(_selectedPlace!.description);
                  } else {
                    widget.onChanged(_selectedPlace);
                    widget.onSubmit(_selectedPlace!.description);
                  }
                  Future.delayed(const Duration(milliseconds: 500));
                  Navigator.pop(context);
                },
                removeStar: () async {
                  userInfo!.removeLocation(_selectedPlace!);
                  await database.removeUserFaveLocation(
                      faveLocationToRemove: _selectedPlace!.placeId);
                  setState(() {});
                },
                onStar: () async {
                  userInfo!.addLocation(_selectedPlace!);
                  await database.addUserFavouriteLocation(
                      value: _selectedPlace!.toMap());
                  setState(() {});
                },
                place: _selectedPlace!,
              ),
            ),
          ),
        ),
    ]);
  }

  void _downloadUserInfo() async {
    final user = await database.downloadCurrentUserInfo();
    userInfo = UserInfo.fromSnapshot(user);
    setState(() {
      loading = false;
    });
  }

  void _initializePositions() async {
    Permission.locationWhenInUse.serviceStatus.isEnabled.then((value) {
      _isLocatonActivated = value;
    });
    initializePositions(
        context: context,
        setCurrentPosition: (Position value) async {
          if (mounted) {
            setState(() {
              _lastPosition = LatLng(value.latitude, value.longitude);
              _initialPosition = LatLng(value.latitude, value.longitude);
              _controller?.animateCamera(
                  MapFunctions.repositionMapCamera(value, _zoom));
            });
            final place = await PlaceApi.getLocationInfo(
                _initialPosition!.latitude, _initialPosition!.longitude);
            if (place != null) {
              setState(() {
                _selectedPlace = place;
              });
            }
          }
        });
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
          selectedMap = maps[i]['map'];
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
        margin: EdgeInsets.symmetric(horizontal: 0, vertical: 6),
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.white,
            width: maps[i]['map'] == selectedMap ? (5.0) : 0,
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

  Widget get _trackGoogleMap {
    return TrackGoogleMap(
      mapType: _mapType,
      isAddressFinder: true,
      previousPage: "",
      mapWidth: _screenWidth,
      mapHeight: _screenHeight,
      initialPosition: _initialPosition,
      zoom: _zoom,
      circle: null,
      onCameraMoves: (CameraPosition cameraPosition) async {
        _lastPosition = cameraPosition.target;
        final place = await PlaceApi.getLocationInfo(
            _lastPosition!.latitude, _lastPosition!.longitude);
        if (place != null) {
          setState(() {
            _selectedPlace = place;
          });
        }
      },
      onMapCreated: (GoogleMapController controller) {
        _controller = controller;
        changeMapStyle();
      },
    );
  }

  void animateToLocation(LatLng location) {
    _controller?.animateCamera(
      CameraUpdate.newLatLng(location),
    );
  }

  double get _screenHeight => MediaQuery.of(context).size.height;

  double get _screenWidth => MediaQuery.of(context).size.width;
}
