import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/screens/seek/widgets/intensity_selectors.dart';
import 'package:mura/widgets/sliding_tray.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

import 'widgets/text_search.dart';

enum TrayPosition { open, closed }

class SearchTray extends StatefulWidget {
  const SearchTray({
    super.key,
    required this.isSesh,
    required this.screenWidth,
    required this.trayPosition,
    required this.onSlideUp,
    required this.onSlideDown,
    required this.onTapLowIntensityFilter,
    required this.lowIntensitySelected,
    required this.onTapMidIntensityFilter,
    required this.midIntensitySelected,
    required this.onTapHighIntensityFilter,
    required this.highIntensitySelected,
    required this.searchController,
    required this.trayClosedHeight,
    required this.trayOpenHeight,
    required this.filterIconVisible,
  });

  final bool isSesh;
  final double screenWidth;
  final TrayPosition trayPosition;
  final VoidCallback onSlideUp;
  final VoidCallback onSlideDown;
  final VoidCallback onTapLowIntensityFilter;
  final bool lowIntensitySelected;
  final VoidCallback onTapMidIntensityFilter;
  final bool midIntensitySelected;
  final VoidCallback onTapHighIntensityFilter;
  final bool highIntensitySelected;
  final TextEditingController searchController;
  final double trayClosedHeight;
  final double trayOpenHeight;
  final bool filterIconVisible;

  @override
  State<SearchTray> createState() => _SearchTrayState();
}

class _SearchTrayState extends State<SearchTray> {
  final double iconSize = 30;
  Timer? timer;
  int searchHintIndex = 0;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    timer = Timer.periodic(
      const Duration(milliseconds: 1500),
          (timer) {
        int length =  AppLanguage.searchHints.length;
        searchHintIndex == length - 1 ? searchHintIndex = 0 : searchHintIndex++;
        setState(() {});
      },
    );
  }

  @override
  void dispose() {
    super.dispose();
    timer?.cancel();
    _focusNode.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlidingTray(
        slidingTrayOrientation: SlidingTrayOrientation.vertical,
        height: widget.trayPosition == TrayPosition.closed
            ? widget.trayClosedHeight
            : widget.trayOpenHeight,
        onSlideDown: widget.onSlideDown,
        onSlideUp: widget.onSlideUp,
        child: SizedBox(
            width: widget.screenWidth,
            height: widget.trayPosition == TrayPosition.closed
                ? widget.trayClosedHeight
                : widget.trayOpenHeight,
            child: Padding(
                padding: EdgeInsets.symmetric(vertical: Dimensions.THIN_MARGIN),
                child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                  if (widget.trayPosition == TrayPosition.open)
                    SizedBox(
                      height: 10,
                    ),
                  Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                              flex: 7,
                              child: TextSearch(
                                focusNode: _focusNode,
                                hintFontSize: widget.trayPosition == TrayPosition.open
                                    ? FontSize.normal.fontSize
                                    : FontSize.large.fontSize,
                                textFontSize: widget.trayPosition == TrayPosition.open
                                    ? FontSize.normal.fontSize
                                    : FontSize.large.fontSize,
                                searchIconSize: widget.trayPosition == TrayPosition.open
                                    ? FontSize.xxlarge.fontSize
                                    : FontSize.huge.fontSize,
                                filterIconSize: widget.trayPosition == TrayPosition.open ? 16 : 19,
                                onPressed: widget.trayPosition == TrayPosition.open
                                    ? widget.onSlideUp
                                    : widget.onSlideDown,
                                hintText:  AppLanguage.searchHints[searchHintIndex],
                                searchController: widget.searchController,
                                searchHintIndex: searchHintIndex,
                                filterIconVisible: widget.filterIconVisible,
                              )),
                          Space(
                            spacing: Spacing.small,
                          ),
                          Expanded(
                            flex: 3,
                            child: Transform.scale(
                              scaleX: 1,
                              child: IntensitySelectors(
                                onTapLowIntensityFilter: widget.onTapLowIntensityFilter,
                                lowIntensitySelected: widget.lowIntensitySelected,
                                onTapMidIntensityFilter: widget.onTapMidIntensityFilter,
                                midIntensitySelected: widget.midIntensitySelected,
                                onTapHighIntensityFilter: widget.onTapHighIntensityFilter,
                                highIntensitySelected: widget.highIntensitySelected,
                                iconSize: iconSize,
                                iconPaddingReceived: EdgeInsets.all(2),
                                actionStepView: true,
                              ),
                            ),
                          ),
                        ],
                      ))
                ]))));
  }
}