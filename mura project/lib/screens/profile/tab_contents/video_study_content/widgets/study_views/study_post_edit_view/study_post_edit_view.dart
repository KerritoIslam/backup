import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/study_cite.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/video_study_content.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/avatar.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/main_input_section/main_input_section.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/rec_study_response_tabs.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/short_descr_dialog.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/title_input.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/dropdowns/folder_dropdown.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/dropdowns/program_dropdown.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/space.dart';
import '../../../../../../../controllers/firebase/storage.dart';
import '../../../../../../../extensions/date_time.dart';
import '../../../../../../../miscellaneous/constants/dimensions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StudyPostEditView extends StatefulWidget {
  const StudyPostEditView(
      {super.key, this.post,
      required this.upsert,
      required this.userInfo,
      required this.allUserStudys,
      required this.userFavedStudys,
      required this.isProgram,
      this.isEdit = false});
  final StudyPost? post;
  final Function(StudyPost, bool) upsert;
  final UserInfo? userInfo;
  final List<StudyPost> allUserStudys;
  final List<StudyPost> userFavedStudys;
  final bool isProgram;
  final bool isEdit;

  @override
  State<StudyPostEditView> createState() => _StudyPostEditViewState();
}

class _StudyPostEditViewState extends State<StudyPostEditView> with TickerProviderStateMixin {
  late TabController _bottomTabsController;
  late Future<QuerySnapshot> _programsFuture;
  bool _initialLoadComplete = false;
  List<String> _originalSelectedProgramIds = [];
  List<String> _selectedProgramIds = [];
  bool _changedImage = false;
  late StudyPost _post;
  late Database database;
  final Map<String, String> _chatIdsOfPrograms = {};

