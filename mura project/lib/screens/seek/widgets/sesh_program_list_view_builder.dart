import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/pagination.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/credentials.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/unit.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/seek/functions/filters_sorts.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/program/program_view.dart';
import 'package:mura/widgets/sesh/sesh_view.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/toggle_button.dart';

class SeshProgramListViewBuilder extends StatelessWidget {
  const SeshProgramListViewBuilder({
    super.key,
    required this.programId,
    required this.seshId,
    required this.isSesh,
    required this.currentPosition,
    required this.onScrollList,
    required this.wasOpenBeforeScroll,
    required this.onScrollStop,
    required this.seshModeFilters,
    required this.programModeFilters,
    required this.lowIntensitySelected,
    required this.midIntensitySelected,
    required this.highIntensitySelected,
    required this.menSelected,
    required this.womenSelected,
    required this.rangeValues,
    required this.searchController,
    required this.loadPage,
    required this.scrollController,
    this.onTagClick,
    required this.seshProgramService,
  });

  final Function(String value)? onTagClick;
  final bool isSesh;
  final String seshId;
  final String programId;
  final Position? currentPosition;
  final VoidCallback onScrollList;
  final bool wasOpenBeforeScroll;
  final VoidCallback onScrollStop;
  final ToggleButtonList seshModeFilters;
  final ToggleButtonList programModeFilters;
  final bool lowIntensitySelected;
  final bool midIntensitySelected;
  final bool highIntensitySelected;
  final bool menSelected;
  final bool womenSelected;
  final RangeValues rangeValues;
  final TextEditingController searchController;
  final VoidCallback loadPage;
  final ScrollController scrollController;
  final PaginationDataService seshProgramService;

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);
    if (userModel.userId.isEmpty) return SizedBox.shrink();
    return DatabaseWidget(
      databaseCall: _getSeshProgramStream(database),
      isDownloadingMap: true,
      loadingIndicator: _loadingIndicator,
      pageGenerator: (seshProgramData) {
        List seshesProgramsList = _buildSeshProgramsList(seshProgramData);
        final userIds = seshesProgramsList.map<String>((e) => e.author).toList();
        return DatabaseWidget(
          databaseCall: database.getUserInfoStream(userId: userModel.userId),
          loadingIndicator: _loadingIndicator,
          pageGenerator: (userInfoData) {
            UserInfo currentUserInfo = UserInfo.fromMap(userInfoData, userId: userModel.userId);
            return FutureBuilder<bool>(
              future: currentUserInfo.alreadyHaveMaxGoals(userModel.userId),
              builder: (context, snapshot) {
                if (snapshot.data == null) _loadingIndicator;
                bool userAlreadyHaveMaxGoals = snapshot.data ?? false;
                if (isSesh) {
                  _applyFiltersAndSorts(seshesProgramsList, userAlreadyHaveMaxGoals, currentUserInfo, userModel);

                  if (seshesProgramsList.isEmpty) return _noSeshProgramFound;
                  return _listView(seshesProgramsList, isSesh, currentUserInfo);
                }
                return FutureBuilder<List<Map<String, Map<String, dynamic>>>>(
                  future: Future.wait([
                    database.downloadListOfUserInfos(userIds: userIds),
                    database.downloadListOfUserCredentials(userIds: userIds)
                  ]),
                  builder: (context, snapshot) {
                    if (snapshot.data == null) _loadingIndicator;
                    List<Map<String, Map<String, dynamic>>> dataList = snapshot.data ?? [];
                    _setProgramData(dataList, seshesProgramsList);
                    _applyFiltersAndSorts(seshesProgramsList, userAlreadyHaveMaxGoals, currentUserInfo, userModel);

                    if (seshesProgramsList.isEmpty) return _noSeshProgramFound;
                    return _listView(seshesProgramsList, isSesh, currentUserInfo);
                  });
              });
          },
          downloadMethod: DownloadMethod.stream);
      },
      downloadMethod: DownloadMethod.stream);
  }

  Column get _loadingIndicator => Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.max,
      children: [
        LoadingIndicator(),
        Space(),
        TextDisplay(text: "${AppLanguage.downloadingNearby} ${isSesh ? AppConstants.seshes : AppConstants.programs}")
      ],
    );

  _listView(List listToDisplay, bool isSesh, UserInfo currentUserInfo) =>
    NotificationListener<ScrollNotification>(
      onNotification: (scrollNotification) {
        if (scrollNotification is ScrollStartNotification) {
          onScrollList();
        }
        if (scrollNotification is ScrollEndNotification && wasOpenBeforeScroll) {
          onScrollStop();
        }
        return true;
      },
      child: InfiniteScrollListView(
        paginationService: seshProgramService,
        scrollController: scrollController,
        loadingIndicator: _loadingIndicator,
        itemBuilder: (data, index, _) {
          if (isSesh) {
            return SeshView(
              onTagClick: onTagClick!,
              currentPosition: currentPosition,
              sesh: data as Sesh,
              reloadPage: loadPage,
              inSeekScreen: true,
              checklist: currentUserInfo.checklist!,
            );
          }
          return ProgramView(
            onTagClick: onTagClick,
            currentPosition: currentPosition,
            program: data as Program,
            reloadPage: loadPage,
            userInfo: currentUserInfo,
            checklist: currentUserInfo.checklist!,
          );
        }),
    );

  Widget get _noSeshProgramFound => Center(
        child: Column(
          children: [
            Space(spacing: Spacing.xxxlarge),
            Space(spacing: Spacing.xxxlarge),
            TextDisplay(
              text: isSesh ? AppLanguage.noSeshFound : AppLanguage.noProgramFound,
              fontWeight: FontWeight.bold,
              fontSize: FontSize.xlarge),
            TextDisplay(
              text: AppLanguage.applyDifferentFilterByUsingSearchbox,
              fontSize: FontSize.large),
            Spacer(),
          ],
    ));

  Stream _getSeshProgramStream(Database database) {
    double seshSearchRadius = UnitConversions.conversion(UnitType.mi, UnitType.km, 50);
    double programSearchRadius = UnitConversions.conversion(UnitType.mi, UnitType.km, 25);
    double virtualRadius = UnitConversions.conversion(UnitType.mi, UnitType.km, 1000);
    bool isVirtual = programModeFilters.getValue(AppConstants.programModeVirtual);
    if (isSesh) {
      if (seshId.isNotEmpty) {
        return database.downloadSeshStream(seshId);
      }
      return database.searchSeshesStream(center: currentPosition!, radius: seshSearchRadius);
    }
    if (programId.isNotEmpty) {
      return database.downloadProgramStream(programId);
    }
    return database.searchProgramsStream(center: currentPosition!, radius: isVirtual ? virtualRadius : programSearchRadius);
  }

  void _setProgramData(List<Map<String, Map<String, dynamic>>> dataList, List seshesProgramsList) {
    if (dataList.isEmpty) return;
    Map<String, UserInfo> mapOfUserInfos = dataList
        .elementAt(0)
        .map((key, value) => MapEntry(key, UserInfo.fromMap(value)));
    Map<String, dynamic> mapOfUserCredentials = dataList
        .elementAt(1)
        .map((key, value) => MapEntry(key, Credentials.fromMap(value)));
    for (Program program in seshesProgramsList) {
      program.authorUserInfo = mapOfUserInfos[program.author];
      program.authorCredentials = mapOfUserCredentials[program.author];
    }
  }

  List _buildSeshProgramsList(Map<String, dynamic> seshProgramData) {
    final seshProgramContent = seshProgramData[AppConstants.content];
    if (seshId.isNotEmpty && isSesh) {
      Sesh sesh = Sesh.fromMap(seshProgramContent.data());
      sesh.id = seshId;
      sesh.setDistance(currentPosition!);
      return [sesh];
    }
    if (programId.isNotEmpty && !isSesh) {
      Program program = Program.fromMap(seshProgramContent.data());
      program.id = programId;
      program.setDistance(currentPosition!);
      return [program];
    }
    if (seshProgramContent?.isEmpty ?? true) return [];
    List seshProgramList = [];
    for (var element in seshProgramContent) {
      if (element == null) continue;
      final elementData = element.data();
      if (elementData == null) continue;
      if (isSesh) {
        Sesh sesh = Sesh.fromMap(elementData as Map<String, dynamic>);
        sesh.id = element.id;

        sesh.setDistance(currentPosition!);
        seshProgramList.add(sesh);
      } else {
        Program program = Program.fromMap(elementData as Map<String, dynamic>);
        program.id = element.id;
        program.setDistance(currentPosition!);
        if (!program.isDraft && seshProgramList.where((prog) => prog.id == program.id).isEmpty) {
          seshProgramList.add(program);
        }
      }
    }
    return seshProgramList;
  }

  void _applyFiltersAndSorts(List listToDisplay, bool userAlreadyHaveMaxGoals, UserInfo currentUserInfo, UserModel userModel) {
    _applyFilters(listToDisplay);
    _applySorts(listToDisplay, userAlreadyHaveMaxGoals, currentUserInfo, userModel);
    seshProgramService.didChangeDependencies(listToDisplay);
  }

  void _applyFilters(List<dynamic> listToDisplay) => applyFilters(
      listToDisplay: listToDisplay,
      isSesh: isSesh,
      lowIntensitySelected: lowIntensitySelected,
      midIntensitySelected: midIntensitySelected,
      highIntensitySelected: highIntensitySelected,
      menSelected: menSelected,
      womenSelected: womenSelected,
      rangeValues: rangeValues,
      searchController: searchController,
    );

  void _applySorts(List<dynamic> listToDisplay, bool userAlreadyHaveMaxGoals, UserInfo currentUserInfo, UserModel userModel) => applySorts(
      listToDisplay: listToDisplay,
      isSesh: isSesh,
      seshModeFilters: seshModeFilters,
      programModeFilters: programModeFilters,
      userInfo: currentUserInfo,
      userModel: userModel,
      userAlreadyHaveMaxGoals: userAlreadyHaveMaxGoals);
}
