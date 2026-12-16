import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/extensions/int.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/chat_member.dart';
import 'package:mura/objects/checklist.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/avatar.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/sesh/widgets/main_view_content/widgets/ellipses_tappable.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/icon_fill_stack.dart';

import '../expanded_view_content/widgets/join_enter_button.dart';
import 'widgets/distance_away.dart';
import 'widgets/tags_container.dart';
import 'widgets/title.dart';
import 'package:mura/miscellaneous/AppMethods.dart';

class MainViewContent extends StatefulWidget {
  const MainViewContent(
      {super.key,
      required this.checklist,
      required this.sesh,
      required this.onTagClick,
      this.reloadPage,
      this.profileView = false,
      this.inSeekScreen = false,
      this.isFaved = false,
      required this.userInfo,
      required this.joinDisabled,
      required this.onTapJoin,
      required this.onTapEnter,
      // this.onUnFave,
      this.isBcast = false});
  final Checklist checklist;
  final Sesh sesh;
  final Function(String value)? onTagClick;
  final UserInfo userInfo;
  final Function()? reloadPage;
  final bool profileView;
  final bool inSeekScreen;
  final bool isFaved;
  final bool joinDisabled;
  final VoidCallback onTapJoin;
  final VoidCallback onTapEnter;
  // final Function(String)? onUnFave;
  final bool isBcast;

  @override
  State<MainViewContent> createState() => _MainViewContentState();
}

class _MainViewContentState extends State<MainViewContent> {
  late Database database;
  late UserModel userModel;
  bool userIsParticipantInSesh = false;
  late Timer _timer;
  late final ValueNotifier _timeNotifier;
  bool _isfaved = false;


  @override
  void initState() {
    _isfaved = widget.isFaved;
    _timeNotifier = ValueNotifier(null);
    _timer = Timer.periodic(Duration(milliseconds: 500), (timer) {
      _timeNotifier.value = timer.tick;
    });
    super.initState();
  }

  @override
  void dispose() {
    _timer.cancel();
    _timeNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    userIsParticipantInSesh = widget.sesh.participantIds.contains(userModel.userId);
    return Expanded(
        child: Row(children: [_leftAvatarTitleTagsSection, _rightEllipsesDistanceFaveSection]));
  }

