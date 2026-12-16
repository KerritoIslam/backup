import 'dart:async';

import 'package:app_settings/app_settings.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mura/controllers/firebase/pagination.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/seek/widgets/search_filter_tray/search_tray.dart';
import 'package:mura/screens/seek/widgets/search_filter_tray/widgets/filter_tray.dart';
import 'package:mura/screens/seek/widgets/sesh_program_list_view_builder.dart';
import 'package:mura/widgets/animated_bottom_tab_bar.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/dialogs/program_agenda_pu.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/popups/hold_down_info_popup.dart';
import 'package:mura/widgets/popups/info_series_popup.dart';
import 'package:mura/widgets/sesh_dialog_content/sesh_dialog_content.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/toggle_button.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../controllers/firebase/database.dart';
import '../../controllers/location_methods.dart';
import '../../miscellaneous/constants/app_language.dart';
import '../../widgets/pages.dart';
import '../../widgets/program_dialog_content/program_dialog_content.dart';

final RouteObserver<ModalRoute> routeObserver = RouteObserver<ModalRoute>();

class Seek extends StatefulWidget {
  const Seek({super.key, this.seshId, this.programId, this.prefillSearch});
  final String? seshId;
  final String? programId;
  final String? prefillSearch;
  @override
  State<Seek> createState() => _SeekState();
}

class _SeekState extends State<Seek> with RouteAware, SingleTickerProviderStateMixin {
  final Completer<void> _viewBuiltCompleter = Completer<void>();
  bool viewHasLoaded = false;
  bool seshPopUp = false;
  bool seshCheck = false;
  bool programPopUp = false;
  bool programCheck = false;
  bool databaseDownloadCheck = false;
  late Database database;
  late UserModel userModel;
  Position? _currentPosition;
  UserType? _userType;
  int _currentTab = 0;
  bool _showAddButton = true;
  TrayPosition _filterTrayPosition = TrayPosition.closed;
  bool _wasOpenBeforeScroll = false;
  final double _seshFilterTrayHeight = 150;
  final double _programFilterTrayHeight = 185;
  final double _programSearchTrayHeight = 90;
  double _trayClosedHeight = 47;
  RangeValues? _rangeValues;
  double _minAge = AppConstants.nonMinorMinAge;
  double _maxAge = AppConstants.maximumAge;
  bool _womenSelected = true;
  bool _menSelected = true;
  bool _lowIntensitySelected = false;
  bool _midIntensitySelected = false;
  bool _highIntensitySelected = false;
  final ToggleButtonList _seshModeFilters = Sesh.seshModeFilters;
  final ToggleButtonList _programModeFilters = Program.programModeFilters;
  Program? newProgram;
  Sesh? newSesh;
  EdgeInsetsGeometry containerMargin =
      EdgeInsets.symmetric(vertical: Dimensions.NORMAL_MARGIN, horizontal: Dimensions.SLIM_MARGIN);
  bool filterIconVisible = true;
  bool? _isGroupProgram;
  late UserInfo currentUserInfo;
  final GlobalKey<MainPopUpContentState> _spuKey = GlobalKey<MainPopUpContentState>();
  late final ScrollController _seshScrollController;
  late final ScrollController _programScrollController;
  late final TabController _tabController;
  late final TextEditingController _searchController;
  late final ValueNotifier<bool> _pressNotifier;

  bool checklistItemsleft = false;
  late StreamSubscription<Position?> positionStream;
  late final PaginationDataService _programService;
  late final PaginationDataService _seshService;


  @override
  initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _seshService = PaginationDataService(data: [], itemsPerPage: 30);
    _programService = PaginationDataService(data: [], itemsPerPage: 20);
    _searchController = TextEditingController();
    _pressNotifier = ValueNotifier<bool>(false);
    _seshScrollController = ScrollController();
    _programScrollController = ScrollController();
    if (widget.prefillSearch != null) {
      _searchController.text = widget.prefillSearch!;
    }
    _seshScrollController.addListener(_scrollListener);
    _programScrollController.addListener(_scrollListener);

