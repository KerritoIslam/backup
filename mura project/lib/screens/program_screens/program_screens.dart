import 'package:flutter/material.dart';
import 'package:geoflutterfire3/geoflutterfire3.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/participant.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/screens/program_screens/pages/program_study.dart';
import 'package:mura/screens/program_screens/pages/program_chat.dart';
import 'package:mura/screens/program_screens/pages/program_agenda/program_agenda.dart';
import 'package:mura/screens/program_screens/pages/program_track.dart';
import 'package:mura/screens/program_screens/pages/program_videos.dart';
import 'package:mura/screens/program_screens/widgets/personal_client_popup.dart';
import 'package:mura/screens/program_screens/widgets/personal_plan_pop_up/personal_plan_popup.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/pages.dart';
import 'package:mura/widgets/program/widgets/main_view_content/main_view_content.dart';
import 'package:geolocator/geolocator.dart';

class ProgramScreens extends StatefulWidget {
  const ProgramScreens(
      {super.key,
      required this.program,
      this.currentPosition,
      this.onReturnPop,
      required this.showPopUpOnEnter,
      this.lastOpened});
  final Position? currentPosition;
  final Program program;
  final DateTime? lastOpened;
  final VoidCallback? onReturnPop;
  final Function()? showPopUpOnEnter;

  @override
  State<ProgramScreens> createState() => _ProgramScreensState();
}

class _ProgramScreensState extends State<ProgramScreens> with RouteAware {
  late final PageController _pageController;
  final GlobalKey<ProgramViewMainViewContentState> _mainViewContentKey =
      GlobalKey<ProgramViewMainViewContentState>();

  late UserModel userModel;
  late Database database;
  bool loading = true;
  Position? _currentPosition;

  @override
  void initState() {
     WidgetsBinding.instance.addPostFrameCallback((_) {
    _pageController = PageController();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.showPopUpOnEnter?.call());
    _pageController.addListener(_addPageControllerListeners);
    database = Database(userId: userModel.userId);
    _getCurrentLocationAndUpdateMember();
     });
    super.initState();
  }

  @override
  void dispose() {
    _pageController.removeListener(_addPageControllerListeners);
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);

    return PopScope(
      onPopInvoked: (didPop) async {
        if(widget.program.chatId != null){
          await database.updateMemberInSeshProgramChat(
            chatId: widget.program.chatId!,
            updatedChatMember: {
              AppConstants.userId: userModel.userId,
              AppConstants.basedInPosition: null,
            },
            memberUserId: userModel.userId,
          );
        }
      },
      child: DatabaseWidget(
        databaseCall: database.downloadProgramStream(widget.program.id ?? ""),
        showLoading: false,
        assignId: true,
        pageGenerator: (rawData) {
          Program currentProgram = rawData.isNotEmpty ? Program.fromMap(rawData) : widget.program;
          _checkForNewClients(currentProgram);
          return DatabaseWidget(
            databaseCall: database.downloadProgramParticipantsStream(programId: currentProgram.id ?? ""),
            downloadMethod: DownloadMethod.stream,
            isDownloadingCollection: true,
            assignId: true,
            pageGenerator: (Map<String, dynamic> rawData) {
              List<Map<String, dynamic>> listPartMaps = rawData[AppConstants.content];
              currentProgram.participants = listPartMaps
                  .map((partMap) => Participant.fromMap(partMap))
                  .toList();
              return SwipeablePage(
                pageController: _pageController,
                showPageCircles: true,
                title: AppLanguage.program,
                hasAppBar: true,
                rightAction: RightAction.none,
                secondAction: SecondAction.none,
                onRightAction: () {},
                onLeftAction: () => widget.onReturnPop?.call(),
                initialPageIndex: 1,
                removePreambleIndices: const [2],
                backgroundImage: Assets.sesh_program_chat_background,
                seshProgram: widget.program,
                pages: [
                  ProgramAgenda(
                    mainViewContentKey: _mainViewContentKey,
                    program: currentProgram,
                    isProgramScreens: true,
                    onChangeProgram: () => _mainViewContentKey.currentState?.refreshState(),
                    reloadPage: () {
                    }
                  ),
                  ProgramChat(
                      pageController: _pageController,
                      chatId: currentProgram.chatId!,
                      program: currentProgram,
                      lastOpened: widget.lastOpened),
                  // ProgramTrack(
                  //   program: currentProgram,
                  //   pageController: _pageController,
                  // ),
                  ProgramStudy(
                      programStudyIds: currentProgram.linkedStudys,
                      program: currentProgram,
                      programAuthorId: currentProgram.author,
                      onDeleteRemoveStudy: (String postId) => setState(() {
                        currentProgram.linkedStudys.removeWhere((id) => id == postId);
                      })),
                  ProgramVideos(
                    programVideoIds: currentProgram.linkedVideos,
                    program: currentProgram,
                    programAuthorId: currentProgram.author,
                    onDeleteRemoveVideo: (String videoId) => setState(() {
                      currentProgram.linkedVideos.removeWhere((id) => id == videoId);
                    }),
                    onAddVideo: (String videoId) => setState(() {
                      currentProgram.linkedVideos.add(videoId);
                    }),
                  )
                ],
              );    
            },
          );
        },
        downloadMethod: DownloadMethod.stream,
      ),
    );
  }

  // If personal program, check to see if new client has joined
  void _checkForNewClients(Program program) async {
    if (_isPersonalProgAndIsAuthor && program.hasNewClient) {
      AppDialog.multiPageSwipeableDialog(
        context,
        barrierDismissible: false,
        title: AppLanguage.personalProgramNewClientPopUpHeader,
        pages: personalProgramNewClientPopUpScreens(context, _pageController),
      );
      program.personalProgramStage = PersonalProgramStage.awaitingFDUpdate;
      database.updateProgram(program.id!, program.toMap());
    }
  }

  // If there is a new client and the plan has not yet been sent, show the agenda pop up
  //   every time the author lands on agenda screen
  void _addPageControllerListeners() {
    if (_pageController.page == 0 &&
        _isPersonalProgAndIsAuthor &&
        (widget.program.awaitingFDUpdate || widget.program.isPlanDeclined)) {
      AppDialog.titledDialog(context,
          height: DialogPopUpHeight.halfPlus,
          title: AppLanguage.updateAgenda,
          content: PersonalProgramNewClientPlanPopUp(program: widget.program));
    }
  }

  bool get _isPersonalProgAndIsAuthor {
    return !widget.program.isGroup! && widget.program.author == userModel.userId;
  }


    _getCurrentLocationAndUpdateMember() async {
    final geo = GeoFlutterFire();
    if (widget.currentPosition != null) {
      _currentPosition = widget.currentPosition!;
      await updateChatMember(geo);
      setState(() {
        loading = false;
      });
    } else {
      setState(() {
        loading = false;
      });
    }
  }

  Future<dynamic> updateChatMember(GeoFlutterFire geo) async {
    return await database.updateMemberInSeshProgramChat(
        chatId: widget.program.chatId!,
        updatedChatMember: {
          AppConstants.userId: userModel.userId,
          AppConstants.basedInPosition: geo
              .point(
                  latitude: _currentPosition!.latitude,
                  longitude: _currentPosition!.longitude)
              .data,
        },
        memberUserId: userModel.userId);
  }
}
