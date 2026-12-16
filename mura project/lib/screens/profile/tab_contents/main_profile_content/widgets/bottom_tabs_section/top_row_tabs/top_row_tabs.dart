import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/pad_notes.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/tab_contents/dash_content/widgets/program_header/widgets/menu_button.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/filter_tag.dart';
import 'package:mura/widgets/goal/goal_list.dart';
import 'package:mura/widgets/options_menu.dart';
import 'package:mura/widgets/text_display.dart';

class TopRowTabs extends StatefulWidget {
  const TopRowTabs(
      {super.key,
      required this.userInfo,
      required this.userType,
      required this.profileBelongsToUser,
      required this.goalKey,
      required this.controller,
      required this.initialSelection,
      required this.scrollController});

  final UserType userType;
  final bool profileBelongsToUser;
  final String? initialSelection;
  final UserInfo userInfo;
  final GlobalKey<GoalListState> goalKey;
  final ScrollController scrollController;
  final TabController controller;

  @override
  State<TopRowTabs> createState() => _TopRowTabsState();
}

class _TopRowTabsState extends State<TopRowTabs> {
  late UserModel userModel;
  late Database database;
  bool _isDown = false;
  String? _selectedFilter;
  Iterable goalslist = [];
  int seshLength = 0;
  int upcomingSeshLength = 0;
  int programLength = 0;
  int upcomingProgramLength = 0;
  int padLength = 0;
  late bool isMura;


