import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/extensions/int.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/chat_member.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/objects/fave.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/objects/notification/notification.dart';
import 'package:mura/objects/program_poll.dart';
import 'package:mura/objects/report.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/widgets/chat/main_page_content/functions/show_invite_button.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/invite/invite_user_list_widget.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/dialogs/bcast_dialog.dart';
import 'package:mura/widgets/dialogs/program_agenda_pu.dart';
import 'package:mura/widgets/dialogs/report_dialog.dart';
import 'package:mura/widgets/goal/goal_list.dart';
import 'package:mura/widgets/health_card/functions/show_health_card.dart';
import 'package:mura/widgets/options_menu.dart';
import 'package:mura/widgets/popups/private_chat_popup.dart';
import 'package:mura/widgets/program_dialog_content/program_dialog_content.dart';
import 'package:mura/widgets/program_poll/poll_dialog/poll_dialog.dart';
import 'package:mura/widgets/sesh_dialog_content/sesh_dialog_content.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/invite/invite_user_list_widget.dart'
    as invite;

class EllipsesTappable extends StatefulWidget {
  const EllipsesTappable(
      {super.key,
      this.program,
      this.sesh,
      this.reloadPage,
      required this.isFaved,
      required this.isReported,
      this.onProgramEdit,
      required this.userId,
      required this.databasePassed,
      required this.currentUserInfo,
      required this.showNotification});

  final Program? program;
  final Sesh? sesh;
  final Function()? reloadPage;
  final bool isFaved;
  final bool isReported;
  final String userId;
  final Function()? onProgramEdit;
  final UserInfo currentUserInfo;
  final Database databasePassed;
  final Function(ValueNotifier<List<MuraNotification>>) showNotification;

  @override
  State<EllipsesTappable> createState() => _EllipsesTappableState();
}

class _EllipsesTappableState extends State<EllipsesTappable> {
  bool userIsCreator = false;
  bool? _isGroupProgram;
  bool userIsSG = false;
  UserInfo? authorUserInfo;
  UserInfo? currentUserInfo;
  final GlobalKey<MainPopUpContentState> _spuKey =
      GlobalKey<MainPopUpContentState>();
  late final ValueNotifier<List<MuraNotification>> _notificationsList;

  bool loading = false;
  late Database database;
  late UserModel userModel;
  bool isDown = false;
  bool isSesh = false;
  double iconSize = kToolbarHeight * 0.65;

  AsyncSnapshot? _nextPollSnap;
  ProgramPoll? _nextPoll;
  bool firstTapPchat = true;
  bool firstTapBell = true;
  bool showNotification = false;
  bool showInvite = false;
  bool showBcast = true;

  @override
  void initState() {
    super.initState();
    checkIfShowInfo();
    _notificationsList = ValueNotifier<List<MuraNotification>>([]);
    database = Database(userId: widget.userId);
    if (widget.program != null) {
      downloadUserInfo(widget.program!.author);
    } else if (widget.sesh != null) {
      downloadUserInfo(widget.sesh!.author);
    }
    if(widget.currentUserInfo.userId.isEmpty){
      downloadCurrentUserInfo(widget.userId);
    } else {
      currentUserInfo = widget.currentUserInfo;
    }
  }

