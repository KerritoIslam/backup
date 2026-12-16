import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/checklist.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/sesh_calendar_display.dart';
import 'package:mura/widgets/intensity_icon.dart';
import 'package:mura/widgets/sesh/widgets/info_tag.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'widgets/dropdown_divider.dart';
import 'widgets/gender_icons.dart';
import 'widgets/join_enter_button.dart';
import 'widgets/weather_icon.dart';
import 'package:geolocator/geolocator.dart';

class ExpandedViewContent extends StatefulWidget {
  const ExpandedViewContent(
      {super.key,
      required this.currentPosition,
      required this.sesh,
      required this.joinDisabled,
      required this.onTapJoin,
      required this.onTapEnter,
      required this.checklist});
  final Checklist checklist;
  final Position? currentPosition;
  final Sesh sesh;
  final bool joinDisabled;
  final VoidCallback onTapJoin;
  final VoidCallback onTapEnter;

  @override
  State<ExpandedViewContent> createState() => _ExpandedViewContentState();
}

class _ExpandedViewContentState extends State<ExpandedViewContent>
    with TickerProviderStateMixin {
  double iconSize = 50;
  late UserModel userModel;
  late Database database;
  String errorMessage = "";
  bool showSeshBeVigilantWarning = true;
  bool userIsParticipantInSesh = false;
  AnimationController? calenderDisplayAnimationController;
  Animation<double>? calenderDisplayAnimation;
  bool _isForwardAnimation = true;

  @override
  void initState() {
    super.initState();
    calenderDisplayAnimationController =
        AnimationController(vsync: this, duration: Duration(milliseconds: 200));
    calenderDisplayAnimation = Tween(begin: 1.0, end: 1.3).animate(
        CurvedAnimation(
            parent: calenderDisplayAnimationController!,
            curve: Curves.easeInOut));
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    userIsParticipantInSesh =
        widget.sesh.participantIds.contains(userModel.userId);
    return Expanded(
        child: Stack(
      children: [_scrollableSeshIconList, _joinEnterButtonFixed],
    ));
  }

  Widget get _scrollableSeshIconList => Container(
        width: double.infinity,
        decoration: BoxDecoration(
            image: DecorationImage(
                image: AssetImage(Assets.dropdown_background),
                fit: BoxFit.fill)),
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN),
          scrollDirection: Axis.horizontal,
          children: [
            _startsCountdown,
            DropDownDivider(),
            _villagersCount,
            DropDownDivider(),
            _spanDuration,
            DropDownDivider(),
            GenderIcons(sesh: widget.sesh, iconSize: iconSize),
            DropDownDivider(),
            _intensityIcons,
            DropDownDivider(),
            WeatherIcon(
                currentPosition: widget.currentPosition,
                seshLocation: widget.sesh.location,
                userModel: userModel,
                isVirtual: widget.sesh.isVirtual),
            DropDownDivider(),
            _calendarIcon,
            _buttonSizedSpacer
          ],
        ),
      );

  Widget get _startsCountdown => InfoTag(
      keyText:
          _isUserParticipant() ? AppLanguage.started : widget.sesh.key,
      value: _isUserParticipant() ? "-" : widget.sesh.countdown ?? "");

  Widget get _villagersCount => InfoTag(
      keyText: widget.sesh.villagers ?? "",
      value: widget.sesh.participantNumber ?? "");

  Widget get _spanDuration =>
      InfoTag(keyText: AppLanguage.span, value: widget.sesh.duration ?? "-");

  Widget get _intensityIcons => Padding(
      padding: EdgeInsets.symmetric(vertical: Dimensions.NORMAL_MARGIN),
      child: IntensityIcon(seshProgram: widget.sesh));

  Widget get _calendarIcon => Container(
        width: MediaQuery.of(context).size.width *
            Dimensions.SESHVIEW_DD_PARTITION_WIDTH_FACTOR,
        alignment: Alignment.center,
        child: GestureDetector(
          onTap: () {
            if (_isForwardAnimation) {
              calenderDisplayAnimationController!.forward();
              _isForwardAnimation = !_isForwardAnimation;
              Future.delayed(Duration(milliseconds: 1500), () {
                if (_isForwardAnimation == false) {
                  calenderDisplayAnimationController!.reverse();
                  _isForwardAnimation = !_isForwardAnimation;
                }
              });
            } else {
              calenderDisplayAnimationController!.reverse();
              _isForwardAnimation = !_isForwardAnimation;
            }
          },
          child: AbsorbPointer(
            child: ScaleTransition(
              scale: calenderDisplayAnimation!,
              child: CalendarDisplay(
                date: widget.sesh.calenderStartTime,
              ),
            ),
          ),
        ),
      );

  Widget get _buttonSizedSpacer =>
      sp.Space(customWidth: joinEnterButtonWidth(context) * 1.2);

  Widget get _joinEnterButtonFixed => Positioned.fill(
        child: Align(
          alignment: Alignment.centerRight,
          child: Container(
              height: double.infinity,
              padding: EdgeInsets.symmetric(
                  vertical: Dimensions.LARGE_MARGIN,
                  horizontal: Dimensions.NORMAL_MARGIN),
              decoration: _decoration,
              child: joinEnterButton(
                context,
                joinDisabled: widget.joinDisabled,
                onTapJoin: widget.onTapJoin,
                sesh: widget.sesh,
                userIsParticipantInSesh: userIsParticipantInSesh,
                checklist: widget.checklist,
                onTapEnter: widget.onTapEnter,
              )),
        ),
      );

  BoxDecoration get _decoration => BoxDecoration(
          image: DecorationImage(
              image: AssetImage(Assets.dropdown_background), fit: BoxFit.fill),
          boxShadow: [
            BoxShadow(
              blurRadius: 15,
              spreadRadius: 0.3,
              color: AppColors.black.withOpacity(0.7),
              offset: Offset(-3, 5),
            ),
          ]);

  bool _isUserParticipant() {
    if (!widget.sesh.isRecurring &&
        widget.sesh.hasStarted &&
        !widget.sesh.participantIds.contains(userModel.userId)) {
      return true;
    }
    return false;
  }
}
