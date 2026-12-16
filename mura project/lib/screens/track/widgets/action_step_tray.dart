import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/rubber_effect.dart';
import 'package:mura/widgets/sliding_tray.dart';
import 'package:mura/widgets/swipeable_overline.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';

import 'step_tray_arrows.dart';

class ActionStepsTray extends StatelessWidget {
  const ActionStepsTray({
    super.key, 
    required this.showTray,
    required this.onPanStart,
    required this.onPanUpdate,
    required this.onPanEnd,
    required this.onTap,
    required this.streamBuilder,
    required this.headerRow,
    required this.previousPage
  });

  final bool showTray;
  final Function onPanStart;
  final Function onPanUpdate;
  final Function onPanEnd;
  final VoidCallback onTap;
  final Widget streamBuilder;
  final Widget headerRow;
  final String previousPage;

  @override
  Widget build(BuildContext context) {
    double trayHeight = (AppConstants.seshProgram.contains(previousPage) ? MediaQuery.of(context).size.height * .95 : MediaQuery.of(context).size.height) * Dimensions.TRACK_MAP_REL_WIDTH_HALF;
    return AnimatedPositioned(
      top: kToolbarHeight * 2.5,
      right: 0,
      duration: Duration(seconds: 1),
      curve: Curves.fastOutSlowIn,
      child: SlidingTray(
        slidingTrayOrientation: SlidingTrayOrientation.horizontal,
        height: trayHeight,
        width: showTray
              ? MediaQuery.of(context).size.width * Dimensions.TRACK_AS_TRAY_REL_WIDTH + Dimensions.SWIPEABLE_CONTAINER_BAR_HEIGHT +Dimensions.THIN_MARGIN*2
              : MediaQuery.of(context).size.width * .1,
        child: RubberEffect(
          type: RubberEffectType.spring,
          child: GestureDetector(
                onPanStart: (details) => onPanStart(details),
                onPanUpdate: (details) => onPanUpdate(details),
                onPanEnd: (details) => onPanEnd(details),
                onTap: onTap,
                child: Center(
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: GlassContainer(
                    width: MediaQuery.of(context).size.width * Dimensions.TRACK_AS_TRAY_REL_WIDTH,
                                  height: trayHeight,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      headerRow,
                        Expanded(
                          child: streamBuilder
                        )
                                    ],
                                  ),
                                ),
                ),
                Positioned(
                  left: 0,
                  child: VerticalWhiteBar(trayHeight: trayHeight, onTap: onTap)),
              ],
            ),
          )
        ),
        ),
      ));
  }
}

class VerticalWhiteBar extends StatelessWidget {
  const VerticalWhiteBar({
    super.key,
    required this.trayHeight,
    required this.onTap,
  });

  final double trayHeight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
                  color: AppColors.transparent,
                  height: trayHeight,
                  alignment: Alignment.center,
                  child: SwipeableOverline(
      height: Dimensions.SWIPEABLE_CONTAINER_BAR_WIDTH_FACTOR * MediaQuery.of(context).size.width,
                      width: Dimensions.SWIPEABLE_CONTAINER_BAR_HEIGHT,
      onTap: onTap
    )
    );
    
  }
}

class ActionStepTrayHeaderRow extends StatelessWidget{
  const ActionStepTrayHeaderRow({
    super.key,
    required this.previousPage,
    required this.actionStepDay,
    required this.currentDay,
    required this.onClick,
    required this.headerRowText,
    this.headerTextColor = FontColor.primary});

  final String previousPage;
  final int actionStepDay;
  final DateTime currentDay;
  final Function(bool) onClick;
  final FontColor headerTextColor;
  final String headerRowText;

  @override
  Widget build(BuildContext context) {
    return Container(
        height: MediaQuery.of(context).size.height * 0.05,
        decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(Dimensions.CARD_ROUNDING))),
        child: Row(children: [
          if (_leftArrow != null) _leftArrow!,
          Expanded(
              flex: 2,
              child: TextDisplay(
                text: headerRowText,
                fontColor: headerTextColor,
                textAlign: TextAlign.center,
                fontSize: FontSize.large,
                fontWeight: FontWeight.w700,
                overflow: TextOverflow.ellipsis,
            )
          ),
          if (_rightArrow != null)
            _rightArrow!
        ]
      )
    );
  }

  Widget? get _leftArrow {
    if (previousPage != AppConstants.program && actionStepDay > 0){
      return _arrow(left: true);
    } else {return null;}
  }

  Widget? get _rightArrow {
    if (currentDay.isBefore(DateTime.now())) {
      return _arrow(left: false);
    } else {return null;}
  }

  Widget _arrow({required bool left}) {
    return StepTrayArrow(
      left: left,
      onTap: () => onClick(left)
    );
  }
}

class ActionStepClickable extends StatelessWidget {
  const ActionStepClickable({
    super.key, 
    required this.onTap,
    required this.onDoubleTap,
    required this.color,
    required this.title
  });

  final VoidCallback onTap;
  final VoidCallback onDoubleTap;
  final Color color;
  final String title;

  @override
  Widget build(BuildContext context) {
    return TappableContainer(
        onTap: onTap,
        onDoubleTap: onDoubleTap,
        height: MediaQuery.of(context).size.height * .06,
        margin: EdgeInsets.only(bottom: Dimensions.SLIM_MARGIN),
        decoration: BoxDecoration(
            color: color,
          borderRadius: BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING))
      ),
        child: Center(
          child: TextDisplay(
              text: title,
              fontColor: FontColor.button,
              fontSize: FontSize.small,
            fontWeight: FontWeight.w300
        ),
      )
    );
  }
}