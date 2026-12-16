import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/main_screen_content/main_screen_content.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/popups/info_series_popup.dart';

enum ProfileVideoStudyType { video, study }

class VideoStudyContent extends StatefulWidget {
  const VideoStudyContent({
    super.key,
    required this.videoStudyType,
    required this.userInfo,
    this.pressNotifier,
    this.isProgram = false,
    this.programVideoStudyIds,
    this.program,
    this.programAuthorId,
    this.onDeleteRemoveVideoStudy,
    this.onAddVideoStudy,
    this.scrollController,
    this.initialSearchQuery, 
  });

  final ProfileVideoStudyType videoStudyType;
  final UserInfo userInfo;
  final bool isProgram;
  final Program? program;
  final List<String>? programVideoStudyIds;
  final String? programAuthorId;
  final Function(String)? onDeleteRemoveVideoStudy;
  final Function(String)? onAddVideoStudy;
  final String? initialSearchQuery;
  final ScrollController? scrollController;
  final ValueNotifier<bool>? pressNotifier;

  @override
  State<VideoStudyContent> createState() => _VideoStudyContentState();
}

class _VideoStudyContentState extends State<VideoStudyContent> {
  final Completer<void> _viewBuiltCompleter = Completer<void>();

  late Database database;
  late UserModel userModel;
  final List _newAddedList = [];
  final List _newEditedList = [];
  final List _newremovedList = [];