  @override
  void dispose() {
    _notificationsList.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    if (widget.program != null) {
      userIsCreator = userModel.userId == widget.program!.author;
    } else if (widget.sesh != null) {
      userIsCreator = userModel.userId == widget.sesh!.author;
    }
    userIsSG = widget.program != null
        ? userModel.userId == widget.program!.specialGuest
        : false;
    isSesh = widget.sesh != null;
    _isGroupProgram = widget.program != null;

    return Align(
        alignment: Alignment.topRight,
        child: OptionsMenu(
            listItems: [
              if (userIsCreator)
                OptionsMenuItem(
                  icon: Icons.edit,
                  text: TextDisplay(
                      text: AppLanguage.edit,
                      fontColor: FontColor.primary,
                      fontSize: FontSize.large),
                  onTap: () {
                    setState(() {
                      isDown = false;
                    });
                    if(widget.sesh != null){
                      Sesh oldSesh = widget.sesh!;
                SlidingPopUp.slidingPopUpBottom(context,
                  // key: _spuKey,
                  height: SlidingPopUpHeight.almostFull,
                  title: AppLanguage.currentSesh,
                  child: Expanded(
                      child: SeshDialogContent(widget.sesh!,
                      isEdit: true,
                      onDone: (Sesh sesh) async {
                        database.updateSesh(sesh.id!, sesh.toMap(), oldSesh: oldSesh);
                        widget.reloadPage?.call();
                      },
                    )));
                    } else {
                      widget.onProgramEdit!();
                    }
                  },
                  isLast: false,
                ),
              if (userIsCreator && !isSesh)
                OptionsMenuItem(
                  icon: Icons.notifications_none,
                  customChild: _bellPchatIcon,
                  text: TextDisplay(
                      text: AppLanguage.bell,
                      fontColor: FontColor.primary,
                      fontSize: FontSize.large),
                  onTap: () => {},
                  isLast: false,
                ),
              if (!isSesh)
                OptionsMenuItem(
                  icon: Icons.show_chart,
                  text: TextDisplay(
                      text: AppLanguage.goal,
                      fontColor: FontColor.primary,
                      fontSize: FontSize.large),
                  onTap: () async {
                    Navigator.pop(context);
                    _onGoalTap();
                  },
                  isLast: false,
                ),
              if (!isSesh)
                OptionsMenuItem(
                  icon: Icons.health_and_safety,
                  text: TextDisplay(
                      text: AppLanguage.healthCard,
                      fontColor: FontColor.primary,
                      fontSize: FontSize.large),
                  onTap: () async {
                    Navigator.pop(context);
                    if (userIsCreator) {
                      final snap = await database
                          .getSeshProgramChatParticipants(
                              chatId: widget.program!.chatId!)
                          .first;
                      List<String> participantIds;
                      if (snap is QuerySnapshot<Map<String, dynamic>>) {
                        participantIds = snap.docs.map((d) => d.id).toList();
                      } else if (snap is QuerySnapshot) {
                        participantIds =
                            snap.docs.map((d) => d.id as String).toList();
                      } else if (snap is DocumentSnapshot) {
                        participantIds =
                            snap.exists ? <String>[snap.id] : <String>[];
                      } else {
                        participantIds = <String>[];
                      }
                      participantIds.remove(widget.program!.author);

                      _onTapHealthCardButton(participantIds);
                    } else {
                      showHealthCard(context,
                          healthCardUserId: userModel.userId,
                          program: widget.program,
                          alreadyInProgram: true);
                    }
                  },
                  isLast: false,
                ),
              OptionsMenuItem(
                icon: Icons.group_add,
                iconColor: showInvite
                    ? AppColors.feintDark
                    : AppColors.feintDark.withOpacity(0.6),
                text: TextDisplay(
                    text: AppLanguage.invite,
                    fontColor: showInvite
                        ? FontColor.primary
                        : FontColor.opacityFeintText,
                    fontSize: FontSize.large),
                onTap: () {
                  if (!showInvite) return;
                  Navigator.pop(context);
                  _onTapInviteButton();
                },
                isLast: false,
              ),
              OptionsMenuItem(
                icon: MdiIcons.bullhorn,
                iconColor: showBcast
                    ? AppColors.feintDark
                    : AppColors.feintDark.withOpacity(0.6),
                text: TextDisplay(
                    text: AppLanguage.bcast,
                    fontColor: showBcast
                        ? FontColor.primary
                        : FontColor.opacityFeintText,
                    fontSize: FontSize.large),
                onTap: () {
                  Navigator.pop(context);
                  if (widget.sesh != null) {
                    bcastDialog(
                      context,
                      title: widget.sesh!.title,
                      type: BcastType.sesh,
                      typeId: widget.sesh!.id!,
                    );
                  } else if (widget.program != null) {
                    bcastDialog(
                      context,
                      title: widget.program!.title,
                      type: BcastType.program,
                      typeId: widget.program!.id!,
                    );
                  }
                },
                isLast: !userIsCreator,
              ),
              if (userIsCreator && !isSesh)
                OptionsMenuItem(
                  icon: Icons.mail,
                  customChild: _messagePchatIcon,
                  text: TextDisplay(
                      text: AppLanguage.pchat,
                      fontColor: FontColor.primary,
                      fontSize: FontSize.large),
                  onTap: () => {},
                  isLast: false,
                ),
              if (userIsCreator && !isSesh)
                OptionsMenuItem(
                  icon: Icons.bar_chart,
                  text: TextDisplay(
                      text: AppLanguage.poll,
                      fontColor: FontColor.primary,
                      fontSize: FontSize.large),
                  onTap: () async {
                    Navigator.pop(context);
                    openPoll();
                  },
                  isLast: false,
                ),
              if (userIsCreator)
                OptionsMenuItem(
                  isExpel: true,
                  text: TextDisplay(
                      text: AppLanguage.expel,
                      fontColor: FontColor.primary,
                      fontSize: FontSize.large),
                  onTap: () async {
                    Navigator.pop(context);
                    try {
                      final snap = await database
                          .getSeshProgramChatParticipants(
                              chatId: isSesh ? widget.sesh!.chatId! : widget.program!.chatId!)
                          .first;
                      List<String> participantIds;
                      if (snap is QuerySnapshot<Map<String, dynamic>>) {
                        participantIds = snap.docs.map((d) => d.id).toList();
                      } else if (snap is QuerySnapshot) {
                        participantIds =
                            snap.docs.map((d) => d.id as String).toList();
                      } else if (snap is DocumentSnapshot) {
                        participantIds =
                            snap.exists ? <String>[snap.id] : <String>[];
                      } else {
                        participantIds = <String>[];
                      }
                      participantIds.remove(isSesh ? widget.sesh!.author : widget.program!.author);

                      _onTapExpelButton(participantIds);
                    } catch (e) {
                      print(e.toString() + widget.sesh!.chatId!);
                    }
                  },
                  isLast: true,
                ),
            ],
            customChild: Icon(
              Icons.more_vert_rounded,
              color: AppColors.white,
              size: Dimensions.MEDIUM_ICON_SIZE,
            ),
            customOnTapDown: () => setState(() {
                  print("HESSSSS");
                  isDown = true;
                }),
            customOnTapUp: () => setState(() {
                  print("HESSSSS2");
                  isDown = false;
                }),
            sentProgram: true));
  }