  Widget get _leftAvatarTitleTagsSection => Expanded(
      flex: 10,
      child: Column(children: [
        Space(spacing: Spacing.small),
        _avatarTitleRow,
        Space(spacing: Spacing.xsmall,),
        Expanded(
          flex: 4,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Space(spacing: Spacing.small),
            if (widget.profileView && widget.isFaved || widget.isBcast) _startTimeAndDistanceIfFavedAndProfileView,
            if ((!widget.profileView || !widget.isFaved) && !widget.isBcast)
              Expanded(child: TagsContainer(tags: widget.sesh.tags,onTagClick: widget.onTagClick,)),
          ]),
        ),
        Space(spacing: Spacing.small),
      ]));

  Widget get _avatarTitleRow => Expanded(
      flex: 8,
      child: Row(
        children: [
          Space(spacing: Spacing.small),
          Expanded(
              flex: 3,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    DatabaseWidget(
                      databaseCall: database.getUserInfoStream(userId: widget.sesh.author),
                      pageGenerator: (userData) => Avatar(
                      height: 35,
                      width: 30,
                      sourceUrl: UserInfo.fromMap(userData).avatar,
                      tapDisabled: true,
                      ),
                      downloadMethod: DownloadMethod.stream),
                    Space(),
                    Expanded(
                      child: SeshTitle(title: widget.sesh.title),
                    )
                  ])
                ],
              )),
        ],
      ));

  Widget get _startTimeAndDistanceIfFavedAndProfileView => Expanded(
          child: Row(children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              children: <TextSpan>[
                TextSpan(text: AppLanguage.starts),
                    TextSpan(
                      text:
                          " ${widget.sesh.startTime?.formattedTime.replaceAll(' ', '').toLowerCase()} ${widget.sesh.startTime?.dayName} ${widget.sesh.startTime?.formattedDate()}",
                    ),
                    TextSpan(text: " | ${widget.sesh.distanceString(inMiles: true)}mi. ${AppLanguage.away}"),
              ],
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ]));

  Widget get _rightEllipsesDistanceFaveSection => Expanded(
        flex: 3,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
              if (widget.profileView && !widget.isFaved) _messageReadIndicator,
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                  if (!widget.profileView && !widget.inSeekScreen && !widget.isBcast) DistanceAway(sesh: widget.sesh),
                  if (widget.profileView && !widget.isFaved) _countdownWidget,
                  if (!widget.inSeekScreen) ...[
                    Space(spacing: Spacing.large),
                  ] else ...[
                    Space(spacing: Spacing.small),
                    DistanceAway(
                      sesh: widget.sesh,
                      inSeekScreen: true,
                    ),
                    _ellipses
                  ]
                ]),
              ),
              if (widget.profileView && widget.isFaved) 
                  _joinEnterButton,
              Space(spacing: Spacing.small),
            ]),
            if (widget.isFaved && widget.profileView) Positioned(top: -4, right: -4, child: _faveStar)
          ],
        ),
      );

  Widget get _countdownWidget => Container(
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING)),
      child: ValueListenableBuilder(
          valueListenable: _timeNotifier,
          builder: (context, _, __) {
            if (widget.sesh.nextOccurenceDateTime?.add(Duration(minutes: 25)).hasPassed ?? true) {
              widget.sesh.nextOccurenceDateTime = widget.sesh.calenderStartTime;
              if (!(widget.sesh.nextOccurenceDateTime?.add(Duration(minutes: 25)).hasPassed ?? true)) {
                database.updateSesh(widget.sesh.id ?? "", widget.sesh.toMap());
              }
            }
            return TextDisplay(text: widget.sesh.countdown ?? "", 
                maxLines: 1,
                fontWeight: FontWeight.bold,
                fontSize: FontSize.xlargeplus, 
                fontColor: (widget.sesh.countdown?.contains("-") ?? false) ? FontColor.error : FontColor.black);
          }
        ));

  Widget get _messageReadIndicator => (widget.sesh.chatId == null)
      ? SizedBox.shrink()
      : DatabaseWidget(
          databaseCall: database.getChatParticipant(chatId: widget.sesh.chatId!, memberId: userModel.userId),
          assignId: true,
          pageGenerator: (rawdata) => _readLastMessageIndicator(rawdata),
          downloadMethod: DownloadMethod.stream);

  Widget _readLastMessageIndicator(Map<String, dynamic> rawMap) {
    ChatMemberInfo memberInfo = ChatMemberInfo.fromMap(rawMap);
    return FutureBuilder<int>(
      future: database.getUnreadMessagesCount(
        isSeshProgram: false,
        chatId: memberInfo.chatId,
        lastOpened: memberInfo.lastOpened ?? DateTime.now()),
      builder: (context, snapshot) {
        String unreadMessages = snapshot.data?.customMaxRangePlus(99) ?? "";
        bool hasReadLastMessage = (snapshot.data ?? 0) == 0;
        return Container(
          width: _getCircleWidth(unreadMessages),
          margin: EdgeInsets.only(right: Dimensions.SLIM_MARGIN),
          height: _getCircleWidth(unreadMessages),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: !hasReadLastMessage ? AppColors.mainAccent : AppColors.transparent,
          ),
          child: Center(
            child: TextDisplay(
              text: unreadMessages == "0" ? "" : unreadMessages,
              fontWeight: FontWeight.w900,
              fontColor: FontColor.white,
            ),
          ),
        );
      });
  }

  Widget get _joinEnterButton => DatabaseWidget(
      databaseCall: database.getChatParticipant(chatId: widget.sesh.chatId ?? "", memberId: userModel.userId),
      pageGenerator: (Map<String, dynamic> data) => Padding(
        padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
        child:  joinEnterButton(context,
            onTapEnter: widget.onTapEnter,
            joinDisabled: widget.joinDisabled,
            onTapJoin: widget.onTapJoin,
            sesh: widget.sesh,
            lastOpened: ChatMemberInfo.fromMap(data).lastOpened,
            userIsParticipantInSesh: userIsParticipantInSesh,
            isFaveSection: true,
            checklist: widget.checklist),
      ),
      downloadMethod: DownloadMethod.stream);

  Widget get _ellipses =>
      EllipsesTappable(
        sesh: widget.sesh,
        reloadPage: widget.reloadPage,
        isFaved: widget.isFaved,
        checklist: widget.checklist,
      );

  Widget get _faveStar => IconFillStack(
        selectedWidget: TappableIcon(
          Icons.bookmark,
          size: 25,
          color: AppColors.spcardcolor,
          onTap: () async {
            AppMethods.showToast(context, message: AppLanguage.toastMessageOnUnFaved);
            setState(() {
              _isfaved = false;
            });
            await Future.delayed(Duration(seconds: 3));
            database.removeUserFave(faveIdToRemove: widget.sesh.id!);
            widget.reloadPage?.call();
          }),
        unselectedWidget: TappableIcon(
          Icons.bookmark_outline,
          size: 30,
          color: AppColors.white,
          onTap: () async {
            AppMethods.showToast(context, message: AppLanguage.toastMessageOnUnFaved);
            setState(() {
              _isfaved = false;
            });
            await Future.delayed(Duration(seconds: 3));
            database.removeUserFave(faveIdToRemove: widget.sesh.id!);
            widget.reloadPage?.call();
          },
        ),
        isSelected: _isfaved,
        fillLeft: 2.5,
        fillTop: 1.8,
      );

  double _getCircleWidth(String unreadMessages) {
    switch (unreadMessages.length) {
      case 0:
      case 1:
      case 2:
        return Dimensions.SMALL_ICON_SIZE;
      case 3:
        return Dimensions.MEDIUM_CARD_ROUNDING;
      default:
        return Dimensions.SMALL_ICON_DIAM;
    }
  }

}