  @override
  void initState() {
    _post = widget.post != null
        ? StudyPost.fromMap(widget.post!.toMap())
        : StudyPost(id: "${DateTime.now().forID}${widget.userInfo!.userId}", title: "");
    database = Database(userId: widget.userInfo?.userId ?? "");
    _programsFuture = database.downloadUserPrograms();
    _bottomTabsController = TabController(length: 2, vsync: this);
    _bottomTabsController.addListener(() {
      if (_bottomTabsController.indexIsChanging) {
        setState(() {});
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Stack(
        children: [
          ListView(children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * .1,
              child: Padding(
                padding: EdgeInsets.only(
                    left: Dimensions.NORMAL_MARGIN,
                    right: Dimensions.NORMAL_MARGIN,
                    top: Dimensions.LARGE_MARGIN),
                child: Row(
                  children: [
                    Expanded(
                        flex: 4,
                        child: StudyEditViewTitleInput(
                          post: _post,
                          onTitleChange: (String newTitle) =>
                              setState(() => _post.title = newTitle),
                        )),
                    Space(
                      spacing: Spacing.small,
                    ),
                    Expanded(
                        child: StudyEditViewAvatar(
                            post: _post,
                            changedImage: _changedImage,
                            onAvatarChange: () async {
                              final imageFile = await AppMethods.importGalleryImage();
                              if (imageFile != null) {
                                setState(() {
                                  _post.avatar = imageFile.path;
                                  _changedImage = true;
                                });
                              }
                            }))
                  ],
                ),
              ),
            ),
            Space(),
            Row(
              children: [
                Flexible(
                  child: StudyEditViewMainInputSection(
                    post: _post,
                    onChangeStudy: (StudyPost? study) {
                      //setState(() => _post = study);
                      _post = study!;
                      // StudyPost oldPost = StudyPost.fromMap(_post.toMap());
                      // _addChangeToStack(
                      //   oldValue: oldPost,
                      //   execute: () => setState(() {
                      //     _post = study;
                      //     _mainContentController.study = study;
                      //   }),
                      //   undo: (oldValue) => setState(() {
                      //     _post = oldValue;
                      //     _mainContentController.study = oldValue;
                      //   })
                      // );
                    },
                    isBackSelected: false,
                    curUserId: UserModel.of(context).userId,
                    onSecondaryTabChange: (Map tabsSelected) => _setSecondaryTabType(tabsSelected),
                    allUserStudys: widget.allUserStudys,
                    userFavedStudys: widget.userFavedStudys,
                    // onUndo: () => setState(() => _changes.undo()),
                    // onRedo: () => setState(() => _changes.redo()),
                    // mainContentParagraphController: _mainContentController,
                    // mainContentSelectionControls: _mainContentSelectionControls
                  ),
                ),
              ],
            ),
            Space(),
            SizedBox(
              height: MediaQuery.of(context).size.height * .25,
              child: Padding(
                  padding: EdgeInsets.symmetric(
                      vertical: Dimensions.SLIM_MARGIN, horizontal: Dimensions.NORMAL_MARGIN),
                  child: StudyEditViewRecommendedStudysResponseTypeTabs(
                    post: _post,
                    userInfo: widget.userInfo!,
                    onStudyTap: (StudyPost study) {
                      setState(() {
                        if (_post.recommendedStudys!.contains(study.id)) {
                          _post.recommendedStudys!.remove(study.id);
                        } else {
                          if (_post.recommendedStudys!.length < AppConstants.studyMaxRecommended) {
                            _post.recommendedStudys!.add(study.id!);
                          }
                        }
                      });
                    },
                    allUserStudys: widget.allUserStudys,
                    onRecStudyNameChange: (StudyPost updatedPost) {
                      int index =
                          widget.allUserStudys.indexWhere((study) => study.id == updatedPost.id);
                      if (index != -1) {
                        setState(() => widget.allUserStudys[index] = updatedPost);
                      }
                    },
                    controller: _bottomTabsController,
                    onResponseTypeIsOpenTap: (bool isOpen) =>
                        setState(() => _post.isOpenChat = isOpen),
                    isProgram: widget.isProgram,
                  )),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN),
              child: Row(children: [
                Expanded(
                    child: ProfileVideoStudyFolderDropdown(
                  newStudyVideo: true,
                  userInfo: widget.userInfo,
                  videoStudy: _post,
                  onChanged: ((dynamic updatedStudy) {
                    setState(() {
                      _post = updatedStudy;
                    });
                  }),
                  profileVideoStudyType: ProfileVideoStudyType.study,
                )),
                Space(),
                Expanded(child: _viewableByDropdown),
              ]),
            ),
            Space(
              customHeight: MediaQuery.of(context).size.height * .10,
            ),
          ]),
          Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                  padding: EdgeInsets.fromLTRB(Dimensions.NORMAL_MARGIN, 0,
                      Dimensions.NORMAL_MARGIN, Dimensions.NORMAL_MARGIN),
                  child: Row(children: [
                    Expanded(
                        flex: 2,
                        child: BaseButton(
                            text: AppLanguage.publish,
                            color: AppColors.mainAccent,
                            onTap: () {
                              _post.isDraft = false;
                              print("post: ${_post.toMap()}");
                              _submit();
                            })),
                    Space(),
                    if (widget.isEdit == false || _post.isDraft)
                      Expanded(child: DraftButton(
                        onTap: () {
                          _post.isDraft = true;
                          _submit();
                        },
                      ))
                  ])))
        ],
      ),
    );
  }

  Widget get _viewableByDropdown {
    return FutureBuilder<QuerySnapshot>(
        future: _programsFuture,
        builder: (context, snapshot) {
          List<Program> programs = [];
          if (snapshot.hasData) {
            for (var doc in snapshot.data!.docs) {
                var data = doc.data();
                if (data is Map<String, dynamic>) {
                  Program program = Program.fromMap(data);
                  program.id = doc.id;
                  programs.add(program);
                }

            }
            if (!_initialLoadComplete) {
              for (var program in programs) {
                _chatIdsOfPrograms[program.id!] = program.chatId ?? "";
              }
              _selectedProgramIds = programs
                  .where((program) => program.linkedStudys.contains(_post.id))
                  .map((program) => program.id!)
                  .toList();
              _originalSelectedProgramIds = List.from(_selectedProgramIds);
              _initialLoadComplete = true;
            }
          }
          return ProfileVideoProgramDropdown(
            userInfo: widget.userInfo,
            videoStudy: _post,
            programs: programs,
            selectedProgramIds: _selectedProgramIds,
            onChanged: ((VideoStudy updatedVideoStudy, List<String> selectedProgramIds) {
              setState(() {
                _post = updatedVideoStudy as StudyPost;
                _selectedProgramIds = selectedProgramIds;
              });
            }),
          );
        });
  }

  void _submit() {
    if (_post.isDraft) {
      _post.isPrivate = true;
      _submitHelpers();
    } else {
      if (_post.validate(_selectedProgramIds) != null) {
        AppMethods.showToast(context, message: _post.validate(_selectedProgramIds)!);
      } else {
        AppDialog.glassDialog(
          context,
          barrierDismissible: false,
          content: StudyEditViewShortDescriptionDialog(
              shortDescription: _post.shortDescription,
              onSave: (String shortDesc) {
                _post.shortDescription = shortDesc;
                //_clearNonActiveSecondaryTabs();
                _submitHelpers();
              }),
        );
      }
    }
  }

  Future<void> _submitHelpers() async {
    _postTableOnSubmit();
    await _postChecklistOnSubmit();
    await _postListOnSubmit();
    _addRemoveFromPrograms();
    _addRemoveCitesFromReferencedStudys();
    _setReadableBy();
    widget.upsert(_post, _changedImage);
  }

  _setSecondaryTabType(Map tabs) {
    List<StudyPostSecondaryTabType> tabsSelected = [];
    tabs.forEach((key, value) {
      if (value) {
        tabsSelected.add(key);
      }
    });
    _post.secondaryTabsTypes = tabsSelected;
  }

  void _postTableOnSubmit() {
    if (_post.secondaryTabTableEntries!.isNotEmpty) {
      int rowLength = _post.secondaryTabTableEntries!.length;
      int colLength = _post.secondaryTabTableEntries![0].length;
      // Check if either of last 2 columns or rows are empty
      bool lastColEmpty = true;
      bool secondToLastColEmpty = true;
      for (List<String> e in _post.secondaryTabTableEntries!) {
        if (lastColEmpty && e[colLength - 1].isNotEmpty) {
          lastColEmpty = false;
        }
        if (secondToLastColEmpty && colLength > 1 && e[colLength - 2].isNotEmpty) {
          secondToLastColEmpty = false;
        }
      }
      bool lastRowEmpty = !_post.secondaryTabTableEntries![rowLength - 1].any((e) => e.isNotEmpty);
      // Remove empty last row/column when setting on post
      if (lastRowEmpty) {
        setState(() => _post.secondaryTabTableEntries!.removeAt(rowLength - 1));
      }
      if (lastColEmpty) {
        for (int x = 0; x < rowLength - 1; x++) {
          setState(() => _post.secondaryTabTableEntries![x].removeAt(colLength - 1));
        }
      }
    }
  }

  Future<void> _postChecklistOnSubmit() async {
    if (_post.secondaryTabChecklistEntries!.isNotEmpty) {
      for (int index = 0; index < _post.secondaryTabChecklistEntries!.length; index++) {
        List<dynamic> e = _post.secondaryTabChecklistEntries![index];
        if (e[0] != null) {
          final imageUrl = await Storage.uploadChecklistImage(userId: widget.userInfo!.userId, filename: e[0]);
          if (imageUrl != null) {
             _post.secondaryTabChecklistEntries![index][0] = imageUrl;
          }
        }
      }
    }
  }

  Future<void> _postListOnSubmit() async {
    if (_post.secondaryTabListEntries!.isNotEmpty) {
      for (int index = 0; index < _post.secondaryTabListEntries!.length; index++) {
        List<dynamic> e = _post.secondaryTabListEntries![index];
        if (e[0] != null) {
          final imageUrl = await Storage.uploadListImage(userId: widget.userInfo!.userId, filename: e[0]);
          if (imageUrl != null) {
             _post.secondaryTabListEntries![index][0] = imageUrl;
          }
        }
      }
    }
  } 

  void _addRemoveFromPrograms() {
    List<String> newProgramIds =
        _selectedProgramIds.where((id) => !_originalSelectedProgramIds.contains(id)).toList();
    List<String> deletedProgramIds =
        _originalSelectedProgramIds.where((id) => !_selectedProgramIds.contains(id)).toList();
    for (String id in newProgramIds) {
      database.addStudyPostToProgram(
          programId: id, studyId: _post.id!, chatId: _chatIdsOfPrograms[id]!);
    }
    for (String id in deletedProgramIds) {
      database.removeStudyPostFromProgram(programId: id, studyId: _post.id!);
    }
  }

  void _addRemoveCitesFromReferencedStudys() {
    List<StudyPost> favedNotAuthoredByCurrentUser = widget.userFavedStudys
        .where((faved) => !widget.allUserStudys.map((e) => e.id).contains(faved.id))
        .toList();
    List<StudyCite> allCites = _post.mainTabContentCites! + _post.secondaryTabParagraphCites!;
    for (StudyPost bp in widget.allUserStudys + favedNotAuthoredByCurrentUser) {
      if (bp.citedByOthers!.contains(_post.id) &&
          !allCites.map((cite) => cite.studyId).contains(bp.id)) {
        bp.citedByOthers!.remove(_post.id);
        database.updateStudyPost(studyUserId: bp.author, update: bp.toMap());
      } else if (!bp.citedByOthers!.contains(_post.id) &&
          allCites.map((cite) => cite.studyId).contains(bp.id) &&
          bp.id != _post.id) {
        bp.citedByOthers!.add(_post.id!);
        database.updateStudyPost(studyUserId: bp.author, update: bp.toMap());
      }
    }
  }

  /*

  void _clearNonActiveSecondaryTabs() {
    setState(() {
      switch (_post.secondaryTabsTypes) {
        case StudyPostSecondaryTabType.paragraph:
          _post.secondaryTabListEntries = [];
          _post.secondaryTabTableEntries = [];
          break;
        case StudyPostSecondaryTabType.list:
          _clearSecondaryParagraph();
          _post.secondaryTabTableEntries = [];
          break;
        case StudyPostSecondaryTabType.table:
          _clearSecondaryParagraph();
          _post.secondaryTabListEntries = [];
          break;
      }
    });
  }*/

  // void _clearSecondaryParagraph() {
  //   setState(() {
  //     _post.secondaryTabParagraphContent = "";
  //     _post.secondaryTabParagraphCites = [];
  //   });
  // }

  void _setReadableBy() {
    if (!_post.isPrivate && !_post.isPublic && _selectedProgramIds.isEmpty) {
      setState(() {
        _post.isPrivate = true;
      });
    }
  }

  // void _addChangeToStack(
  //     {required StudyPost oldValue, required Function() execute, required Function(StudyPost) undo}) {
  //   setState(() => _changes.add(Change(oldValue, execute, undo)));
  // }
}