  void downloadUserInfo(String id) async {
    final user = await database.downloadUserInfo(userId: id);
    if (user.data() == null) return;
    authorUserInfo =
        UserInfo.fromSnapshot(user, userId: id);

    setState(() {
      loading = false;
    });
  }

  void downloadCurrentUserInfo(String id) async {
    final user = await database.downloadUserInfo(userId: id);
    if (user.data() == null) return;
    currentUserInfo =
        UserInfo.fromSnapshot(user, userId: id);

    setState(() {
      loading = false;
    });
  }

  void _onGoalTap() => SlidingPopUp.slidingPopUpBottom(context,
      height: SlidingPopUpHeight.half,
      title: widget.program!.isGroup!
          ? AppLanguage.programGoal
          : AppLanguage.clientsGoal,
      child: SizedBox(
          height: MediaQuery.of(context).size.height * .4,
          child: GoalList(
            goals: [widget.program!.goal ?? Goal()],
            editTitleOnly: true,
            hasAccess: userIsCreator,
            selectableDays: widget.program!.occurrences!.daysList,
            programView: true,
            groupProgram: widget.program!.isGroup!,
            onGoalTitleChange: (String newTitle) {
              widget.program!.goal?.title = newTitle;
              database.updateProgram(
                  widget.program!.id!, widget.program!.toMap());
            },
            upsert: (int index, Goal goal, bool isEdit) {
              widget.program!.goal = goal;
              database.updateProgram(
                  widget.program!.id!, widget.program!.toMap());
            },
            program: widget.program,
          )));