  @override
  void initState() {
    _selectedFilter = widget.initialSelection;
    isMura = widget.userType == UserType.mura;
    widget.userInfo
        .getUserGoals(widget.userInfo.userId)
        .then((goalList) => setState(() {
              goalslist = goalList.map((e) => e.id);
            }));
    widget.userInfo.database
        .getListOfUserJoinProgram(widget.userInfo.userId)
        .then((snapshot) => setState(() {
              final programMap = snapshot.docs;
              programLength = programMap.length;
              upcomingProgramLength = programMap
                  .where((e) {
                    final datetime = Program.fromMap(e.data() as Map<String, dynamic>).nextOccurrenceStartTime();
                    return datetime.isSameDay(DateTime.now()) && !datetime.hasPassed;
                  })
                  .length;
            }));
    widget.userInfo.database
        .getListOfUserJoinSesh(widget.userInfo.userId)
        .then((snapshot) => setState(() {
              final seshMap = snapshot.docs;
              seshLength = seshMap.length;
              upcomingSeshLength = seshMap
                  .where((e) {
                    final datetime = Sesh.fromMap(e.data() as Map<String, dynamic>).calenderStartTime;
                    return datetime.isSameDay(DateTime.now()) && !datetime.hasPassed;
                  })
                  .length;
            }));
    widget.userInfo.database.getUsersPadNotesCount(widget.userInfo.userId).then((value) => setState(() {
      padLength = value;
    }));
    super.initState();
  }
  
  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    return DatabaseWidget(
      databaseCall: database.getUserVisitedDocument(widget.userInfo.userId),
      showLoading: false,
      pageGenerator: (rawData) {
        final visitedGoalList = rawData[AppConstants.goals] ?? [];
        return SizedBox(
        width: MediaQuery.of(context).size.width,
        height: Dimensions.TABBAR_HEIGHT,
        child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
            child: Row(
              children: <Widget>[
                if (widget.profileBelongsToUser) isMura ? 
                  DatabaseWidget(
                      databaseCall: database.getUsersProgramsStream(),
                      isDownloadingCollection: true,
                      showLoading: false,
                      pageGenerator: (rawData) => ProgramHeaderMenuButton(
                          userInfo: widget.userInfo,
                          programsList: rawData[AppConstants.content] ?? [],
                          seshList: const [], 
                          filter: '',
                        ),
                      downloadMethod: DownloadMethod.stream)
                    : _optionsMenu(context),
               ]
                  .followedBy([
                    if(isMura) AppLanguage.sesh,
                    if(isMura) AppLanguage.program,
                    if(!isMura)
                    widget.userType == UserType.business ? AppLanguage.specialists : AppLanguage.goals,
                    AppLanguage.upcoming,
                    if (widget.profileBelongsToUser) AppLanguage.pad
                  ].map((filter) => FilterTag(
                        title: filter,
                        isActivevisible: _isActiveVisible,
                        badge: _getBedgeWidgetByFilter(filter, visitedGoalList),
                        selected: _selectedFilter == filter,
                        hasNewContent: _hasNewContent(filter, visitedGoalList),
                        onTap: () => _filterOnTap(filter, visitedGoalList))))
                  .toList(),
            )),
        );
      },
      downloadMethod: DownloadMethod.stream);
  }

  Widget _optionsMenu(BuildContext context) {
    String addText = "";
    if (widget.controller.index == 0) {
      addText = AppLanguage.goal;
    } else if (widget.controller.index == 2) {
      addText = AppLanguage.note;
    }
    return Padding(
      padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
      child: OptionsMenu(
        listItems: [
          if (widget.controller.index == 0 || widget.controller.index == 2)
          OptionsMenuItem(
            icon: Icons.add,
            text: TextDisplay(
                text: addText,
                fontColor: FontColor.primary,
                fontSize: FontSize.large),
            onTap: () {
              Navigator.pop(context);
              switch (widget.controller.index) {
                case 0:
                  widget.goalKey.currentState?.addGoal(context);
                  break;
                case 2:
                  AppDialog.loadingDialog(context);
                  PadNote padnote = PadNote(
                    userId: userModel.userId,
                    title: AppLanguage.padNoteTitle(padLength),
                    updateDate: DateTime.now(),
                    notes: []);
                  database.uploadPadNote(
                    padMap: padnote.toMap(),
                    onDone: (padId) {
                      padnote.noteId = padId;
                      Navigator.pop(context);
                      Navigation.openEditPadNote(context, padNote: padnote);
                    });
                  break;
                default:
                  break;
              }
            },
            isLast: widget.controller.index == 2 ? true : false,
          ),
          if (widget.controller.index != 2)
          OptionsMenuItem(
            icon: Icons.track_changes,
            text: TextDisplay(
                text: AppLanguage.track,
                fontColor: FontColor.primary,
                fontSize: FontSize.large),
            onTap: () => Navigation.goToTrack(context,
                userId: userModel.userId, previousPage: AppConstants.profile),
            isLast: true,
          )
        ],
        customChild: Opacity(
          opacity: widget.controller.index == 1 ? AppConstants.disabledOpacity : 1,
          child: Container(
            height: Dimensions.TABBAR_HEIGHT,
            width: Dimensions.TABBAR_HEIGHT - 2 * Dimensions.THIN_MARGIN,
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING)),
            child: Icon(Icons.menu, color: _isDown ? AppColors.mainAccent: AppColors.black),
          ),
        ),
        isDisabled: widget.controller.index == 1,
        customOnTapDown: () => setState(() {
          _isDown = true;
        }),
        customOnTapUp: () => setState(() {
          _isDown = false;
        }),
      ),
    );
  }
  
  void _filterOnTap(String filter, List previousGoals) async {
    if (!_isActiveVisible) {
      AppMethods.showToast(context, message: AppLanguage.villagerIsPrivateWarning);
    } else {
      if (_selectedFilter == filter) return;
      if (widget.scrollController.hasClients) await widget.scrollController.animateTo(0, duration: Duration(milliseconds: 50), curve: Curves.ease);
      setState(() {
        final String? previousFilter = _selectedFilter;
        _selectedFilter = filter;
        if (previousFilter == AppLanguage.goals && _visitedIsNotCurrent(previousGoals, goalslist)) {
          database.updateUserVisitedDocumentField(widget.userInfo.userId, AppConstants.goals, goalslist.toList());
        }
        switch (filter) {
          case AppLanguage.goals:
            widget.controller.animateTo(0);
            break;
          case AppLanguage.upcoming:
            widget.controller.animateTo(1);
            break;
          case AppLanguage.pad:
            widget.controller.animateTo(2);
            break;
          case AppLanguage.sesh:
            widget.controller.animateTo(0);
            break;
          case AppLanguage.program:
            widget.controller.animateTo(0);
            break;
          default:
            widget.controller.animateTo(3);
            break;
        }
      });
    }
  }

  Widget _getBedgeWidgetByFilter(String filter, List previousGoalList) {
    String filterCount = "0";
    switch (filter) {
      case AppLanguage.goals:
        final newList = goalslist.where((id) => !previousGoalList.contains(id));
        if (newList.isEmpty) {
          filterCount = goalslist.length.toString();
        } else {
          filterCount = newList.length.toString();
        }
        break;
      case AppLanguage.upcoming:
        int upcomingCount = upcomingProgramLength + upcomingSeshLength;
        filterCount = !widget.profileBelongsToUser
          ? "${seshLength + programLength}" 
          : upcomingCount == 0
            ? "${seshLength + programLength}"
            : "$upcomingCount";
        break;
      case AppLanguage.pad:
        filterCount = padLength.toString();
        break;
      default:
        break;
    }
    return TextDisplay(
      text: filterCount,
      fontColor: FontColor.white,
      fontSize: FontSize.mainTabTitle,
      fontWeight: FontWeight.bold,
    );
  }

  bool _visitedIsNotCurrent(Iterable previous, Iterable current) => current.any((ec) => !previous.contains(ec));
  
  bool _hasNewContent(String filter, List previous) {
    if (filter == AppLanguage.upcoming) {
      return widget.profileBelongsToUser && (upcomingProgramLength + upcomingSeshLength) != 0;
    } else if (filter == AppLanguage.goals) {
      if (widget.profileBelongsToUser) {
        return false;
      }
      return _visitedIsNotCurrent(previous, goalslist);
    }
    return false;
  }

  bool get _isActiveVisible {
    bool isUserMotivator = widget.userInfo.motivatorsList?.contains(userModel.userId) ?? false;
    bool isUserBeliever = widget.userInfo.believersList?.contains(userModel.userId) ?? false;
    bool isBelieverMotivator = isUserBeliever || isUserMotivator;
    if (!widget.profileBelongsToUser && widget.userInfo.isPrivate && !isBelieverMotivator) {
      return false;
    }
    return true;
  }
}
