import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/extensions/int.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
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
import 'package:mura/widgets/intensity_icon.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';
import 'package:mura/widgets/text_display.dart';
import 'functions/modes_display.dart';
import 'functions/program_location_string.dart';
import 'widgets/info_row.dart';
import 'functions/days_periods.dart';
import 'widgets/top_row.dart';
import 'widgets/bottom_row.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/widgets/icon_fill_stack.dart';
import 'package:geolocator/geolocator.dart';

class ProgramViewMainViewContent extends StatefulWidget {
  const ProgramViewMainViewContent(
      {super.key,
      required this.checklist,
      required this.program,
      required this.height,
      this.reloadPage,
      this.profileView = false,
      this.isFave = false,
      this.isReported = false,
      required this.userInfo,
      this.isAgenda = false,
      this.onUnFave,
      this.currentPosition,
      this.isBcast = false,
      this.isProgramScreens = false,
      this.onProgramEdit,
      this.onChangeProgram});

  final Position? currentPosition;
  final Checklist checklist;
  final Program program;
  final double height;
  final Function()? reloadPage;
  final bool profileView;
  final bool isFave;
  final bool isReported;
  final UserInfo userInfo;
  final bool isAgenda;
  final Function(String)? onUnFave;
  final bool isBcast;
  final bool isProgramScreens;
  final VoidCallback? onChangeProgram;
  final Function(Program)? onProgramEdit;
  final double iconSize = 20;

  @override
  State<ProgramViewMainViewContent> createState() =>
      ProgramViewMainViewContentState();
}