  void _onTapExpelButton(Iterable<String> participants) {
    SlidingPopUp.baseSlidingPopUp(
      context,
      UserListView(
        isExpel: true,
        isSesh: isSesh,
        onProgramChanged: (_) => {},
        seshProgram: isSesh ? widget.sesh : widget.program,
        participants: participants.toList(),
        groupsCount: participants.length,
        currentUserInfo: authorUserInfo!,
        authorId: isSesh ? widget.sesh!.author : widget.program!.author,
        onExpel: (memberInfo) async {
          await AppMethods.wrapActionInPopUpLoadingScreen(context,
              () async => await _runExpelActions(memberInfo, isSesh: isSesh));
          _showExpelledToast();
        },
      ),
      SlidingPopUpHeight.almostFull,
    );
  }

  void _onTapHealthCardButton(Iterable<String> participants) {
    SlidingPopUp.baseSlidingPopUp(
      context,
      UserListView(
        isExpel: false,
        isSesh: false,
        isHealthCard: true,
        onProgramChanged: (_) => {},
        seshProgram: widget.program,
        participants: participants.toList(),
        groupsCount: participants.length,
        currentUserInfo: authorUserInfo!,
        authorId: widget.program!.author,
        onHC: (userInfo) {
          showHealthCard(context,
              healthCardUserId: userInfo.userId,
              program: widget.program,
              alreadyInProgram: true);
        },
      ),
      SlidingPopUpHeight.almostFull,
    );
  }

  Future<void> _runExpelActions(UserInfo memberInfo, {required isSesh}) =>
      _expelParticipant(memberInfo, isSesh);

  Future<void> _expelParticipant(UserInfo memberInfo, bool isSesh) async =>
      isSesh
          ? await database.expelFromSesh(
              seshId: widget.sesh!.id!,
              seshChatId: widget.sesh!.chatId!,
              userToRemoveId: memberInfo.userId,
              userToRemoveName: memberInfo.firstName)
          : await database.expelFromProgram(
              program: widget.program!,
              programChatId: widget.program!.chatId!,
              userToRemoveId: memberInfo.userId,
              userToRemoveName: memberInfo.firstName);

  void _showExpelledToast() =>
      AppMethods.showToast(context, message: AppLanguage.expelled);

  int _compareDate(ChatMemberInfo a, ChatMemberInfo b) {
    if (a.dateJoinedChat == null && b.dateJoinedChat == null) return 0;
    if (a.dateJoinedChat == null) return -1;
    if (b.dateJoinedChat == null) return 1;
    return a.dateJoinedChat!.compareTo(b.dateJoinedChat!);
  }

  Future<void> _onTapInviteButton() async {
     database = Database(userId: widget.userId);
    if (widget.program != null) {
      Program program = widget.program!;
      final snap = await database
          .getSeshProgramChatParticipants(chatId: widget.program!.chatId!,)
          .first;
      List<String> participantIds;
      if (snap is QuerySnapshot<Map<String, dynamic>>) {
        participantIds = snap.docs.map((d) => d.id).toList();
      } else if (snap is QuerySnapshot) {
        participantIds = snap.docs.map((d) => d.id as String).toList();
      } else if (snap is DocumentSnapshot) {
        participantIds = snap.exists ? <String>[snap.id] : <String>[];
      } else {
        participantIds = <String>[];
      }
      SlidingPopUp.baseSlidingPopUp(
          context,
          FutureBuilder<int?>(
            future: database.getUserGroupsCount(isSesh: false, forUserId: widget.userId),
            builder: (context, snapshot) => invite.UserListView(
              seshProgram: program,
              isSesh: false,
              participants: participantIds.toList(),
              currentUserInfo: widget.currentUserInfo,
              groupsCount: snapshot.data == null ? 1 : snapshot.data!,
              authorId: authorUserInfo!.userId,
            ),
          ),
          SlidingPopUpHeight.almostFull);
    } else if (widget.sesh != null) {
      print("HELLO! " + widget.userId);
      Sesh sesh = widget.sesh!;
      final snap = await database
          .getSeshProgramChatParticipants(chatId: sesh.chatId!)
          .first;
      List<String> participantIds;
      if (snap is QuerySnapshot<Map<String, dynamic>>) {
        participantIds = snap.docs.map((d) => d.id).toList();
      } else if (snap is QuerySnapshot) {
        participantIds = snap.docs.map((d) => d.id as String).toList();
      } else if (snap is DocumentSnapshot) {
        participantIds = snap.exists ? <String>[snap.id] : <String>[];
      } else {
        participantIds = <String>[];
      }
      SlidingPopUp.baseSlidingPopUp(
          context,
          FutureBuilder<int?>(
            future: database.getUserGroupsCount(isSesh: true,forUserId: widget.userId),
            builder: (context, snapshot) => invite.UserListView(
              seshProgram: sesh,
              isSesh: true,
              participants: participantIds.toList(),
              currentUserInfo: currentUserInfo ?? widget.currentUserInfo,
              groupsCount: snapshot.data == null ? 1 : snapshot.data!,
              authorId: authorUserInfo!.userId,
            ),
          ),
          SlidingPopUpHeight.almostFull);
    }
  }

