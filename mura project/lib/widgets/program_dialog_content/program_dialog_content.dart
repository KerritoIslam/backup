import 'dart:io';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/storage.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/objects/participant.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/seek/functions/update_link_text.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/program_dialog_content/functions/program_dialog_validate.dart';
import 'package:mura/screens/seek/widgets/title_avatar_row.dart';
import 'package:mura/widgets/add_study_dialog/add_study_dialog.dart';
import 'package:mura/widgets/add_videos_dialog.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/dialog_tabs.dart';
import 'package:mura/widgets/program_dialog_content/functions/save_actions.dart';
import 'package:mura/widgets/program_dialog_content/widgets/availability_fields/availability_fields.dart';
import 'package:mura/widgets/program_dialog_content/widgets/deet_fields/deet_fields.dart';
import 'package:mura/widgets/program_dialog_content/widgets/frequency_fields/frequency_fields.dart';
import 'package:mura/widgets/program_dialog_content/widgets/goals_panel.dart';
import 'package:mura/widgets/program_dialog_content/widgets/pluses_fields.dart';
import 'package:mura/widgets/program_dialog_content/widgets/rate_ties_fields.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:flutter/material.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/text_display.dart';
import 'widgets/expansion_panel_widgets.dart';

class ProgramEditCreateDialogContent extends StatefulWidget {
  const ProgramEditCreateDialogContent(
    this.program,
    {super.key, 
    this.isEdit = false,
    this.onDone,
    this.saveTempData,
    this.reloadPage,
    required this.onIsGroupChange,
  });
  final Program program;
  final bool isEdit;
  final Function(Program)? onDone;
  final Function(Program)? saveTempData;
  final Function(bool) onIsGroupChange;
  final Function()? reloadPage;

  @override
  State<ProgramEditCreateDialogContent> createState() => _ProgramEditCreateDialogContentState();
}