    positionStream = LocationMethods.locationStream().listen((Position? position) {
      if (position != null && mounted) {
        if (_currentPosition != null &&
            (Geolocator.distanceBetween(_currentPosition!.latitude, _currentPosition!.longitude,
                    position.latitude, position.longitude) <
                2)) {
          return;
        } else {
          setState(() {
            _currentPosition ??= position;
          });
        }
      }
    });
    currentUserInfo = UserInfo();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      userModel = UserModel.of(context);
      database.downloadUserInfo(userId: userModel.userId).then((userInfoSnap) {
          currentUserInfo = UserInfo.fromSnapshot(userInfoSnap);
        });
      routeObserver.subscribe(this, ModalRoute.of(context)!);
      _viewBuiltCompleter.complete();
      if(widget.programId != null){
        await database.downloadUserInfo(userId: userModel.userId).then((userInfoSnap) {
          currentUserInfo = UserInfo.fromSnapshot(userInfoSnap);
          programAgendaSlidingPopUp(context, programId: widget.programId);
        });
      }
    });
  }

  @override
  void didPushNext() {
    if (mounted) {
      setState(() => _filterTrayPosition = TrayPosition.closed);
    }
    super.didPushNext();
  }

  @override
  dispose() {
    _searchController.dispose();
    _seshService.dispose();
    _programService.dispose();
    _tabController.dispose();
    positionStream.cancel();
    _pressNotifier.dispose();
    _seshScrollController.dispose();
    _programScrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    _viewBuiltCompleter.future.then((_) async {
      if (!viewHasLoaded) {
        viewHasLoaded = true;
        await Future.delayed(Duration(seconds: 0));
        UserInfo currentUserInfo = UserInfo();
        if (!databaseDownloadCheck) {
          Future.delayed(Duration(seconds: 0), () async {
            if (_currentTab == 0) {
              databaseDownloadCheck = true;
              DocumentSnapshot snapshot = await database.downloadUserInfo(userId: userModel.userId);
              currentUserInfo = UserInfo.fromSnapshot(snapshot);
              seshCheck = currentUserInfo.infoSeries?.sesh ?? false;
              if (seshCheck == false && seshPopUp == false) {
                seshPopUp = true;
                InfoSeriesPopup.showSeshPopUp(context, currentUserInfo, database);
              }
            } else {
              databaseDownloadCheck = true;
              DocumentSnapshot snapshot = await database.downloadUserInfo(userId: userModel.userId);
              currentUserInfo = UserInfo.fromSnapshot(snapshot);
              programCheck = currentUserInfo.infoSeries?.program ?? false;
              if (programCheck == false && programPopUp == false) {
                programPopUp = true;
                InfoSeriesPopup.showProgramPopUp(context, currentUserInfo, database, userModel);
              }
            }
          });
        }
      }
    });
    super.didChangeDependencies();
  }

  _confirmShowPreambleChild(int tabIndex) {
    _currentTab = tabIndex;
    if (tabIndex != 1 && !_showAddButton) {
      setState(() {
        _showAddButton = true;
      });
    } else if (tabIndex == 1 && _showAddButton) {
      setState(() {
        _showAddButton = _userType?.isProvider ?? false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    newProgram ??= Program.InitializeDraft(userModel);
    newSesh ??= Sesh.InitializeDraft(userModel.userId);

    if (_rangeValues == null) _getRangeValues;

    _userType ??= (userModel.accountType);
    // user _currentTab to find out if on sesh(0) or program(1)
    if (_currentTab == 1) {
      viewHasLoaded = false;
      databaseDownloadCheck = false;
    }
    
    return Scaffold(
      body: Stack(
        children: [
          GestureDetector(
            onLongPressStart: (details) {
              _pressNotifier.value = true;
            },
            onLongPressEnd: (details) {
              _pressNotifier.value = false;
            },
            onVerticalDragStart: (details) {
              _pressNotifier.value = true;
            },
            onVerticalDragEnd: (details) {
              _pressNotifier.value = false;
            },
            child: TabbedPage(
              initialTabIndex: widget.programId != null ? 1 : 0,
              tabController: _tabController,
              title: AppLanguage.seek,
              onAppbarTap: () => (_tabController.index == 0 ? _seshScrollController : _programScrollController)
                          .animateTo(0, duration: Durations.long2, curve: Curves.easeInOut),
              tabHandler: _confirmShowPreambleChild,
              rightAction: _showAddButton ? RightAction.add : RightAction.none,
              secondAction: SecondAction.none,
              onRightAction: () => _addNewSeshProgram(_currentTab == 0),
              padding: EdgeInsets.only(top: 0),
              overlineTitle: false,
              overlineOnSwipeDown: () => setState(() => _filterTrayPosition = TrayPosition.open),
              overlineOnSwipeUp: () => setState(() => _filterTrayPosition = TrayPosition.closed),
              tabTitles: List.generate(2, (index) => Tab(height: 0, text: "")),
              preambleContent: Padding(
                padding: EdgeInsets.symmetric(
                    vertical: Dimensions.NORMAL_MARGIN, horizontal: Dimensions.SLIM_MARGIN),
                child: _searchFilterTray,
              ),
              tabHeight: 0,
              tabContent: [
                if (_currentPosition != null) ...[
                  _futureBuilder(true, _seshService),
                  _futureBuilder(false, _programService) 
                ] else ...[
                  _turnOnLocation(context, true),
                  _turnOnLocation(context, false),
                ]
              ],
              tabHighlightColor:
                  _filterTrayPosition == TrayPosition.open ? AppColors.transparent : null,
            ),
          ),
          _searchFilterTrayExpanded,
          AnimatedBottomTabBar(
            tabController: _tabController,
            pressNotifier: _pressNotifier,
            scrollControllers: [_seshScrollController, _programScrollController],
            onTap: (value) {},
            tabList: const [
              Tab(text: AppLanguage.upcomingSesh),
              Tab(
                child: HoldDownInfoPU(
                  logoTitle: AppLanguage.dash,
                  explanation: AppLanguage.dash,
                  child: Text(AppLanguage.program),
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  Widget get _searchFilterTrayExpanded => SafeArea(
      child: AnimatedContainer(
          duration: Duration(milliseconds: 400),
          height: _filterTrayPosition == TrayPosition.open ? _programFilterTrayHeight : 0,
          child: FilterTrayContent(
              isSesh: _currentTab == 0,
              trayHeight: _filterTrayPosition == TrayPosition.open
                  ? (_currentTab == 0 ? _seshFilterTrayHeight : _programFilterTrayHeight)
                  : 0,
              trayPosition: _filterTrayPosition,
              onSlideDown: _onSearchSlideDown,
              closeTrayOnTap: () => setState(() {
                    _filterTrayPosition = TrayPosition.closed;
                  }),
              lowIntensitySelected: _lowIntensitySelected,
              midIntensitySelected: _midIntensitySelected,
              highIntensitySelected: _highIntensitySelected,
              onTapWomenFilter: () => setState(() => _womenSelected = !_womenSelected),
              womenSelected: _womenSelected,
              onTapMenFilter: () => setState(() => _menSelected = !_menSelected),
              menSelected: _menSelected,
              currLocation: _currentPosition,
              onLocationSelected: (position) => setState(() => _currentPosition = position),
              onRangeChange: (RangeValues values) => setState(() => _rangeValues = values),
              rangeValues: _rangeValues!,
              minRange: _minAge,
              maxRange: _maxAge,
              modeFiltersOnPressed: (String key) => _modeFiltersOnPressed(key),
              modeFilters: _currentTab == 0 ? _seshModeFilters : _programModeFilters)),
    );

  Widget get _searchFilterTray => SearchTray(
      isSesh: _currentTab == 0,
      trayClosedHeight: _trayClosedHeight,
      trayOpenHeight: _programSearchTrayHeight,
      screenWidth: _screenWidth,
      trayPosition: _filterTrayPosition,
      onSlideDown: _onSearchSlideDown,
      onSlideUp: () => _filterTrayPosition == TrayPosition.open
          ? setState(() => _filterTrayPosition = TrayPosition.closed)
          : null,
      searchController: _searchController,
      onTapLowIntensityFilter: () => setState(() => _lowIntensitySelected = !_lowIntensitySelected),
      lowIntensitySelected: _lowIntensitySelected,
      onTapMidIntensityFilter: () => setState(() => _midIntensitySelected = !_midIntensitySelected),
      midIntensitySelected: _midIntensitySelected,
      onTapHighIntensityFilter: () =>
          setState(() => _highIntensitySelected = !_highIntensitySelected),
      highIntensitySelected: _highIntensitySelected,
      filterIconVisible: filterIconVisible,
    );

  void _onSearchSlideDown() {
    _filterTrayPosition == TrayPosition.closed
        ? setState(() => _filterTrayPosition = TrayPosition.open)
        : null;
  }

  void _modeFiltersOnPressed(String key) {
    if (_currentTab == 0) {
      if (key == AppConstants.seshModeEvent || key == AppConstants.seshModeFundraiser) {
        AppMethods.showToast(context, message: AppLanguage.unavailable);
      } else {
        setState(() {
          bool newValue = !_seshModeFilters.getValue(key);
          _seshModeFilters.setValue(key, newValue);
          for (var e in _seshModeFilters.list) {
            if (e.key != key) _seshModeFilters.setValue(e.key, false);
          }
        });
      }
    } else {
      setState(() {
        bool newValue = !_programModeFilters.getValue(key);
        _programModeFilters.setValue(key, newValue);
        if (key == AppConstants.programModePersonal && newValue) {
          _programModeFilters.setValue(AppConstants.programModeGroup, false);
        }
        if (key == AppConstants.programModeGroup && newValue) {
          _programModeFilters.setValue(AppConstants.programModePersonal, false);
        }
      });
    }
  }

  Widget _turnOnLocation(context, isSesh) {
    return FutureBuilder(
        future: Geolocator.isLocationServiceEnabled(),
        builder: (context, snapshot) {
          LocationMethods.currentPosition(context).then((value) {
            if (mounted) {
            setState(() {
                _currentPosition = value;
              });
            }
          });
          return Center(
              child: snapshot.hasData && snapshot.data == false
                  ? Padding(
                      padding: EdgeInsets.symmetric(horizontal: Dimensions.LARGE_MARGIN),
                      child: Column(
                        children: [
                          Space(
                            spacing: Spacing.xxxlarge,
                          ),
                          Space(
                            spacing: Spacing.xxxlarge,
                          ),
                          RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(children: [
                                TextSpan(
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () => AppSettings.openAppSettings(
                                          type: AppSettingsType.location),
                                    text: AppLanguage.turnOn,
                                    style: TextStyle(
                                      decoration: TextDecoration.underline,
                                      fontWeight: FontWeight.bold,
                                      fontSize: FontSize.xlarge.fontSize,
                                      fontFamily: FontFamily.primary.name,
                                      color: FontColor.hyperlink.color,
                                    )),
                                TextSpan(
                                    text: isSesh
                                        ? AppLanguage.turnOnLocationSesh
                                        : AppLanguage.turnOnLocationProgram,
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: FontSize.xlarge.fontSize,
                                        fontFamily: FontFamily.primary.name,
                                        color: FontColor.primary.color)),
                              ])),
                          Spacer(),
                        ],
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.max,
                      children: const [
                        LoadingIndicator(),
                        Space(),
                        TextDisplay(text: AppLanguage.gettingDeviceLocation)
                      ],
                    ));
        });
  }

  Widget _futureBuilder(bool isSesh, PaginationDataService service) => SeshProgramListViewBuilder(
      programId: widget.programId ?? "",
      seshId: widget.seshId ?? "",
      seshProgramService: service,
      onTagClick: (value) => _searchController.text = value,
      scrollController: isSesh ? _seshScrollController : _programScrollController,
      currentPosition: _currentPosition,
      isSesh: isSesh,
      onScrollList: () => setState(() {
          _wasOpenBeforeScroll = _filterTrayPosition == TrayPosition.open;
          _filterTrayPosition = TrayPosition.closed;
        }),
      onScrollStop: () {},
      wasOpenBeforeScroll: _wasOpenBeforeScroll,
      lowIntensitySelected: _lowIntensitySelected,
      midIntensitySelected: _midIntensitySelected,
      highIntensitySelected: _highIntensitySelected,
      menSelected: _menSelected,
      womenSelected: _womenSelected,
      rangeValues: _rangeValues!,
      searchController: _searchController,
      seshModeFilters: _seshModeFilters,
      programModeFilters: _programModeFilters,
      loadPage: () => setState(() {}),
    );

  void _addNewSeshProgram(bool isSesh) {
    if (isSesh) {
      _seshDialogContent;
    } else {
      _programDialogContent;
    }
  }

  void get _programDialogContent {
    SlidingPopUp.slidingPopUpBottom(context,
        key: _spuKey,
        height: SlidingPopUpHeight.almostFull,
        title: _getSlidingPUTitle,
        child: ProgramEditCreateDialogContent(newProgram!,
            saveTempData: (Program updatedProgram) => newProgram = updatedProgram,
            onDone: (Program program) async => await _onProgramSaved(program),
            onIsGroupChange: (bool isGroup) {
              setState(() => _isGroupProgram = isGroup);
              _spuKey.currentState?.setTitle(_getSlidingPUTitle);
            }));
  }

  void get _seshDialogContent {
    checklistItemsleft = (currentUserInfo.checklist?.getFalseCount() ?? 0) > 0;

    if (checklistItemsleft) {
      AppMethods.showToast(context, message: AppLanguage.checklistIncomplete);
    } else {
      SlidingPopUp.slidingPopUpBottom(context,
          key: _spuKey,
          height: SlidingPopUpHeight.almostFull,
          title: AppLanguage.newSesh,
          child: Expanded(
            child: SeshDialogContent(
              newSesh!,
              saveTempData: (Sesh updatedSesh) => newSesh = updatedSesh,
              onDone: (Sesh sesh) => _onSeshSaved(sesh),
            ),
          ));
    }
  }

  Future<void> _onSeshSaved(Sesh sesh) async {
    AppDialog.loadingDialog(context);
    sesh.calculateAndSetRecurrenceStartAndEndDateTime();
    sesh.nextOccurenceDateTime = sesh.calenderStartTime;
    await database.uploadNewSesh(sesh.toMap(), userModel.firstName, _currentPosition, sesh.title)
    .then((seshId) {
      sesh.chatId = seshId.chatId;
      sesh.id = seshId.seshId;

      newSesh = Sesh.InitializeDraft(userModel.userId);

      Navigator.pop(context);
      Navigator.pop(context);

      Navigation.goToSeshScreens(context,
          showPopUpOnEnter: () => AppDialog.messageDialog(context,
              message: AppLanguage.seshOgaMessage, fontSize: FontSize.large),
          sesh: sesh);
    });

  }

  Future _onProgramSaved(Program program) async {
    if (program.isGroup ?? false) {
      program.nextOccurenceDateTime = program.nextOccurrenceStartTime();
    }
    Map<String, dynamic> uploadedProgramMap =
        await database.uploadNewProgram(program, userModel.firstName, _currentPosition!);
    Program uploadedProgram = Program.fromMap(uploadedProgramMap);
    _popLoadingIndicatorAndForm();
    setState(() => _filterTrayPosition = TrayPosition.closed);
    Navigation.goToProgramScreens(context,
        currentPosition: _currentPosition!,
        program: uploadedProgram,
        onReturnPop: (() => newProgram = Program.InitializeDraft(userModel)),
        showPopUpOnEnter: () => AppDialog.messageDialog(context,
            message: AppLanguage.programPostCreationPopUpMessage, fontSize: FontSize.large));
  }

  void _popLoadingIndicatorAndForm() {
    Navigator.pop(context);
    Navigator.pop(context);
  }

  void _scrollListener() {
    if (_tabController.index == 0) {
      if (_seshScrollController.position.userScrollDirection == ScrollDirection.reverse) {
        setState(() {
          _trayClosedHeight = 0;
          containerMargin = EdgeInsets.zero;
          filterIconVisible = false;
          FocusScope.of(context).unfocus();
        });
      }
      if (_seshScrollController.position.userScrollDirection == ScrollDirection.forward) {
        setState(() {
          _trayClosedHeight = 47;
          filterIconVisible = true;
          containerMargin = EdgeInsets.symmetric(
              vertical: Dimensions.NORMAL_MARGIN, horizontal: Dimensions.SLIM_MARGIN);
        });
      }
    } else {
      if (_programScrollController.position.userScrollDirection == ScrollDirection.reverse) {
        setState(() {
          _trayClosedHeight = 0;
          containerMargin = EdgeInsets.zero;
          filterIconVisible = false;
          FocusScope.of(context).unfocus();
        });
      }
      if (_programScrollController.position.userScrollDirection == ScrollDirection.forward) {
        setState(() {
          _trayClosedHeight = 47;
          filterIconVisible = true;
          containerMargin = EdgeInsets.symmetric(
              vertical: Dimensions.NORMAL_MARGIN, horizontal: Dimensions.SLIM_MARGIN);
        });
      }
    }
  }

  void get _getRangeValues {
    setState(() {
      if (userModel.isMinor) {
        _minAge = AppConstants.minimumAge;
        _maxAge = AppConstants.minorMaxAge;
      }
      _rangeValues = RangeValues(_minAge, _maxAge);
    });
  }

  String get _getSlidingPUTitle => _isGroupProgram == null
      ? AppLanguage.newProgram
      : _isGroupProgram!
          ? AppLanguage.groupProgram
          : AppLanguage.personalProgram;

  double get _screenWidth => MediaQuery.of(context).size.width;
}
