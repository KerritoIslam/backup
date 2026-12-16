import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/screens/seek/widgets/age_range_slider.dart';
import 'package:mura/screens/seek/widgets/men_women_selector.dart';
import 'package:mura/screens/seek/widgets/search_filter_tray/search_tray.dart';
import 'package:mura/screens/seek/widgets/search_filter_tray/widgets/location_row.dart';
import 'package:mura/screens/seek/widgets/search_filter_tray/widgets/mode_sort_row.dart';
import 'package:mura/widgets/sliding_tray.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/swipeable_overline.dart';
import 'package:mura/widgets/toggle_button.dart';

class FilterTrayContent extends StatelessWidget {
  const FilterTrayContent({
    super.key,
    required this.isSesh,
    required this.trayPosition,
    required this.onSlideDown,
    required this.lowIntensitySelected,
    required this.midIntensitySelected,
    required this.highIntensitySelected,
    required this.onTapWomenFilter,
    required this.womenSelected,
    required this.onTapMenFilter,
    required this.menSelected,
    required this.closeTrayOnTap,
    required this.onLocationSelected,
    required this.onRangeChange,
    required this.rangeValues,
    required this.minRange,
    required this.maxRange,
    required this.modeFiltersOnPressed,
    required this.modeFilters,
    required this.trayHeight,
    this.currLocation,
    this.address,
  });

  final bool isSesh;
  final TrayPosition trayPosition;
  final VoidCallback onSlideDown;
  final bool lowIntensitySelected;
  final bool midIntensitySelected;
  final bool highIntensitySelected;
  final VoidCallback onTapWomenFilter;
  final bool womenSelected;
  final VoidCallback onTapMenFilter;
  final bool menSelected;
  final VoidCallback closeTrayOnTap;
  final Position? currLocation;
  final Function(Position) onLocationSelected;
  final String? address;
  final Function(RangeValues) onRangeChange;
  final RangeValues rangeValues;
  final double minRange;
  final double maxRange;
  final Function(String) modeFiltersOnPressed;
  final ToggleButtonList modeFilters;
  final double trayHeight;
  final double iconSize = 30;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 5,
          sigmaY: 5,
        ),
        child: Stack(
          children: [
            Container(),
            Positioned.fill(
              top: trayHeight - 50,
              child: SlidingTray(
                slidingTrayOrientation: SlidingTrayOrientation.vertical,
                height: 50,
                onSlideUp: () => closeTrayOnTap(),
                child: Container(
                  color: Colors.transparent,
                  height: 50,
                ),
              ),
            ),
            Column(children: [
              Expanded(
                  flex: isSesh ? 2 : 3,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_NORMAL_MARGIN),
                    child: Row(
                      children: [
                        Expanded(
                            flex: isSesh ? 4 : 4,
                            child: Container(
                                decoration: BoxDecoration(
                                    border: Border.all(
                                      color: AppColors.thickWhiteBorder,
                                      width: AppConstants.thickWhiteBorderWidth,
                                    ),
                                    borderRadius: BorderRadiusExtension.thickBorderRadius),
                                child: LocationRow(
                                  iconSize: iconSize,
                                  onLocationSelected: onLocationSelected,
                                  address: address,
                                  currLocation: currLocation,
                                  smallHints: !isSesh,
                                ))),
                        Space(),
                        Expanded(
                            flex: isSesh ? 0 : 6,
                            child: isSesh
                                ? Container()
                                : AgeRangeSlider(
                                    onRangeChange: onRangeChange,
                                    rangeValues: rangeValues,
                                    minRange: minRange,
                                    maxRange: maxRange,
                                  )),
                        if (!isSesh)
                          Space(
                            spacing: Spacing.normal,
                          ),
                        Expanded(
                            flex: isSesh ? 1 : 2,
                            child: Container(
                              decoration: BoxDecoration(
                                  border: Border.all(
                                    color: AppColors.thickWhiteBorder,
                                    width: AppConstants.thickWhiteBorderWidth,
                                  ),
                                  borderRadius: BorderRadiusExtension.thickBorderRadius),
                              child: MenWomenSelector(
                                iconSize: iconSize,
                                onTapWomenFilter: onTapWomenFilter,
                                womenSelected: womenSelected,
                                onTapMenFilter: onTapMenFilter,
                                menSelected: menSelected,
                              ),
                            ))
                      ],
                    ),
                  )),
              if (trayPosition == TrayPosition.open)
                Expanded(
                  flex: isSesh ? 3 : 6,
                  child: ModeSortRow(
                      isSesh: isSesh,
                      modeFilters: modeFilters,
                      modeFiltersOnPressed: modeFiltersOnPressed),
                ),
              if (trayPosition == TrayPosition.open)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SwipeableOverline(
                      width: 0.11 * MediaQuery.of(context).size.shortestSide,
                      height: 7,
                    ),
                  ],
                ),
            ]),
          ],
        ),
      ),
    );
  }
}