class _ProgramEditCreateDialogContentState extends State<ProgramEditCreateDialogContent>
    with TickerProviderStateMixin {
  late TabController _tabController;
  UserInfo? userInfo;
  bool _changedImage = false;
  String originalLink = "";
  final double _iconSize = 30;
  late String userId;
  List<ProgramExpansionPanel> _programPanelList = [];
  bool _alreadyWarnedStudyVideo = false;
  bool _shownFreqChangeWarning = false;

  late UserModel userModel;
  late Database database;
  late Future _studysListFuture;
  late Future _videosListFuture;
  late Program _program;
  Map<String, dynamic>? _participantsData;
  bool _isProgramActive = false;
  bool loading = true;
  final TextEditingController linkTextEditingController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  AutovalidateMode autovalidateMode = AutovalidateMode.disabled;
  Set<StudyPost> studysToUpdate = {};

  @override
  void initState() {
    super.initState();
    _program = Program.fromMap(widget.program.toMap());
    _tabController = TabController(vsync: this, length: 3);
  }

  @override
  void dispose() {
    linkTextEditingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    userId = userModel.userId;
    database = Database(userId: userModel.userId);
    _downloadUserStudysAndVideos();
    _createPanelList();
    _downloadUserInfo();

    // ...removed debug print...
    if (loading) {
      return Align(
          alignment: Alignment.center,
          child: SizedBox(
              height: MediaQuery.of(context).size.height * .89,
              width: MediaQuery.of(context).size.width,
              child: LoadingIndicator()));
    }
    return Expanded(
        child: Scaffold(
            resizeToAvoidBottomInset: true,
            backgroundColor: AppColors.transparent,
            body: Stack(
              children: [
                Column(children: [_tabs, _pages]),
                Positioned(
                  bottom: 10,
                  left: 10,
                  right: 10,
                  child: Row(children: [
                    Expanded(
                        flex: 2,
                        child: BaseButton(
                            text: AppLanguage.publish,
                            onTap: () {
                              for (var study in studysToUpdate) {
                                study.isPrivate = false;
                                study.isPublic = false;
                                database.updateStudyPost(
                                    studyUserId: study.author, update: study.toMap());
                              }
                              _saveDraftButtonOnTap(isDraft: false);
                            })),
                    if (!widget.isEdit || _program.isDraft) ...[
                      sp.Space(),
                      Expanded(
                          child: DraftButton(onTap: () => _saveDraftButtonOnTap(isDraft: true)))
                    ]
                  ]),
                )
              ],
            )));
  }

  void _downloadUserInfo() async {
    if (userModel.userId.isNotEmpty && userInfo == null) {
      final currentUserInfo = await database.downloadUserInfo(userId: userModel.userId);
      userInfo = UserInfo.fromSnapshot(currentUserInfo);
      setState(() {
        loading = false;
      });
    }
  }

  void _downloadUserStudysAndVideos() {
    if (userModel.userId.isNotEmpty) {
      _studysListFuture = database.downloadUserStudys(userId: userModel.userId, method: DownloadMethod.future);
      _videosListFuture = database.downloadUserProfileVideos(userId: userModel.userId, method: DownloadMethod.future);
    }
  }

  void _createPanelList() {
    _programPanelList = [];
    _programPanelList.add(ProgramExpansionPanel(
        titleText: AppLanguage.deets,
        fields: _deetFields,
        completed: deetsValidate(_program) == null));
    if (_program.isGroup != null) {
      _programPanelList.addAll([
        _program.isGroup!
            ? ProgramExpansionPanel(
                titleText: AppLanguage.frequency,
                fields: _frequencyFields,
                completed: availFreqValidate(_program) == null)
            : ProgramExpansionPanel(
                titleText: AppLanguage.availabilityString,
                fields: _availabilityFields,
                completed: availFreqValidate(_program) == null),
      ]);
    }
    if (_program.isGroup != null && availFreqValidate(_program) == null) {
      _programPanelList.addAll([
        ProgramExpansionPanel(
            titleText: AppLanguage.goal,
            fields: _goalFields,
            completed: goalValidate(_program) == null),
        ProgramExpansionPanel(
            titleText: AppLanguage.pluses,
            fields: _plusesFields,
            completed: _program.pluses.isNotEmpty)
      ]);
    }
  }

  Widget get _tabs => DialogTabs(
        controller: _tabController,
        tabContent: [
          _tab(text: AppLanguage.create, index: 0),
          _tab(text: AppLanguage.addStudys, index: 1),
          _tab(text: AppLanguage.addVideos, index: 2)
        ],
      );

  Tab _tab({required String text, required int index}) {
    return Tab(
        child: TextDisplay(
      text: text,
      fontWeight: FontWeight.bold,
      textAlign: TextAlign.center,
      fontColor: _tabController.index == index ? FontColor.white : FontColor.black,
    ));
  }

  Widget get _pages => Expanded(
      child: Padding(
          padding: EdgeInsets.symmetric(horizontal: Dimensions.THIN_MARGIN),
          child: _programParticipantDownloadWidget));

  Widget get _programParticipantDownloadWidget => DatabaseWidget(
      databaseCall: _participantsData == null
          ? database.downloadProgramParticipantsFuture(programId: _program.id ?? "")
          : null,
      downloadMethod: DownloadMethod.future,
      isDownloadingCollection: true,
      assignId: true,
      pageGenerator: (Map<String, dynamic> rawData) {
        _participantsData ??= rawData;
        _setProgramParticipantsToDetermineIfProgramActive(_participantsData!);
        return TabBarView(
            controller: _tabController, children: [_createPage, _addStudysTab, _addVideosTab]);
      });

  Widget get _createPage {
    return Padding(
        padding: EdgeInsets.only(right: Dimensions.NORMAL_MARGIN, left: Dimensions.NORMAL_MARGIN),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
                child: SingleChildScrollView(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              sp.Space(),
              _titleAvatarRow,
              sp.Space(),
              ProgramDialogExpansionPanelList(list: _programPanelList),
              if (_program.isGroup != null && availFreqValidate(_program) == null) _rateTiesSection,
            ]))),
            // sp.Space(),
            // Row(
            //   children: [
            //     Expanded(
            //       flex: 2,
            //       child: BaseButton(
            //         text: AppLanguage.publish,
            //         onTap: () => _saveDraftButtonOnTap(isDraft: false)
            //       )
            //     ),
            //     if (!widget.isEdit || _program.isDraft) ...[
            //       sp.Space(),
            //       Expanded(
            //         child: DraftButton(
            //           onTap: () => _saveDraftButtonOnTap(isDraft: true)
            //         )
            //       )
            //     ]
            //   ]
            // )
          ],
        ));
  }

  Widget get _addStudysTab {
    return AddStudysDialog(
      selectedAllStudysAsStrings: _program.linkedStudys,
      studysListFuture: _studysListFuture,
      onStudyTap: (StudyPost study) {
        int studyIndex = _program.linkedStudys.indexWhere((e) => e == study.id);
        if (studyIndex != -1) {
          _program.linkedStudys.removeWhere((e) => e == study.id);
          studysToUpdate.remove(study);
        } else {
          _program.linkedStudys.add(study.id!);
          studysToUpdate.add(study);
        }
      },
      onCreateProgramSpu: true,
    );
  }

  Widget get _addVideosTab {
    return AddVideosDialog(
      currentUserInfo: userInfo!,
      linkedVideos: _program.linkedVideos,
      videosListFuture: _videosListFuture,
      onVideoTap: (String video) {
        int videoIndex = _program.linkedVideos.indexWhere((e) => e == video);
        if (videoIndex != -1) {
          _program.linkedVideos.removeWhere((e) => e == video);
        } else {
          _program.linkedVideos.add(video);
        }
      },
      onCreateProgramSPU: true,
    );
  }

  Widget get _titleAvatarRow {
    return TitleAvatarRow(
        isDisabled: _program.isActive,
        seshProgram: _program,
        changedImage: _changedImage,
        onImageSelect: (File? imageFile) => setState(() {
              if (imageFile != null) {
                _changedImage = true;
                Storage.deleteFile(url: _program.avatar);
                Storage.uploadProgramCoverPhoto(
                        userId: userId, programId: _program.id!, filename: imageFile.path)
                    .then((String? downloadUrl) {
                  if (downloadUrl != null) {
                    _program.avatar = downloadUrl;
                  }
                });
              }
            }),
        onSeshProgramChange: (dynamic updatedProgram) {
          setState(() => _onChangeProgram(updatedProgram));
          updateLink(updatedProgram, linkTextEditingController, _onChangeProgram, context);
        });
  }

  Widget get _deetFields {
    return DeetFields(
      originalLink: originalLink,
      setOrginalLink: _setOriginalLink,
      disableAutoValidation: _setAutoValidation,
      autovalidateMode: autovalidateMode,
      formKey: _formKey,
      linkTextEditingController: linkTextEditingController,
      program: _program,
      iconSize: _iconSize,
      onChangeProgram: _onChangeProgram,
      onIsGroupChange: widget.onIsGroupChange,
    );
  }

  Widget get _availabilityFields {
    return (!_program.isGroup! && _program.planHasBeenSet)
        ? FrequencyFields(
            program: _program, onProgramChange: _onChangeProgram, onFreqChange: _onFreqChange)
        : AvailabilityFields(
            program: _program,
            onChangeProgram: _onChangeProgram,
          );
  }

  Widget get _frequencyFields {
    return FrequencyFields(
      program: _program,
      onProgramChange: _onChangeProgram,
      onFreqChange: _onFreqChange,
    );
  }

  _onFreqChange() {
    if (widget.program.goal != null &&
        widget.program.goal!.steps != null &&
        widget.program.goal!.steps!.isNotEmpty &&
        !_shownFreqChangeWarning) {
      AppDialog.messageDialog(context, message: AppLanguage.programFreqChangedWarning);
      setState(() => _shownFreqChangeWarning = true);
    }
  }

  Widget get _goalFields {
    return GoalsPanel(
      program: _program,
      onGoalUpsert: (Goal? goal) {
        goal != null ? _program.goal = goal : null;
      },
      onGoalTitleChange: (String value) {
        _program.goal!.title = value;
      },
      selectableDays: _program.occurrences!.daysList,
      showPersonalProgramGoalMessage: !_program.isGroup! && !_program.isPlanAccepted ? true : false,
    );
  }

  Widget get _plusesFields {
    return PlusesFields(
        program: _program,
        plusesOnChange: (String value) =>
            _program.pluses = value.split(",").map((element) => element.trim()).toList());
  }

  Widget get _rateTiesSection {
    return RateTiesFields(
      program: _program,
      onProgramChange: _onChangeProgram,
      tieOnChange: (String value) {
        _program.tie = value;
      },
    );
  }

  void _saveDraftButtonOnTap({required bool isDraft}) async {
    if (_program.isVirtual && _formKey.currentState != null) {
      if (_formKey.currentState!.validate()) {
        await validate(isDraft);
      } else {
        setState(() {
          autovalidateMode = AutovalidateMode.always;
        });
      }
    } else {
      await validate(isDraft);
    }
  }

  Future<void> validate(bool isDraft) async {
    String? errorMessage = programDialogValidate(program: _program);
    setState(() {
      if (errorMessage == AppLanguage.dontForgetStudyVideo) {
        if (_alreadyWarnedStudyVideo) {
          errorMessage = null;
        } else {
          _alreadyWarnedStudyVideo = true;
        }
      }
    });
    if (errorMessage != null) {
      AppMethods.showToast(context, message: errorMessage!);
      debugPrint(errorMessage);
    } else {
      AppDialog.loadingDialog(context);
      _program.isDraft = isDraft;
      await setLocationIfVirtualOnly(_program, userModel.userId);
      if (_isProgramActive) writeChangesToChat(database, _program, widget.program);
      await widget.onDone?.call(_program);
      if (isDraft) AppMethods.showToast(context, message: AppLanguage.saveProgramDraftMessage);
      widget.reloadPage?.call();
    }
  }

  void _setAutoValidation() {
    setState(() {
      autovalidateMode = AutovalidateMode.disabled;
    });
  }

  _onChangeProgram(dynamic updatedProgram) {
    setState(() => _program = updatedProgram);
    if (widget.saveTempData != null) widget.saveTempData!(_program);
  }

  void _setOriginalLink(String value) {
    originalLink = value;
  }

  void _setProgramParticipantsToDetermineIfProgramActive(Map<String, dynamic> rawData) {
    List<Map<String, dynamic>> listPartMaps = rawData[AppConstants.content];
    _program.participants = listPartMaps.map((partMap) => Participant.fromMap(partMap)).toList();
    _isProgramActive = _program.isGroup != null &&
        ((_program.isGroup! && _program.nonAuthorOrSGParticipants.isNotEmpty) ||
            (!_program.isGroup! && _program.isPlanAccepted));
  }
}
