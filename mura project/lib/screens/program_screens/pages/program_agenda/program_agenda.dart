import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/objects/credentials.dart';
import 'package:mura/objects/fave.dart';
import 'package:mura/objects/report.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/program_screens/pages/program_agenda/widgets/button_count_section/button_count_section.dart';
import 'package:mura/screens/program_screens/pages/program_agenda/widgets/edit_icon/widgets/edit_icon_drag_target.dart';
import 'package:mura/screens/program_screens/pages/program_agenda/widgets/edit_icon/widgets/edit_icon_draggable.dart';
import 'package:mura/screens/program_screens/widgets/personal_plan_pop_up/personal_plan_popup.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/dialogs/report_dialog.dart';
import 'package:mura/widgets/popups/private_chat_popup.dart';
import 'package:mura/widgets/program_dialog_content/program_dialog_content.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/widgets/space.dart';
import 'widgets/main_view_content/main_view_content.dart';

class ProgramAgenda extends StatefulWidget {
  const ProgramAgenda(
      {super.key,
      required this.program,
      this.programCreatorUserInfo,
      required this.isProgramScreens,
      this.onChangeProgram,
      this.mainViewContentKey, required this.reloadPage});
  final Program program;
  final UserInfo? programCreatorUserInfo;
  final bool isProgramScreens;
  final VoidCallback? onChangeProgram;
  final GlobalKey? mainViewContentKey;
  final Function() reloadPage;

  @override
  State<ProgramAgenda> createState() => _ProgramAgendaState();
}

