import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:mura/controllers/app_preferences.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/pagination.dart';
import 'package:mura/controllers/firebase/storage.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/main.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/fave.dart';
import 'package:mura/objects/report.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/objects/folder.dart';
import 'package:mura/objects/recent_read_view.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/video_study_content.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/add_study_video_to_program.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/blocked_function.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_list_grid_view/study_view.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/main_screen_content/top_section/layout_folder_section/layout_folder_section.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/main_screen_content/top_section/top_section.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/video_view/video_view.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/sesh_program_chat_title_bar.dart';
import 'package:mura/widgets/checkbox.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/dialogs/bcast_dialog.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/dialogs/report_dialog.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/objects/chat_message.dart';

enum ProfileVideoStudysSort { recent, helpful, viewed, comments, questions }

enum ProfileVideoStudyNonIdFolderFilter {
  all,
  recentlyViewed,
  unassigned,
  private,
  public
}

enum ProfileVideoStudysLayout { list, grid }

class MainVideoStudyScreenContent extends StatefulWidget {
  const MainVideoStudyScreenContent(
      {super.key,
      required this.profileVideoStudyType,
      required this.fullVideoStudyList,
      required this.userInfo,
      this.pressNotifier,
      this.isProgram = false,
      this.program,
      this.onDeleteRemoveVideoStudy,
      required this.addVideoStudyToList,
      required this.editVideoStudyInList,
      required this.programsList,
      this.scrollController,
      this.initialSearchQuery});

  final ProfileVideoStudyType profileVideoStudyType;
  final List<Map<String, dynamic>> fullVideoStudyList;
  final UserInfo userInfo;
  final String? initialSearchQuery;
  final bool isProgram;
  final Program? program;
  final Function(String)? onDeleteRemoveVideoStudy;
  final Function(Map<String, dynamic>)? addVideoStudyToList;
  final Function(Map<String, dynamic>)? editVideoStudyInList;
  final List<Program> programsList;
  final ScrollController? scrollController;
  final ValueNotifier<bool>? pressNotifier;

  @override
  State<MainVideoStudyScreenContent> createState() =>
      _MainVideoStudyScreenContentState();
}

