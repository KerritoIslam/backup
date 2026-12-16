import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

ValueNotifier<double> heightNotifier = ValueNotifier<double>(0.0);
final DraggableScrollableController sheetController = DraggableScrollableController();

class SlidingPopUp {
  static slidingPopUpBottom(
    BuildContext context, {
    required Widget child,
    required SlidingPopUpHeight height,
    String? title,
    Widget? titleWidget,
    String? backgroundImage,
    bool snapToPositions = true,
    Key? key,
    ValueChanged<bool>? onChanged,
  }) => SlidingPopUp.baseSlidingPopUp(
      context,
      child,
      height,
      title: title,
      titleWidget: titleWidget,
      backgroundImage: backgroundImage,
      snapToPositions: snapToPositions,
      key: key,
      onChanged: onChanged,
    );

  static baseSlidingPopUp(BuildContext context, Widget child, SlidingPopUpHeight height,
      {String? title,
      Widget? titleWidget,
      String? backgroundImage,
      bool snapToPositions = true,
      Key? key,
      ValueChanged<bool>? onChanged}) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.transparent,
      barrierColor: AppColors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(Dimensions.HUGE_ROUNDING))),
      clipBehavior: Clip.hardEdge,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (BuildContext context) {
        bool isClosing = false;
        double currentExtent = _getHeightRatio(height);

        return NotificationListener<DraggableScrollableNotification>(
          onNotification: (notification) {
            if (notification.extent <= 0.1 && !isClosing) {
              isClosing = true;
              Navigator.of(context).pop();
            }
            currentExtent = notification.extent;
            heightNotifier.value = MediaQuery.of(context).size.height * notification.extent;
            return true;
          },
          child: DraggableScrollableSheet(
            controller: sheetController,
            initialChildSize: _getHeightRatio(height),
            minChildSize: snapToPositions
                ? _getHeightRatio(SlidingPopUpHeight.xxsmall)
                : _getHeightRatio(height),
            maxChildSize: snapToPositions
                ? _getHeightRatio(SlidingPopUpHeight.almostFull)
                : _getHeightRatio(height),
            snap: snapToPositions,
            snapSizes: snapToPositions
                ? [
                    _getHeightRatio(SlidingPopUpHeight.xxsmall),
                    _getHeightRatio(SlidingPopUpHeight.half),
                    _getHeightRatio(SlidingPopUpHeight.almostFull),
                  ]
                : null,
            builder: (BuildContext context, ScrollController scrollController) {
              SlidingPopUpHeight currentHeight =
                  _getCurrentHeight(currentExtent);

              return SizedBox(
                height: MediaQuery.of(context).size.height * currentExtent,
                child: ClipRRect(
                  borderRadius: BorderRadius.vertical(
                      top: Radius.circular(Dimensions.HUGE_ROUNDING)),
                  child: GlassContainer(
                    border: Border(),
                    height: MediaQuery.of(context).size.height * currentExtent,
                    rounding: BorderRadius.zero,
                    opacity: 0.7,
                    child: ValueListenableBuilder<double>(
                      valueListenable: heightNotifier,
                      builder: (context, height, _) {
                        return Scaffold(
                          resizeToAvoidBottomInset: false,
                          backgroundColor: AppColors.transparent,
                          body: SingleChildScrollView(
                            controller: scrollController,
                            physics: BouncingScrollPhysics(),
                            child: SizedBox(
                              height: max(
                                MediaQuery.of(context).size.height * currentExtent,
                                height
                              ),
                              child: MainPopUpContent(
                                key: key,
                                height: currentHeight,
                                title: title,
                                titleWidget: titleWidget,
                                child: Expanded(
                                  child: child,
                                ),
                              ),
                            ),
                          ),
                        );
                      }
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  static double _getHeightRatio(SlidingPopUpHeight height) {
    final modifiers = {
      SlidingPopUpHeight.full: .99,
      SlidingPopUpHeight.almostFull: .95,
      SlidingPopUpHeight.large: .75,
      SlidingPopUpHeight.mediumPlus: .71,
      SlidingPopUpHeight.medium: .625,
      SlidingPopUpHeight.half: .5,
      SlidingPopUpHeight.small: .3,
      SlidingPopUpHeight.xxsmall: .05,
    };
    return modifiers[height]!;
  }

  // Add helper method to determine current height enum based on extent
  static SlidingPopUpHeight _getCurrentHeight(double extent) {
    if (extent >= _getHeightRatio(SlidingPopUpHeight.almostFull)) {
      return SlidingPopUpHeight.almostFull;
    } else if (extent >= _getHeightRatio(SlidingPopUpHeight.half)) {
      return SlidingPopUpHeight.half;
    } else {
      return SlidingPopUpHeight.xxsmall;
    }
  }
}

class MainPopUpContent extends StatefulWidget {
  const MainPopUpContent(
      {super.key,
      required this.child,
      required this.height,
      this.title,
      this.titleWidget,
      this.backgroundImage});

  final Widget child;
  final SlidingPopUpHeight height;
  final String? title;
  final Widget? titleWidget;
  final String? backgroundImage;

  @override
  State<MainPopUpContent> createState() => MainPopUpContentState();
}

class MainPopUpContentState extends State<MainPopUpContent> {
  late String? _title;

  @override
  void initState() {
    super.initState();
    _title = widget.title;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.max,
      children: [
        Space(),
        if (widget.titleWidget != null) ...[
          _titleUnderline(context, child: widget.titleWidget!)
        ] else ...[
          if (_title != null)
            _titleUnderline(context,
                child: TextDisplay(
                    text: _title!,
                    fontWeight: FontWeight.bold,
                    fontSize: FontSize.xlargeplus,
                    fontColor: FontColor.darkest)),
        ],
        widget.child
      ],
    );
  }

  void setTitle(String newTitle) => setState(() => _title = newTitle);

  Widget _titleUnderline(BuildContext context, {required Widget child}) => Container(
      alignment: Alignment.center,
      width: MediaQuery.of(context).size.width,
      decoration:
          BoxDecoration(border: Border(bottom: BorderSide(width: 2, color: AppColors.white))),
      child: child);
}

enum SlidingPopUpHeight {
  full,
  almostFull,
  large,
  mediumPlus,
  medium,
  half,
  small,
  xxsmall
}

enum SlidingPopUpStartPosition { top, bottom }