  Widget _programPollDialog(
          Database database, List<ChatMemberInfo> allMembers) =>
      ProgramPollDialog(
          bcastedPoll: null,
          nextPoll: _nextPoll,
          onPollChange: (ProgramPoll editedPoll) => () {},
          members: allMembers,
          showAllTabs: widget.program!.currentPollId != null,
          program: widget.program!);

  Future<void> openPoll() async {
    if (widget.program != null && widget.program?.nextPollId != null) {
      Future(() async {
        try {
          final data = await database.downloadProgramPoll(
              pollId: widget.program!.nextPollId!);
          if (!mounted) return;
          setState(() {
            _nextPollSnap = AsyncSnapshot.withData(ConnectionState.done, data);
          });
          Map<String, dynamic> dataClean =
              DatabaseCleaningMethods.purifyDatabaseSnapshot(
                  _nextPollSnap!.data,
                  assignId: true);
          ProgramPoll poll = ProgramPoll.fromMap(dataClean);
          _nextPoll = poll;
          final List<ChatMemberInfo> finalSortedList = await database
              .getSeshProgramChatParticipants(chatId: widget.program!.chatId!)
              .first
              .then((snap) {
            final docs = (snap as QuerySnapshot).docs;
            final members = docs.map<ChatMemberInfo>((d) {
              final data = (d.data() as Map).cast<String, dynamic>();

              return ChatMemberInfo.fromMap(data);
            }).toList();
            final admin =
                members.where((m) => m.userId == widget.program!.author);
            final sg = members.where((m) => m.isSpecialGuest).toList()
              ..sort(_compareDate);
            final rest = members
                .where((m) =>
                    m.userId != widget.program!.author && !m.isSpecialGuest)
                .toList()
              ..sort(_compareDate);

            return [...admin, ...sg, ...rest];
          });
          SlidingPopUp.slidingPopUpBottom(context,
              height: SlidingPopUpHeight.almostFull,
              child: _programPollDialog(database, finalSortedList));
        } catch (e, st) {
          if (!mounted) return;
          setState(() {
            _nextPollSnap =
                AsyncSnapshot.withError(ConnectionState.done, e, st);
          });
        }
      });
    }
  }