class _ProgramAgendaState extends State<ProgramAgenda> {
  bool? _isGroupProgram;
  final GlobalKey<MainPopUpContentState> _spuKey = GlobalKey<MainPopUpContentState>();
  UserInfo? _programCreatorUserInfo;
  late Database database;
  late UserModel userModel;
  List<Certification> creatorCertLicensure = [];
  List<Degree> creatorBachDegree = [];
  List<Degree> creatorAssociationDegree = [];
  List<Degree> creatorMasterDegree = [];
  List<Degree> creatorPhdDegree = [];
  List<Specialty> creatorSpeciality = [];
  List<Residency> creatorResidency= [];
  List<Fellowship> creatorFellowships = [];
  Widget space = Space();
  Alignment searchAlignment = Alignment.bottomLeft;
  bool isReported = false;
  bool isFaved = false;
  bool userIsCreator = false;
  late UserInfo currentUserInfo;
  @override
  void initState() {
    super.initState();
    _programCreatorUserInfo = widget.programCreatorUserInfo;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProgramCreatorCredentials();
    });
    _isGroupProgram = widget.program.isGroup;
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);

    return DatabaseWidget(
      databaseCall: database.getUserInfoStream(userId: userModel.userId),
      pageGenerator: (rawData) {    
        currentUserInfo = UserInfo.fromMap(rawData, userId: userModel.userId);
        isReported = currentUserInfo.reports?.map((e) => e.id).toList().contains(widget.program.id) ?? false;
        isFaved = currentUserInfo.favesList?.contains(widget.program.id) ?? false;
        userIsCreator = widget.program.author == currentUserInfo.userId;
        return Stack(
          children: [
            SingleChildScrollView(
              child: Column(children: [
                ProgramAgendaMainViewContent(
                    creatorAssociationDegree: creatorAssociationDegree,
                    mainViewContentKey: widget.mainViewContentKey,
                    program: widget.program,
                    currentUserInfo: currentUserInfo,
                    programCreatorUserInfo: _programCreatorUserInfo,
                    creatorCertLicensure: creatorCertLicensure,
                    creatorBachDegree: creatorBachDegree,
                    creatorResidency: creatorResidency,
                    creatorFellowships:creatorFellowships,
                    creatorMasterDegree: creatorMasterDegree,
                    creatorPhdDegree: creatorPhdDegree,
                    isProgramScreens: widget.isProgramScreens,
                    onChangeProgram: widget.onChangeProgram, 
                    creatorSpeciality: creatorSpeciality,),
                  Space(spacing: Spacing.xxxlarge),
                  Space(spacing: Spacing.xxxlarge),
                ]),
                ),
                _editIconDropTarget(Alignment.bottomRight),
                _editIconDropTarget(Alignment.bottomLeft),
                Positioned(
                  bottom: 0,
                  right: 0,
                  left: 0,
                  child: ButtonCountSection(
                    currentUserInfo: currentUserInfo,
                    program: widget.program,
                    isProgramScreens: widget.isProgramScreens,
                    checklist: currentUserInfo.checklist!,
                    editProgramDraft: () {
                      _editIconOnTap();
                    },
                  ),
                ),
                if (!widget.isProgramScreens)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: OptionsMenu(userIsCreator: userIsCreator, 
                  isFaved: isFaved, 
                  isReported: isReported, 
                  isDraft: widget.program.isDraft,
                  handleTap: (iconTapped) => _handleOptionTapped(iconTapped),)
                )
              ]);
      },
      downloadMethod: DownloadMethod.stream);
  }

  void _handleOptionTapped(IconData iconTapped) async {
    if (iconTapped == Icons.edit_sharp) {
      _editIconOnTap();
    } else if (iconTapped == Icons.mail) {
      _messageAuthorOnTap();
    } else if (iconTapped == Icons.copy) {
      _duplicateOnTap();
    } else if (iconTapped == Icons.bookmark || iconTapped == Icons.bookmark_border_outlined) {
      _faveOnTap();
    } else if (iconTapped == Icons.flag_rounded || iconTapped == Icons.flag_outlined) {
      _reportOnTap();
    } else if (iconTapped == Icons.delete) {
      _deleteOnTap();
    }
  }

  void _duplicateOnTap() async {
    Navigator.of(context).pop();
    AppMethods.wrapActionInPopUpLoadingScreen(context, () async {
      Program duplicateProgram = Program.fromMap(widget.program.toMap());
      duplicateProgram.id = Program.getProgramId(userModel);
      if (!duplicateProgram.isGroup!) duplicateProgram.resetPersonalProgram();
      duplicateProgram.resetForDuplication(userModel);
      if (duplicateProgram.isGroup ?? false) {
        duplicateProgram.nextOccurenceDateTime = duplicateProgram.nextOccurrenceStartTime();
      }
      await database.uploadNewProgram(duplicateProgram, userModel.firstName, null);
    }).then((value) async {
      widget.reloadPage?.call();
      AppMethods.showToast(context, message: AppLanguage.programDuplicated);
    });
  }

  void _messageAuthorOnTap() async {
    AppDialog.glassDialog(
      context,
      content: PrivateMessagePU(
        currentUserInfo: currentUserInfo,
        isEllipse: true,
        isProgram: false,
        otherUserChatMember: widget.programCreatorUserInfo ?? UserInfo(),
      ),
    );
  }
    void _deleteOnTap() async {
    if (widget.program.nonAuthorOrSGParticipants.isNotEmpty) {
      AppDialog.messageDialog(context, message: AppLanguage.canOnlyDeleteIfProgramEmpty);
    } else {
        database
        .deleteProgram(widget.program.toMap())
        .then((value) => AppMethods.showToast(context, message: AppLanguage.programDeleted));
        
        final deleteProgram = widget.program.toDeletedProgram();
        database.addUserDeletedProgramList(deletedProgram: deleteProgram.toMap(), userId: userModel.userId);
        widget.reloadPage?.call();
        Navigator.of(context).pop();
    }
  }

  void _faveOnTap() async {
    if (isFaved) {
      database.removeUserFave(
          id: !userIsCreator ? widget.program.author : userModel.userId,
          faveIdToRemove: widget.program.id!);
      AppMethods.showToast(context, message: AppLanguage.toastMessageOnUnFaved);
    } else {
      Fave fave = Fave(
          id: widget.program.id!,
          faveDate: TimeStamp.now(),
          type: FaveType.program,
          videoStudyAuthor: widget.program.author);
      currentUserInfo.favesList!.add(fave.id);
      await database.addUserFave(
          id: !userIsCreator ? widget.program.author : userModel.userId, faveAsMap: fave.toMap());
      AppMethods.showToast(context, message: AppLanguage.toastMessageOnFaveProgram);
    }
    widget.reloadPage?.call();
    Navigator.pop(context);
  }

  void _reportOnTap() {
    if (isReported) {
      AppMethods.showToast(context, message: AppLanguage.toastMessageOnAlreadyReported);
    } else {
      launchReportDialog(context,
          itemId: widget.program.id!, reportSourceType: ReportSourceType.program, onDone: () async {
        Report report = Report(
            type: ReportType.program,
            id: widget.program.id!,
            reportDate: TimeStamp.now(),
            videoStudyAuthor: widget.program.author);
        currentUserInfo.reports!.add(report);
        await database.addUserReport(
            id: !userIsCreator ? widget.program.author : userModel.userId,
            reportAsMap: report.toMap());
        widget.reloadPage?.call();
        Navigator.pop(context);
      });
    }
  }

  void _loadProgramCreatorCredentials() async {
    if(_programCreatorUserInfo != null){
      Credentials userCredentials = _programCreatorUserInfo!.credentials ?? Credentials.fromMap({});
    if (userCredentials.certifications != null) {
      List<Certification> userCerts = userCredentials.certifications!;
      for (Certification cert in userCerts) {
        if (cert.isVerified && cert.acronym.isNotEmpty) {
        if (cert.isVerified && cert.acronym.isNotEmpty) {
          if (mounted) {
            setState(() {
              creatorCertLicensure.add(cert);
            });
          }
        }
      }

      List<Degree> userAssociationDegree = userCredentials.degrees!;
      for (Degree degree in userAssociationDegree) {
        if (
            degree.isVerified &&
            degree.fullText.isNotEmpty &&
            degree.fullText.toLowerCase().contains("associate")) {
          if (mounted) {
            setState(() {
              creatorAssociationDegree.add(degree);
            });
          }
        }
      }

      List<Degree> userBachDegree = userCredentials.degrees!;
      for (Degree degree in userBachDegree) {
        if (
            degree.isVerified &&
            degree.fullText.isNotEmpty &&
            degree.fullText.toLowerCase().contains("bach")) {
          if (mounted) {
            setState(() {
              creatorBachDegree.add(degree);
            });
          }
        }
      }
      List<Degree> userMastDegree = userCredentials.degrees!;
      for (Degree degree in userMastDegree) {
        if (
            degree.isVerified &&
            degree.fullText.isNotEmpty &&
            degree.fullText.toLowerCase().contains("mast")) {
          if (mounted) {
            setState(() {
              creatorMasterDegree.add(degree);
            });
          }
        }
      }

      List<Residency> userDocResidency = userCredentials.residency!;
      for (Residency degree in userDocResidency) {
        if (
            degree.isVerified &&
            degree.fullText.isNotEmpty ) {
          if (mounted) {
            setState(() {
              creatorResidency.add(degree);
            });
          }
        }
      }

      List<Fellowship> userDocFellowShips = userCredentials.fellowship!;
      for (Fellowship degree in userDocFellowShips) {
        if (
            degree.isVerified &&
            degree.fullText.isNotEmpty ) {
          if (mounted) {
            setState(() {
              creatorFellowships.add(degree);
            });
          }
        }
      }

      List<Degree> userDocDegree = userCredentials.degrees!;
      for (Degree degree in userDocDegree) {
        if (
            degree.isVerified &&
            degree.fullText.isNotEmpty &&
            degree.fullText.toLowerCase().contains("doc")) {
          if (mounted) {
            setState(() {
              creatorPhdDegree.add(degree);
            });
          }
        }
      }
    }
    }
  }
  }

  Widget _editIconDropTarget(Alignment alignment) => EditIconDragTarget(
      alignment: alignment,
      onDrop: (Alignment alignment) => setState(() => searchAlignment = alignment));

  void _editIconOnTap() {
    if (widget.program.isEditable) {
      Navigator.of(context).pop();
      SlidingPopUp.slidingPopUpBottom(context,
          key: _spuKey,
          title: _getSlidingPUTitle,
          child: ProgramEditCreateDialogContent(widget.program, isEdit: true,
              onIsGroupChange: (bool isGroup) {
            setState(() => _isGroupProgram = isGroup);
            _spuKey.currentState?.setTitle(_getSlidingPUTitle);
          }, onDone: (Program updatedProgram) async {
            await database.updateProgram(updatedProgram.id!, updatedProgram.toMap());
            _popLoadingIndicatorAndForm();
            widget.onChangeProgram?.call();
          }),
          height: SlidingPopUpHeight.almostFull);
    } else {
      widget.program.planHasBeenSet
          ? AppMethods.showToast(context, message: AppLanguage.clientMustFirstRespondToPlan)
          : AppDialog.titledDialog(context,
              height: DialogPopUpHeight.halfPlus,
              title: AppLanguage.updateAgenda,
              content: PersonalProgramNewClientPlanPopUp(
                program: widget.program,
              ));
    }
  }

  _popLoadingIndicatorAndForm() {
    Navigator.of(context).pop();
    Navigator.of(context).pop();
  }

  String get _getSlidingPUTitle => _isGroupProgram == null
      ? AppLanguage.newProgram
      : _isGroupProgram!
          ? AppLanguage.groupProgram
          : AppLanguage.personalProgram;
}