class _MainVideoStudyScreenContentState
    extends State<MainVideoStudyScreenContent> {
  
  String _searchQuery = "";
  ProfileVideoStudysSort _sortMode = ProfileVideoStudysSort.recent;
  ProfileVideoStudyNonIdFolderFilter? _nonIdFolderFilter =
      ProfileVideoStudyNonIdFolderFilter.all;
  String? _folderIdFilter;
  bool _multiSelectMode = false;
  List<VideoStudy> _selectedVideoStudys = [];
  List<bool> _videoRebuilds = [];

  late Database database;
  late UserModel userModel;
  bool _profileBelongsToUser = false;
  List<StudyPost> _userFavedStudyPosts = [];
  List<RecentReadView> _recentlyViewedVideoStudys = [];
  late final ScrollController _scrollController;
  late final ValueNotifier<ProfileVideoStudysLayout> _layoutNotifier;
  late final PaginationDataService _videoStudyPagination;

  @override
  void initState() {
    _scrollController = widget.scrollController ?? ScrollController();
    _videoStudyPagination = PaginationDataService(data: [], itemsPerPage: 15);
    _layoutNotifier = ValueNotifier<ProfileVideoStudysLayout>(ProfileVideoStudysLayout.list);
    database = Database(userId: widget.userInfo.userId);
    _searchQuery = widget.initialSearchQuery ?? "";
    _getSortFilterAppPrefs();
    // Used for study references
    if (widget.profileVideoStudyType == ProfileVideoStudyType.study &&
        !widget.isProgram) {
      _downloadUserFavedStudys();
    }
    _downloadRecentlyViewedVideoStudys();
    super.initState();
  }

  @override
  void dispose() {
    if (widget.scrollController == null) {
      _scrollController.dispose();
    }
    _layoutNotifier.dispose();
    _videoStudyPagination.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    _profileBelongsToUser =
        widget.isProgram ? false : widget.userInfo.userId == userModel.userId;
    _runAllSortFilters();
    return Column(
      children: [
        Space(),
        if (widget.isProgram) SeshProgramChatTitleBar(
            isSesh: false, 
            seshProgram: widget.program, 
            currentUserInfo: widget.userInfo, 
            currentUserIsChatCreator: widget.program!.author == widget.userInfo.userId, 
            seshProgramChatId: widget.program!.chatId ?? ""),
        TopProfileVideoStudySearchUploadSection(
          initialSearchQuery: widget.initialSearchQuery,
          userInfo: widget.userInfo,
          profileVideoStudyType: widget.profileVideoStudyType,
          profileBelongsToUser: _profileBelongsToUser,
          onSearchQueryChanged: (String value) =>
              setState(() => _searchQuery = value),
          onVideoStudyUpload: (dynamic newVideoStudy, bool changed) =>
              _onVideoStudyUpload(newVideoStudy, changedImage: changed),
          selectedSortMode: _sortMode,
          onTapSortTag: _onTapSortMode,
          isProgram: widget.isProgram,
          layoutNotifier: _layoutNotifier,
          onTapLayoutIcon: _onTapLayoutIcon,
          allUserStudys:
              widget.profileVideoStudyType == ProfileVideoStudyType.study
                  ? widget.fullVideoStudyList.map((json) => StudyPost.fromMap(json)).toList()
                  : null,
          userFavedStudys: _userFavedStudyPosts,
        ),
        if (!widget.isProgram)
          ProfileVideoStudysLayoutFolderSection(
            isProgram: widget.isProgram,
            layoutNotifier: _layoutNotifier,
            userInfo: widget.userInfo,
            onFilterFolderIdSelect: (String folderId) =>
                _onFilterFolderIdSelect(folderId),
            onFilterFolderNonIdSelect:
                (ProfileVideoStudyNonIdFolderFilter filter) =>
                    _onFilterFolderNonIdSelect(filter),
            sortedByFolderName: _sortedByFolderName,
            onTapLayoutIcon: (ProfileVideoStudysLayout layout) =>
                _onTapLayoutIcon(layout),
            profileVideoStudyType: widget.profileVideoStudyType,
            recentlyViewedVideoStudys: _recentlyViewedVideoStudys,
          ),
        Expanded(
          child: InfiniteScrollListGridToggelView<VideoStudy>(
            paginationService: _videoStudyPagination,
            isGridNotifier: _layoutNotifier,
            isGridvalueModifier: (value) => value == ProfileVideoStudysLayout.grid,
            emptyListWidget: _noVideoStudyFound,
            scrollController: _scrollController,
            itemBuilder: (data, index, _) {
              return Column(
                children: [
                  widget.profileVideoStudyType == ProfileVideoStudyType.video
                      ? _videoView(data, index)
                      : _studyView(data, index),
                  if (_multiSelectMode)
                    MuraCheckbox(
                      checked: _selectedVideoStudys.contains(data),
                      onChanged: () => setState(() {
                          if (_selectedVideoStudys.contains(data)) {
                            _selectedVideoStudys.remove(data);
                          } else {
                            _selectedVideoStudys.add(data);
                          }
                        }),
                      type: CheckboxType.square,
                    )
                  ],
                );
            }),
        ),
        if (_multiSelectMode) ...[
          if (!widget.isProgram) ...[
            GlassContainer(
              opacity: 1,
              noGradient: true,
              height: MediaQuery.of(context).size.height * .25,
              child: AddStudyVideoToProgramDialog(
                currentUserId: userModel.userId,
                onSaveTap: _addToProgramOnSaveTap,
                onCancelTap: _onCancelTap,
                programsList: widget.programsList,
              ),
            )
          ] else ...[
            Container(
              margin: EdgeInsets.only(
                  bottom: MediaQuery.of(context).size.height * .05),
              child: Row(
                children: [
                  Space(spacing: Spacing.large),
                  Expanded(
                    child: BaseButton(
                      text: AppLanguage.remove,
                      onTap: _onRemoveFromProgramTap,
                    )),
                  Space(),
                  Expanded(
                    child: CancelButton(onTap: _onCancelTap),
                  ),
                  Space(spacing: Spacing.large),
                ],
              ),
            )
          ]
        ]
      ],
    );
  }

  Widget get _noVideoStudyFound {
    return Center(
        child: Center(
            child: Column(
      children: [
        Space(spacing: Spacing.xxxlarge),
        Space(spacing: Spacing.xxxlarge),
        TextDisplay(
          text: _searchQuery != ""
              ? widget.profileVideoStudyType == ProfileVideoStudyType.video
                  ? AppLanguage.noVideoFound
                  : AppLanguage.noStudyFound
              : _nonIdFolderFilter == ProfileVideoStudyNonIdFolderFilter.all
                  ? _profileBelongsToUser
                      ? widget.profileVideoStudyType ==
                              ProfileVideoStudyType.video
                          ? AppLanguage.youHaventUploadedAVideo
                          : AppLanguage.youHaventCreatedAStudy
                      : widget.profileVideoStudyType ==
                              ProfileVideoStudyType.video
                          ? AppLanguage.specialistHasntUploadedAVideo
                          : AppLanguage.specialistHasntCreatedAStudy
                  : AppLanguage.folderIsEmpty,
          fontWeight: FontWeight.bold,
          fontSize: FontSize.xlarge,
        ),
        Spacer(),
      ],
    )));
  }

  Widget _videoView(VideoStudy data, int index) => VideoView(
      index: index,
      key: UniqueKey(),
      video: data as Video,
      layout: _layoutNotifier.value,
      isProgram: widget.isProgram,
      onDelete: () => _deleteRemoveVideoStudy(data),
      onFaved: (bool wasFaved) => _onFave(wasFaved, data),
      onRemoveFromProgram: () => setState(() {
            _multiSelectMode = true;
          }),
      onAddToProgram: () => setState(() {
            widget.pressNotifier?.value = true;
            _multiSelectMode = true;
          }),
      isFaved: widget.userInfo.favesList
              ?.indexWhere((e) => e == data.id) !=
          -1,
      userInfo: widget.userInfo,
      onVideoStudyUpload: (Video video) =>
          _onVideoStudyUpload(video, isEdit: true),
      isLocked: isVideoStudyLockedForUser(
        programsList: widget.programsList,
        videoStudy: data,
        userModel: userModel,
      ),
      onTapHelpful: () => _onTapHelpful(data),
      onTapUnHelpful: () => _onTapUnHelpful(data),
      onTapFave: () => _onTapFave(data),
      onTapBcast: () => _onTapBcast(data),
      onTapReport: () => _onTapReport(data),
      rebuild: index >= _videoRebuilds.length ? false : _videoRebuilds[index],
      afterRebuild: () => _videoRebuilds[index] = false,
      programsList: widget.programsList);

  Widget _studyView(VideoStudy data, int index) => StudyView(
        isProgram: widget.isProgram,
        post: data as StudyPost,
        profileBelongsToUser: _profileBelongsToUser,
        isInGridView: _layoutNotifier.value == ProfileVideoStudysLayout.grid,
        onUpsert: (dynamic post, bool changedImage) =>
            _onVideoStudyUpload(post, changedImage: changedImage, isEdit: true),
        onDelete: () => _deleteRemoveVideoStudy(data),
        onFaved: (bool wasFaved) => _onFave(wasFaved, data),
        onRemoveFromProgram: () => setState(() {
          _multiSelectMode = true;
        }),
        onAddToProgram: () => setState(() {
          widget.pressNotifier?.value = true;
          _multiSelectMode = true;
        }),
        isFaved: widget.userInfo.favesList
                ?.indexWhere((e) => e == data.id) !=
            -1,
        userInfo: widget.userInfo,
        allUserStudys: widget.fullVideoStudyList.map((json) => StudyPost.fromMap(json)).toList(),
        userFavedStudys: _userFavedStudyPosts,
        isLocked: isVideoStudyLockedForUser(
          programsList: widget.programsList,
          videoStudy: data,
          userModel: userModel,
        ),
        programsList: widget.programsList,
        index: index,
      );

  Future<void> _runAllSortFilters() async {
    List<VideoStudy> videoStudys = [];
    if (widget.profileVideoStudyType == ProfileVideoStudyType.video) {
      videoStudys =
            widget.fullVideoStudyList.map((e) => Video.fromMap(e)).toList();
    } else {
      videoStudys =
            widget.fullVideoStudyList.map((e) => StudyPost.fromMap(e)).toList();
    }
    _checkStudyVideosViewableBy(videoStudys);
    _filterByFolderSelection(videoStudys);

    videoStudys.retainWhere((element) => element.title.contains(_searchQuery.trim()));

    await _sortBySortModeSelection(videoStudys);
    _videoStudyPagination.didChangeDependencies(videoStudys);
  }

  Future<void> _sortBySortModeSelection(List<VideoStudy> videoStudys) async {
    switch (_sortMode) {
      case ProfileVideoStudysSort.recent:
        videoStudys.sort((a, b) => b.datetime!.compareTo(a.datetime!));
        return;
      case ProfileVideoStudysSort.helpful:
        videoStudys.sort(
            (a, b) => b.helpfulVotes!.length.compareTo(a.helpfulVotes!.length));
        return;
      case ProfileVideoStudysSort.viewed:
        videoStudys.sort((a, b) => b.views.compareTo(a.views));
        return;
      case ProfileVideoStudysSort.comments:
      case ProfileVideoStudysSort.questions:
        await _fetchAndSortByResponses(videoStudys);
        return;
      default:
        return;
    }
  }

   Future<void> _fetchAndSortByResponses(List<VideoStudy> videoStudys) async {
    Database database = Database(userId: userModel.userId);
    Map<String, List<VillageReply>> responsesMap = {};

    for (VideoStudy videostudy in videoStudys) {
      try {
        List<VillageReply> responses = await _fetchResponses(database, videostudy);
        responsesMap[videostudy.id!] = responses;
      } catch (e) {
        debugPrint('Error fetching responses for video/blog ${videostudy.id}: $e');
        responsesMap[videostudy.id!] = [];
      }
    }

    videoStudys.retainWhere((videostudy) {
      List<VillageReply> responses = responsesMap[videostudy.id!] ?? [];
      return responses.isNotEmpty;
    });

    if (_sortMode == ProfileVideoStudysSort.comments) {
      videoStudys.retainWhere((videostudy) {
        List<VillageReply> responses = responsesMap[videostudy.id!] ?? [];
        return responses.any((reply) => !reply.content.contains("?"));
      });
      videoStudys.sort((a, b) {
        List<VillageReply> aResponses = responsesMap[a.id!] ?? [];
        List<VillageReply> bResponses = responsesMap[b.id!] ?? [];
        int aComments =
            aResponses.where((reply) => !reply.content.contains("?")).length;
        int bComments =
            bResponses.where((reply) => !reply.content.contains("?")).length;
        return bComments.compareTo(aComments);
      });
    } else {
      // questions
      videoStudys.retainWhere((videostudy) {
        List<VillageReply> responses = responsesMap[videostudy.id!] ?? [];
        return responses.any((reply) => reply.content.contains("?"));
      });
      videoStudys.sort((a, b) {
        List<VillageReply> aResponses = responsesMap[a.id!] ?? [];
        List<VillageReply> bResponses = responsesMap[b.id!] ?? [];
        int aQuestions =
            aResponses.where((reply) => reply.content.contains("?")).length;
        int bQuestions =
            bResponses.where((reply) => reply.content.contains("?")).length;
        return bQuestions.compareTo(aQuestions);
      });
    }
  }

  Future<List<VillageReply>> _fetchResponses(Database database, VideoStudy videoBlog) async {
    VillageReplyType replyType =
        widget.profileVideoStudyType == ProfileVideoStudyType.video
            ? VillageReplyType.video
            : VillageReplyType.study;

    QuerySnapshot snapshot = await database.getResponsesQuery(
      objectUserId: videoBlog.author,
      objectId: videoBlog.id!,
      type: replyType,
    ).get();

    return snapshot.docs.map((doc) {
      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      return VillageReply.fromMap(data);
    }).toList();
  }

  void _filterByFolderSelection(List<VideoStudy> videoStudys) {
    if (!widget.isProgram) {
      if (!_profileBelongsToUser) {
        videoStudys.removeWhere((videoStudy) => videoStudy.isPrivate);
        if (widget.profileVideoStudyType == ProfileVideoStudyType.study) {
          videoStudys.removeWhere((videoStudy) => (videoStudy as StudyPost).isDraft);
        }
      }
      if (_folderIdFilter != null) {
        videoStudys.retainWhere(
            (videoStudy) => videoStudy.folderIds!.contains(_folderIdFilter));
      } else if (_nonIdFolderFilter == ProfileVideoStudyNonIdFolderFilter.recentlyViewed) {
        videoStudys.retainWhere((videoStudy) => videoStudy.folderIds!.contains(_folderIdFilter));
      } else if (_nonIdFolderFilter ==
          ProfileVideoStudyNonIdFolderFilter.recentlyViewed) {
        videoStudys.retainWhere((videoStudy) =>
            _recentlyViewedVideoStudys.any((view) => view.id == videoStudy.id));
      } else if (_nonIdFolderFilter ==
          ProfileVideoStudyNonIdFolderFilter.unassigned) {
        if (widget.profileVideoStudyType == ProfileVideoStudyType.video) {
          videoStudys.retainWhere((videoStudy) => widget.programsList
              .where((program) => program.linkedVideos.contains(videoStudy.id))
              .isEmpty);
        } else {
          videoStudys.retainWhere((videoStudy) => widget.programsList
              .where((program) => program.linkedStudys.contains(videoStudy.id))
              .isEmpty);
        }
      } else if (_nonIdFolderFilter ==
          ProfileVideoStudyNonIdFolderFilter.private) {
        videoStudys.retainWhere((videoStudy) => videoStudy.isPrivate);
      } else if (_nonIdFolderFilter ==
          ProfileVideoStudyNonIdFolderFilter.public) {
        videoStudys.retainWhere((videoStudy) => videoStudy.isPublic);
      }
    }
  }

  void _onVideoStudyUpload(dynamic newVideoStudy,
      {bool isEdit = false, bool changedImage = false}) async {
    if (widget.profileVideoStudyType == ProfileVideoStudyType.video) {
      Video video = newVideoStudy;
      video.datetime = TimeStamp.now();
      if (!isEdit) {
        video.author = userModel.userId;
        widget.addVideoStudyToList!(video.toMap());
        setState(() => widget.fullVideoStudyList.add(video.toMap()));
        await database.uploadUserProfileVideos(video.toMap());
      } else {
        widget.editVideoStudyInList!(video.toMap());
        int editIndex = widget.fullVideoStudyList.indexWhere((e) => e[AppConstants.id] == video.id);
        setState(() => widget.fullVideoStudyList[editIndex] = video.toMap());
        await database.updateUserProfileVideo(
            videoUserId: video.author, update: video.toMap());
      }
    } else {
      StudyPost post = newVideoStudy;
      post.datetime = TimeStamp.now();
      if (changedImage && _profileBelongsToUser) {
        if (post.avatar != null) {
          final downloadUrl = await Storage.uploadStudyPostAvatar(
              userId:
                  widget.isProgram ? userModel.userId : widget.userInfo.userId,
              filename: post.avatar!,
              postId: isEdit
                  ? post.id!
                  : '${DateTime.now().forID}${widget.fullVideoStudyList.length}');
          if (downloadUrl != null) {
            post.avatar = downloadUrl;
          }
        }
      }
      if (isEdit) {
        await database.updateStudyPost(
            studyUserId: post.author, update: post.toMap());
        int editIndex = widget.fullVideoStudyList.indexWhere((e) => e[AppConstants.id] == post.id);
        setState(() => widget.fullVideoStudyList[editIndex] = post.toMap());
        widget.editVideoStudyInList!(post.toMap());
      } else {
        post.author = userModel.userId;
        await database.uploadNewStudyPost(post.toMap());
        widget.addVideoStudyToList!(post.toMap());
        setState(() => widget.fullVideoStudyList.add(post.toMap()));
      }
      Navigator.pop(context);
      if (post.isDraft) {
        AppMethods.showToast(context, message: AppLanguage.draftSavedPrivate);
      }
    }
    // On submit, sort to Most Recent, List mode, and All folder so the user sees the new studyVideo at the top
    _onFilterFolderNonIdSelect(ProfileVideoStudyNonIdFolderFilter.all);
    _onTapLayoutIcon(ProfileVideoStudysLayout.list);
    _onTapSortMode(ProfileVideoStudysSort.recent);
    _runAllSortFilters();
  }

  void _addToProgramOnSaveTap(List<Program> programsList) {
    String? errorMessage = _addToProgramsValidate(programsList);
    if (errorMessage != null) {
      AppDialog.messageDialog(context, message: errorMessage);
      return;
    }
    for (Program program in programsList) {
      for (VideoStudy currVideoStudy in _selectedVideoStudys) {
        currVideoStudy.isPrivate = false;
        currVideoStudy.isPublic = false;
        if (widget.profileVideoStudyType == ProfileVideoStudyType.study) {
          database.updateStudyPost(
              studyUserId: currVideoStudy.author,
             
              update: (currVideoStudy as StudyPost).toMap());
          int studyIndex =
              program.linkedStudys.indexWhere((e) => e == currVideoStudy.id);
          if (studyIndex == -1) {
            database.addStudyPostToProgram(
                programId: program.id!,
                studyId: currVideoStudy.id!,
                chatId: program.chatId);
          }
        } else {
          database.updateUserProfileVideo(
              videoUserId: currVideoStudy.author,
             
              update: (currVideoStudy as Video).toMap());
          int vidIndex =
              program.linkedVideos.indexWhere((e) => e == currVideoStudy.id);
          if (vidIndex == -1) {
            database.addVideoToProgram(
                programId: program.id!,
                videoId: currVideoStudy.id!,
                chatId: program.chatId);
          }
        }
      }
    }
    setState(() {
      widget.pressNotifier?.value = false;
      _multiSelectMode = false;
      _selectedVideoStudys = [];
    });
    AppMethods.showToast(context, message: AppLanguage.addedToProgram);
  }

  String? _addToProgramsValidate(List<Program> programsList) {
    if (programsList.isEmpty) {
      return AppLanguage.pleaseSelectOneOrMorePrograms;
    } else if (_selectedVideoStudys.isEmpty) {
      return AppLanguage.pleaseSelectOneOrMoreVideoStudys(
          widget.profileVideoStudyType == ProfileVideoStudyType.study
              ? AppLanguage.study
              : AppLanguage.video);
    } else {
      return null;
    }
  }

  void _onRemoveFromProgramTap() {
    if (_selectedVideoStudys.isEmpty) {
      AppDialog.messageDialog(context,
          message: AppLanguage.pleaseSelectOneOrMoreVideoStudys(
              widget.profileVideoStudyType == ProfileVideoStudyType.study
                  ? AppLanguage.study
                  : AppLanguage.video));
    } else {
      for (VideoStudy currVideoStudy in _selectedVideoStudys) {
        _deleteRemoveVideoStudy(currVideoStudy, removeFromProgram: true);
      }
      setState(() {
        _multiSelectMode = false;
        _selectedVideoStudys = [];
      });
      AppMethods.showToast(context, message: AppLanguage.removedFromProgram);
    }
  }

  void _deleteRemoveVideoStudy(VideoStudy currVideoStudy,
      {bool removeFromProgram = false}) async {
    bool isVideo = widget.profileVideoStudyType == ProfileVideoStudyType.video;
    String studyVideoId = currVideoStudy.id ?? "";
    if (removeFromProgram) {
      if (isVideo) {
        await database.removeVideoFromProgram(
            programId: widget.program!.id!, videoId: studyVideoId);
      } else {
        await database.removeStudyPostFromProgram(
            programId: widget.program!.id!, studyId: studyVideoId);
      }
    } else {
      if (isVideo) {
        database.deleteVideo(studyVideoId);
      } else {
        database.deleteStudyPost(studyVideoId);
      }
    }
    setState(() {
      widget.fullVideoStudyList.removeWhere((e) => e[AppConstants.id] == studyVideoId);
    });
    widget.onDeleteRemoveVideoStudy?.call(studyVideoId);

    //Ignore current program because we are removing from it
    bool isInAProgram = widget.programsList.any((prog) =>
        prog.id != widget.program?.id! &&
        (isVideo ? prog.linkedVideos : prog.linkedStudys).contains(studyVideoId));

    if (!isInAProgram) {
      currVideoStudy.isPrivate = true;
      if (isVideo) {
        database.updateUserProfileVideo(
            videoUserId: currVideoStudy.author,
            update: (currVideoStudy as Video).toMap());
      } else {
        database.updateStudyPost(
            studyUserId: currVideoStudy.author,
            update: (currVideoStudy as StudyPost).toMap());
      }
    }
  }

  void _onCancelTap() {
    setState(() {
      widget.pressNotifier?.value = false;
      _multiSelectMode = false;
      _selectedVideoStudys = [];
    });
  }

  void _onFilterFolderIdSelect(String folderId) {
    if (!widget.isProgram) {
      if (widget.profileVideoStudyType == ProfileVideoStudyType.video) {
        AppPreferences.setProfileVideoFolderFilter(folderId);
      } else {
        AppPreferences.setProfileStudyFolderFilter(folderId);
      }
    }
    setState(() {
      _folderIdFilter = folderId;
      _nonIdFolderFilter = null;
    });
    _resetAllVideos();
  }

  void _onFilterFolderNonIdSelect(ProfileVideoStudyNonIdFolderFilter filter) {
    if (!widget.isProgram) {
      if (widget.profileVideoStudyType == ProfileVideoStudyType.video) {
        AppPreferences.setProfileVideoFolderFilter(filter.name);
      } else {
        AppPreferences.setProfileStudyFolderFilter(filter.name);
      }
    }
    if (filter == ProfileVideoStudyNonIdFolderFilter.unassigned) {
      AppMethods.showToast(
        context,
        message: AppLanguage.unassignedFolderSelectionMessage(
          widget.profileVideoStudyType == ProfileVideoStudyType.video
              ? AppLanguage.video
              : AppLanguage.study,
        ),
      );
    }
    setState(() {
      _nonIdFolderFilter = filter;
      _folderIdFilter = null;
    });
    _resetAllVideos();
  }

  String? get _sortedByFolderName {
    if (_folderIdFilter != null) {
      return widget.profileVideoStudyType == ProfileVideoStudyType.video
          ? widget.userInfo.videoFolders!
              .singleWhere((Folder folder) => folder.id == _folderIdFilter)
              .name
          : widget.userInfo.studyFolders!
              .singleWhere((Folder folder) => folder.id == _folderIdFilter)
              .name;
    } else if (_nonIdFolderFilter != null) {
      return nonIdFolderFilterName(_nonIdFolderFilter, widget.profileVideoStudyType == ProfileVideoStudyType.video);
    }
    return null;
  }

  void _onFave(bool wasFaved, data) async {
    if (wasFaved) {
      database.removeUserFave(faveIdToRemove: data.id!);
    } else {
      await database.addUserFave(
        faveAsMap: Fave(
                id: data.id!,
                faveDate: TimeStamp.now(),
                type: widget.profileVideoStudyType == ProfileVideoStudyType.video
                    ? FaveType.video
                    : FaveType.study,
                videoStudyAuthor: data.author)
            .toMap(),
      );
    }
  }

  void _checkStudyVideosViewableBy(List<VideoStudy> videoStudys) {
    if (!widget.isProgram) {
      for (VideoStudy videoStudy in videoStudys) {
        if (widget.profileVideoStudyType == ProfileVideoStudyType.video) {
          Video video = videoStudy as Video;
          if (!video.isPrivate && !video.isPublic) {
            bool belongsToProgram = widget.programsList
                .where((program) => program.linkedVideos.contains(video.id))
                .isNotEmpty;
            if (!belongsToProgram) {
              video.isPrivate = true;
              database.updateUserProfileVideo(
                  videoUserId: video.author, update: video.toMap());
            }
          }
        }
      }
    }
  }

  void _onTapLayoutIcon(ProfileVideoStudysLayout layout) {
    if (_layoutNotifier.value != layout) {
      _layoutNotifier.value = layout;
      if (widget.profileVideoStudyType == ProfileVideoStudyType.video) {
        AppPreferences.setProfileVideoLayoutType(layout.name);
      } else {
        AppPreferences.setProfileStudyLayoutType(layout.name);
      }
    }
  }

  void _onTapSortMode(ProfileVideoStudysSort sort) {
    if (sort != _sortMode) {
      setState(() {
        _sortMode = sort;
        _resetAllVideos();
      });
      if (widget.profileVideoStudyType == ProfileVideoStudyType.video) {
        AppPreferences.setProfileVideoSortMode(sort.name);
      } else {
        AppPreferences.setProfileStudySortMode(sort.name);
      }
      _runAllSortFilters();
    }
  }

  void _onTapHelpful(Video data) {
    setState(() {
      if (data.helpfulVotes!.contains(userModel.userId)) {
        data.helpfulVotes!.remove(userModel.userId);
      } else {
        data.helpfulVotes!.add(userModel.userId);
        if (data.unHelpfulVotes!.contains(userModel.userId)) {
          data.unHelpfulVotes!.remove(userModel.userId);
        }
      }
    });
    database.updateUserProfileVideo(
        videoUserId: data.author,       
        update: data.toMap());
  }

  void _onTapUnHelpful(Video data) {
    setState(() {
      if (data.unHelpfulVotes!.contains(userModel.userId)) {
        data.unHelpfulVotes!.remove(userModel.userId);
      } else {
        data.unHelpfulVotes!.add(userModel.userId);
        if (data.helpfulVotes!.contains(userModel.userId)) {
          data.helpfulVotes!.remove(userModel.userId);
        }
      }
    });
    database.updateUserProfileVideo(
        videoUserId: data.author,       
        update: data.toMap());
  }

  void _onTapFave(Video data) {
    setState(() {
      if (data.faves!.contains(userModel.userId)) {
        database.removeUserFave(faveIdToRemove: data.id!);
        data.faves!.remove(userModel.userId);
      } else {
        database.addUserFave(
            faveAsMap: Fave(
                    type: FaveType.video,
                    id: data.id!,
                    faveDate: TimeStamp.now(),
                    videoStudyAuthor: data.author)
                .toMap());
        data.faves!.add(userModel.userId);
      }
      database.updateUserProfileVideo(
          videoUserId: data.author,   
          update: data.toMap());
    });
  }

  void _onTapReport(Video data) {
    if (data.reports!.contains(userModel.userId)) {
      AppMethods.showToast(context,
          message: AppLanguage.toastMessageOnAlreadyReported);
    } else {
      launchReportDialog(context,
          itemId: data.id!,
         
          reportSourceType: ReportSourceType.video,
          onDone: () {
            database.addUserReport(
              reportAsMap: Report(
                    type: ReportType.video,
                    id: data.id!,
                    reportDate: TimeStamp.now(),
                    videoStudyAuthor: data.author)
                .toMap());
        data.reports!.add(userModel.userId);
        database.updateUserProfileVideo(
            videoUserId: data.author,
           
            update: data.toMap());
      });
    }
  }

  void _onTapBcast(Video data) {
    bcastDialog(
      navigatorKey.currentContext!,
      title: data.title,
      type: BcastType.video,
      typeId: data.id!,
      studyVideoAuthorId: data.author,
      onTap: (message) {
        setState(() {
          if (!data.bcasts!.contains(userModel.userId)) {
            data.bcasts!.add(userModel.userId);
            database.updateUserProfileVideo(
                videoUserId: data.author,
               
              update: data.toMap());
          }
        });
      },
    );
  }

  void _resetAllVideos() {
    _videoRebuilds = List.generate(_videoStudyPagination.getMaxIndex, (index) => true);
  }

  void _getSortFilterAppPrefs() async {
    if (!widget.isProgram) {
      if (widget.profileVideoStudyType == ProfileVideoStudyType.video) {
        await AppPreferences.getProfileVideoFolderFilter()
            .then((String? value) {
          if (ProfileVideoStudyNonIdFolderFilter.values
              .where((filt) => filt.name == value)
              .isNotEmpty) {
            _nonIdFolderFilter = ProfileVideoStudyNonIdFolderFilter.values
                .singleWhere((filt) => filt.name == value);
          } else if (value != null &&
              value != ProfileVideoStudyNonIdFolderFilter.all.name) {
            if (widget.userInfo.videoFolders!
                .map((fold) => fold.id)
                .contains(value)) {
              _folderIdFilter = value;
              _nonIdFolderFilter = null;
            }
          }
          _runAllSortFilters();
        });
        await AppPreferences.getProfileVideoSortMode().then((String? value) {
          if (ProfileVideoStudysSort.values
              .where((sort) => sort.name == value)
              .isNotEmpty) {
            _sortMode = ProfileVideoStudysSort.values
                .singleWhere((sort) => sort.name == value);
          }
          _runAllSortFilters();
        });
        await AppPreferences.getProfileVideoLayoutType().then((String? value) {
          if (ProfileVideoStudysLayout.values
              .where((type) => type.name == value)
              .isNotEmpty) {
            _layoutNotifier.value = ProfileVideoStudysLayout.values
                  .singleWhere((sort) => sort.name == value);
          }
        });
      } else {
        await AppPreferences.getProfileStudyFolderFilter().then((String? value) {
          if (ProfileVideoStudyNonIdFolderFilter.values
              .where((filt) => filt.name == value)
              .isNotEmpty) {
            _nonIdFolderFilter = ProfileVideoStudyNonIdFolderFilter.values
                .singleWhere((filt) => filt.name == value);
          } else if (value != null &&
              value != ProfileVideoStudyNonIdFolderFilter.all.name) {
            if (widget.userInfo.studyFolders!
                .map((fold) => fold.id)
                .contains(value)) {
              _folderIdFilter = value;
              _nonIdFolderFilter = null;
            }
          }
          _runAllSortFilters();
        });
        await AppPreferences.getProfileStudySortMode().then((String? value) {
          if (ProfileVideoStudysSort.values
              .where((sort) => sort.name == value)
              .isNotEmpty) {
            _sortMode = ProfileVideoStudysSort.values
                .singleWhere((sort) => sort.name == value);
          }
          _runAllSortFilters();
        });
        await AppPreferences.getProfileStudyLayoutType().then((String? value) {
          if (ProfileVideoStudysLayout.values
              .where((type) => type.name == value)
              .isNotEmpty) {
            _layoutNotifier.value = ProfileVideoStudysLayout.values
                  .singleWhere((sort) => sort.name == value);
          }
        });
      }
    }
    _resetAllVideos();
  }

  _downloadUserFavedStudys() async {
    final List<Fave> favesList = await database.downloadStudyTypeUserFaves(id: widget.userInfo.userId);
    final favedStudysMap = await database.downloadListOfStudys(
      studyIds: Fave.separateVideoStudyByAuthor(favesList),
    );
    _userFavedStudyPosts = [];
    favedStudysMap.forEach((key, value) {
      StudyPost post = StudyPost.fromMap(value);
      post.id = key;
      _userFavedStudyPosts.add(post);
    });
  }

  _downloadRecentlyViewedVideoStudys() {
    (widget.profileVideoStudyType == ProfileVideoStudyType.video
            ? database.downloadUserRecentlyViewedVideos(
                viewUserId: widget.userInfo.userId)
            : database.downloadUserRecentlyViewedStudys(
                viewUserId: widget.userInfo.userId))
        .then((snapshot) {
      final documentList = (snapshot as QuerySnapshot).docs;
      _recentlyViewedVideoStudys = documentList.map((e) {
        final elementData = (e.data() ?? {}) as Map<String, dynamic>;
        return RecentReadView.fromMap(elementData);
      }).toList();
    });
  }
}

String? nonIdFolderFilterName(
    ProfileVideoStudyNonIdFolderFilter? filter, bool isVideo) {
  switch (filter) {
    case ProfileVideoStudyNonIdFolderFilter.all:
      return AppLanguage.all;
    case ProfileVideoStudyNonIdFolderFilter.recentlyViewed:
      return isVideo ? AppLanguage.recentlyViewed : AppLanguage.recentlyRead;
    case ProfileVideoStudyNonIdFolderFilter.unassigned:
      return AppLanguage.unassigned;
    case ProfileVideoStudyNonIdFolderFilter.public:
      return AppLanguage.public;
    case ProfileVideoStudyNonIdFolderFilter.private:
      return AppLanguage.private;
    default:
      return null;
  }
}