  Widget get _messagePchatIcon => Stack(children: [
        TappableContainer(
            height: MediaQuery.of(context).size.height * .045,
            padding: EdgeInsets.symmetric(vertical: Dimensions.SLIM_MARGIN),
            onTap: () {
              if (!firstTapPchat) {
                Navigator.pop(context);
                Navigation.goToPchat(context, userId: userModel.userId);
              } else {
                firstTapPchat = false;
              }
            },
            decoration: BoxDecoration(
                border: Border(
                    bottom: BorderSide(width: 1, color: AppColors.feintDark)),
                color: Colors.white),
            child: Row(children: const [
              Icon(Icons.mail, color: AppColors.feintDark),
              Expanded(
                child: TextDisplay(
                    text: AppLanguage.pchat,
                    fontColor: FontColor.primary,
                    fontSize: FontSize.large),
              )
            ])),
        DatabaseWidget(
            databaseCall: widget.databasePassed.getUserUnreadChatsCount,
            isDownloadingMap: true,
            loadingIndicator: SizedBox.shrink(),
            pageGenerator: (Map<String, dynamic> rawData) {
              var messages = rawData[AppConstants.content] as int;
              var unreadMessages = messages.thousandsRoundedtoHundredths;
              if (messages != 0) {
                return Positioned(
                  right: 0,
                  top: 10,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: unreadMessages.length == 1
                            ? Dimensions.SLIM_MARGIN
                            : Dimensions.THIN_MARGIN),
                    decoration: BoxDecoration(
                      borderRadius:
                          BorderRadius.circular(Dimensions.HUGE_ROUNDING),
                      color: AppColors
                          .tertiaryAccent,
                    ),
                    child: TextDisplay(
                      text: unreadMessages,
                      fontColor: FontColor.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              }
              return SizedBox.shrink();
            },
            downloadMethod: DownloadMethod.future)
      ]);

  Widget get _bellPchatIcon => Stack(children: [
        TappableContainer(
            height: MediaQuery.of(context).size.height * .045,
            padding: EdgeInsets.symmetric(vertical: Dimensions.SLIM_MARGIN),
            onTap: () {
              if (!firstTapBell) {
                print("xxxx");
                Navigator.pop(context);
                widget.showNotification(_notificationsList);
              } else {
                firstTapBell = false;
              }
            },
            decoration: BoxDecoration(
                border: Border(
                    bottom: BorderSide(width: 1, color: AppColors.feintDark)),
                color: Colors.white),
            child: Row(children: const [
              Icon(
                Icons.notifications_none_rounded,
                color: AppColors.feintDark,
              ),
              Expanded(
                child: TextDisplay(
                    text: AppLanguage.bell,
                    fontColor: FontColor.primary,
                    fontSize: FontSize.large),
              )
            ])),
        DatabaseWidget(
            databaseCall: widget.databasePassed.downloadUserNotifications(),
            downloadMethod: DownloadMethod.stream,
            isDownloadingCollection: true,
            showLoading: false,
            pageGenerator: (Map<String, dynamic> rawData) {
              String unread = "";
              List<Map<String, dynamic>> mapList =
                  rawData[AppConstants.content] ?? [];
              _notificationsList.value = mapList
                  .map((notif) => MuraNotification.fromMap(notif))
                  .toList()
                ..sort(((a, b) => b.timestamp.compareTo(a.timestamp)));
              unread = _notificationsList.value
                  .where((notif) => !notif.alreadyRead)
                  .length
                  .thousandsRoundedtoHundredths;
              return unread != "0"
                  ? Positioned(
                      top: 10,
                      right: 0,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: unread.length == 1
                                ? Dimensions.SLIM_MARGIN
                                : Dimensions.THIN_MARGIN),
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(Dimensions.HUGE_ROUNDING),
                          color: AppColors
                              .tertiaryAccent, 
                        ),
                        child: TextDisplay(
                          text: unread,
                          fontColor: FontColor.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  : SizedBox.shrink();
            })
      ]);
  Future<ChatMemberInfo?> getCurrentUserChatMember({
    required Database database,
    required String chatId,
    required String userId,
  }) async {
    if (chatId.isEmpty || userId.isEmpty) return null;

    final List<ChatMemberInfo> finalSortedList = await database
        .getSeshProgramChatParticipants(chatId: widget.program != null ? widget.program!.chatId! : widget.sesh!.chatId!)
        .first
        .then((snap) {
      final docs = (snap as QuerySnapshot).docs;
      final members = docs.map<ChatMemberInfo>((d) {
        final data = (d.data() as Map).cast<String, dynamic>();

        return ChatMemberInfo.fromMap(data);
      }).toList();
      final current =
          members.where((m) => m.userId == widget.currentUserInfo.userId);
      return [...current];
    });
    if (finalSortedList.isEmpty) return null;
    return finalSortedList[0];
  }

  Future<void> checkIfShowInfo() async {
    if(widget.program != null){
      if(widget.program!.isDraft){
        setState(() {
          showBcast = false;
          showInvite = false;
        });
      }
      return;
    }
    database = Database(userId: widget.userId);
    final me = await getCurrentUserChatMember(
      database: database,
      chatId: widget.program != null ? widget.program!.chatId! : widget.sesh!.chatId!,
      userId: widget.currentUserInfo.userId,
    );
    setState(() {
      showInvite = isShowChatInvite(
          currentUserIsChatCreator: userIsCreator,
          seshProgram: widget.sesh ?? widget.program,
          member: me);
    });
  }
}