  bool studyPopUp = false;
  bool studyCheck = false;
  bool databaseDownloadCheck = false;
  bool videoCheck = false;
  bool videoPopUp = false;
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _viewBuiltCompleter.complete());
    super.initState();
  }

  @override
  void didChangeDependencies() {
    _viewBuiltCompleter.future.then((_) async {
      UserInfo currentUserInfo = UserInfo();
      if (!databaseDownloadCheck) {
        databaseDownloadCheck = true;
        DocumentSnapshot snapshot = await database.downloadUserInfo(userId: userModel.userId);
        currentUserInfo = UserInfo.fromSnapshot(snapshot);
      }
      Future.delayed(Duration(seconds: 1), () {
        if (widget.videoStudyType == ProfileVideoStudyType.study){
          studyCheck = currentUserInfo.infoSeries?.study ?? false;
          if (studyCheck == false && studyPopUp == false) {
            studyPopUp = true;
            InfoSeriesPopup.showStudyPopUp(context, currentUserInfo, database, userModel);
          }
        } else {
          videoCheck = currentUserInfo.infoSeries?.video ?? false;
          if (videoCheck == false && videoPopUp == false) {
            videoPopUp = true;
            InfoSeriesPopup.showVideoPopUp(context, currentUserInfo, database, userModel);
          }
        }
      });
    });
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    bool isVideo = widget.videoStudyType == ProfileVideoStudyType.video;
    if (widget.isProgram) {
      return FutureBuilder<Map<String, Map<String, dynamic>>>(
        future: widget.videoStudyType == ProfileVideoStudyType.video
          ? database.downloadListOfVideos(videoIds: {widget.programAuthorId!: widget.programVideoStudyIds!})
          : database.downloadListOfStudys(studyIds: {widget.programAuthorId!: widget.programVideoStudyIds!}),
        builder: (context, snapshot) => snapshot.hasData 
          ? _pageGenerator(snapshot.data ?? {})
          : LoadingIndicator()
      );
    }
    return DatabaseWidget(
      databaseCall: isVideo
          ? database.downloadUserProfileVideos(userId: widget.userInfo.userId, method: DownloadMethod.stream)
          : database.downloadUserStudys(userId: widget.userInfo.userId, method: DownloadMethod.stream),
      pageGenerator: _pageGenerator,
      downloadMethod: DownloadMethod.stream,
      isDownloadingCollection: true,
    );
  }

  Widget _pageGenerator(Map<String, dynamic> rawData) {
    return FutureBuilder(
        future: database.downloadUserPrograms(progUserId: widget.isProgram ? widget.programAuthorId! : widget.userInfo.userId),
        builder: (context, snapshot) => !snapshot.hasData 
           ? LoadingIndicator()
           : _mainContent(_getPrograms(snapshot), _getVideoStudyList(rawData)));
  }

  Widget _mainContent(List<Program> programsList, List<Map<String, dynamic>> videoStudyList) => MainVideoStudyScreenContent(
        profileVideoStudyType: widget.videoStudyType,
        fullVideoStudyList: videoStudyList,
        isProgram: widget.isProgram,
        onDeleteRemoveVideoStudy: _onDelete,
        program: widget.program,
        userInfo: widget.userInfo,
        pressNotifier: widget.pressNotifier,
        scrollController: widget.scrollController,
        addVideoStudyToList: _onAdd,
        editVideoStudyInList: (Map<String, dynamic> video) {
          setState(() {
            int vidIndex =
                _newEditedList.indexWhere((vid) => vid[AppConstants.id] == video[AppConstants.id]);
            if (vidIndex == -1) {
              _newEditedList.add(video);
            } else {
              _newEditedList[vidIndex] = video;
            }
          });
        },
        programsList: programsList,
        initialSearchQuery: widget.initialSearchQuery,
      );

  void _onAdd(Map<String, dynamic> videoStudy) async {
    setState(() {
      int vidIndex =
      _newAddedList.indexWhere((vid) => vid[AppConstants.id] == videoStudy[AppConstants.id]);
      if (vidIndex == -1) {
        _newAddedList.add(videoStudy);
      } else {
        _newAddedList[vidIndex] = videoStudy;
      }
    });
    if (widget.onAddVideoStudy != null) widget.onAddVideoStudy!(videoStudy[AppConstants.id]);
  }

  void _onDelete(String videoStudyId) async {
    setState(() {
      // _fullList.removeWhere((e) => e[AppConstants.id] == videoStudyId);
      if (!_newremovedList.contains(videoStudyId)) {
        _newremovedList.add(videoStudyId);
      }
    });
    if (widget.onDeleteRemoveVideoStudy != null) widget.onDeleteRemoveVideoStudy!(videoStudyId);
  }

  List<Map<String, dynamic>> _getVideoStudyList(Map<String, dynamic> rawData) {
    List<Map<String, dynamic>> videoStudyList = [];
    if (widget.isProgram) {
      if (rawData.isNotEmpty) rawData.forEach((key, value) => videoStudyList.add(value));
    } else {
      videoStudyList = rawData[AppConstants.content] ?? [];
    }
    if (_newAddedList.isNotEmpty) {
      final videoIds = videoStudyList.map((e) => e[AppConstants.id]);
      final newAddedCopy = _newAddedList;
      for (var vbe in _newAddedList) {
        if (videoIds.contains(vbe[AppConstants.id])) {
          newAddedCopy.remove(vbe);
        } else {
          videoStudyList.add(vbe);
        }
      }
    }
    if (_newEditedList.isNotEmpty) {
      for (var vbe in _newEditedList) {
        int vidIndex =
        _newEditedList.indexWhere((vid) => vid[AppConstants.id] == vbe[AppConstants.id]);
        if (vidIndex == -1) {
          videoStudyList.add(vbe);
        } else {
          videoStudyList[vidIndex] = vbe;
        }
      }
    }
    if (_newremovedList.isNotEmpty) {
      videoStudyList.removeWhere((element) => _newremovedList.contains(element[AppConstants.id]));
    }
    return videoStudyList;
  }

  List<Program> _getPrograms(snapshot) {
    var rawMap = (DatabaseCleaningMethods.purifyDatabaseQuerySnapshot(snapshot.data));
    List<Program> programsList = [];
    rawMap.forEach((key, value) {
      Program program = Program.fromMap(value);
      program.id = key;
      programsList.add(program);
    });
    return programsList;
  }
}