class OptionsMenu extends StatefulWidget {
  final bool userIsCreator;
  final bool isFaved;
  final bool isReported;
  final bool isDraft;
  final Function(IconData iconTapped) handleTap;

  const OptionsMenu({
    super.key,
    required this.userIsCreator,
    required this.isFaved,
    required this.isReported, required this.handleTap, required this.isDraft
  });

  @override
  State<OptionsMenu> createState() => _OptionsMenuState();
}

class _OptionsMenuState extends State<OptionsMenu> {
  bool _isExpanded = true;
  int? _activeOptionIndex;
  Timer? _resetTimer;

  void _showLabel(int index, IconData icon) {
    if(_activeOptionIndex == index){
      _resetTimer?.cancel();
      if (mounted) {
        setState(() {
          _activeOptionIndex = null;
        }); 
      }
      widget.handleTap(icon);
    } else {
          setState(() {
      _activeOptionIndex = index;
    });
    }

    _resetTimer?.cancel();
    _resetTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _activeOptionIndex = null;
        });
      }
    });
  }

Widget _buildOption(
  int index,
  IconData icon,
  String confirmLabel, [
  Color? color,
]) {
  final isActive = _activeOptionIndex == index;

  const double expandedWidth = 80;
  const double iconSize = 35;

  return GestureDetector(
    onTap: () => _showLabel(index, icon),
    child: Padding(
      padding: const EdgeInsets.only(bottom: 8.0, right: 1),
      child: SizedBox(
        width: expandedWidth,
        height: iconSize,
        child: Stack(
          children: [
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: isActive ? expandedWidth : iconSize,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(isActive ? 20 : 15),
                ),
                alignment: Alignment.center,
                child: isActive
                    ? Text(
                        confirmLabel,
                        style: TextStyle(
                          fontSize: 12,
                          color: color ?? Colors.black,
                        ),
                        textAlign: TextAlign.center,
                      )
                    : Icon(icon, size: 18, color: color ?? Colors.black),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}


  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    int index = 0;

    if (widget.userIsCreator) {
      items.add(_buildOption(index++, Icons.edit_sharp, AppLanguage.editQuestion));
    }
    if (!widget.userIsCreator) {
      items.add(_buildOption(index++, Icons.mail, AppLanguage.contactQuestion));
    }
    if (widget.userIsCreator) {
      items.add(_buildOption(index++, Icons.copy, AppLanguage.duplicateQuestion));
    }

    if(!widget.isDraft) {
      items.add(_buildOption(
      index++,
      widget.isFaved ? Icons.bookmark : Icons.bookmark_border_outlined,
      widget.isFaved ? AppLanguage.unFaveQuestion : AppLanguage.faveQuestion,
    ));
    }

    if (!widget.userIsCreator) {
      items.add(_buildOption(
        index++,
        widget.isReported ? Icons.flag_rounded : Icons.flag_outlined,
        AppLanguage.reportQuestion,
      ));
    }

    if (widget.userIsCreator) {
      items.add(_buildOption(
        index++,
        Icons.delete,
        AppLanguage.deleteQuestion,
        Colors.red,
      ));
    }

return Padding(
  padding: const EdgeInsets.all(8),
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _isExpanded
            ? Column(
                key: const ValueKey("expanded"),
                children: [...items, const SizedBox(height: 8)],
              )
            : const SizedBox.shrink(key: ValueKey("collapsed")),
      ),

      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
                _activeOptionIndex = null;
              });
            },
            child: Container(
              width: 35,
              height: 30,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _isExpanded
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    ],
  ),
);
  }
}