class ProgramViewMainViewContentState
    extends State<ProgramViewMainViewContent> {
  late UserModel userModel;
  late Database database;
  late bool hasPlanUpdated;
  late Timer _timer;
  late final ValueNotifier<String?> _timeNotifier;
  bool _isFaved = false;

  @override
  void initState() {
    _timeNotifier = ValueNotifier<String?>(null);
    _isFaved = widget.isFave;
    _timer = Timer.periodic(AppConstants.animationDuration, (timer) {
      _timeNotifier.value = widget.program.nextOccurenceTimeString;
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
    if (widget.program.isGroup ?? false) {
      hasPlanUpdated = true;
    } else if (widget.program.isPlanSentToClient || (widget.program.isPlanSentToClient && !widget.program.isPlanDeclined)) {
      hasPlanUpdated = true;
    } else {
      hasPlanUpdated = false;
    }
    double iconSize = 20;
    return Stack(
          children: [
            SizedBox(
              height: widget.height,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _avatar,
                  Space(spacing: Spacing.small),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                              children: [
                                if (widget.isAgenda && !widget.isProgramScreens)
                                  _agendaTopRow,
                                if (!widget.isAgenda) _nonAgendaTopRow,
                              ],
                              ),
                            ),
                            if (widget.profileView && !widget.isFave) _messageReadIndicator
                          ],
                        ),
                        Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [_modeRow]),
                        Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [_freqAvailRow]),
                        _timeRow,
                        Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [_locationRow]),
                        if (widget.isAgenda) _ageRow,
                        if (!widget.profileView && !widget.isAgenda || widget.isFave) ...[
                          Space(),
                          BottomRow(
                            isBcast : widget.isBcast,
                            currentPosition : widget.currentPosition,
                            checklist: widget.checklist,
                            program: widget.program,
                            reloadPage: widget.reloadPage,
                            isAgenda: widget.isAgenda,
                            currentUserInfo: widget.userInfo,
                          )
                        ]
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (widget.profileView && widget.isFave)
            if (widget.profileView && widget.isFave)
              Positioned(
                top: -4, 
                right: -4, 
                child: _faveStar(iconSize)),
            if (widget.isAgenda || (widget.profileView && !widget.isFave))
              Positioned(
                  bottom: 3,
                  right: 3,
                  child: IntensityIcon(
                    seshProgram: widget.program,
                    size: iconSize * 1.4,
                    alignment: Alignment.bottomRight,
                  ))
          ],
        );
  }

  Widget get _messageReadIndicator => (widget.program.chatId == null)
      ? SizedBox.shrink()
      : DatabaseWidget(
          databaseCall: database.getChatParticipant(chatId: widget.program.chatId!, memberId: userModel.userId),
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
              text: unreadMessages,
              fontWeight: FontWeight.w900,
              fontColor: FontColor.white,
            ),
          ),
        );
      });
  }

  Widget get _avatar => Padding(
        padding: const EdgeInsets.all(1.0),
        child: Avatar(
          height: widget.height - 2,
          width: MediaQuery.of(context).size.width * .32,
          sourceUrl: widget.program.avatar,
          shouldRound: false,
          borderRadius: widget.isAgenda || widget.isProgramScreens ? null : BorderRadius.only(
                  topRight: Radius.circular(Dimensions.CARD_ROUNDING),
                  bottomRight: Radius.circular(Dimensions.CARD_ROUNDING),
                ),
        ),
      );

  Widget get _nonAgendaTopRow => TopRow(
      onProgramEdit: widget.onProgramEdit,
      program: widget.program,
      reloadPage: widget.reloadPage,
      isReported: widget.isReported,
      isBcast: widget.isBcast,
      showEllipses: !widget.profileView,
      profileView: widget.profileView,
      faveIcon: _faveStar(widget.iconSize),
      userInfo: widget.userInfo);

  Widget get _agendaTopRow => TopRow(
        isAgenda: true,
        program: widget.program,
        reloadPage: widget.reloadPage,
        isReported: widget.isReported,
        isBcast: widget.isBcast,
        userInfo: widget.userInfo,
        profileView: widget.profileView,
        faveIcon: _faveStar(widget.iconSize),
        showEllipses: false,
      );

  Widget get _modeRow => Expanded(
          child: InfoRow(
        textKey: AppLanguage.mode,
        textValue: [getModesString(widget.program)],
        isAgenda: widget.isAgenda,
        program: widget.program,
      ));

  Widget get _freqAvailRow {
    return Expanded(
        child: InfoRow(
            textKey: widget.program.isGroup!
                ? AppLanguage.freq
                : AppLanguage.availability,
            textValue:
                ["${getFrequencyString(widget.program)}${getMonthlyOccurenceString(widget.program)} ${getDaysString(widget.program)}"],
            isAgenda: widget.isAgenda,
            program: widget.program,),
      );
  }
  
  Widget get _timeRow {
    return ValueListenableBuilder<String?>(
      valueListenable: _timeNotifier,
      builder: (context, timeString, _) {
        if (hasPlanUpdated) {
          if (widget.program.nextOccurenceDateTime?.add(Duration(minutes: 25)).hasPassed ?? true) {
            widget.program.nextOccurenceDateTime = widget.program.nextOccurrenceStartTime();

            if (!(widget.program.nextOccurenceDateTime?.add(Duration(minutes: 25)).hasPassed ?? true)) {
              database.updateProgram(widget.program.id ?? "", widget.program.toMap());
            }
          }
        }
        return InfoRow(
            textKey: AppLanguage.timeTag,
            textValue: (widget.profileView && !widget.isFave && hasPlanUpdated)
                ? [widget.program.nextOccurenceTimeString]
                : [getPeriods(widget.program)],
            isAgenda: widget.isAgenda,
            program: widget.program,
          );
      }
    );
  }

  Widget get _locationRow => Expanded(
      flex: 7,
      child: InfoRow(
        textKey: AppLanguage.loc,
        textValue: [getlocationString(widget.program, widget.userInfo)],
        isAgenda: widget.isAgenda,
        program: widget.program,
      )
    );

  Widget _faveStar(iconSize) => IconFillStack(
        selectedWidget: 
        TappableIcon(
          Icons.bookmark,
          size: 25,
          color: AppColors.spcardcolor,
          onTap: () async {
            AppMethods.showToast(context, message: AppLanguage.toastMessageOnUnFaved);
            setState(() {
              _isFaved = false;
            });
            await Future.delayed(AppConstants.waitUntilDelete);
            database.removeUserFave(faveIdToRemove: widget.program.id!);
            widget.onUnFave?.call(widget.program.id!);
          }),
        unselectedWidget: TappableIcon(
          Icons.bookmark_outline,
          size: 30,
          color: AppColors.white,
          onTap: () async {
            AppMethods.showToast(context, message: AppLanguage.toastMessageOnUnFaved);
            widget.onUnFave?.call(widget.program.id!);
            setState(() {
              _isFaved = false;
            });
            await Future.delayed(AppConstants.waitUntilDelete);
            database.removeUserFave(faveIdToRemove: widget.program.id!);
          },
        ),
        isSelected: _isFaved,
        fillLeft: 2.5,
        fillTop: 1.8,
      );

  Widget get _ageRow => InfoRow(
      textKey: AppLanguage.age,
      textValue: [widget.program.ageRangeString],
      isAgenda: widget.isAgenda,
      program: widget.program,
    );

  void refreshState() => setState(() {});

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
  static int getPriceButtonFlex(String rateString) {
    int stringLength = rateString.length;
    if (stringLength > 14) return 3;
    if (stringLength > 9) {
      return 2;
    } else {
      return 1;
    }
  }
}

