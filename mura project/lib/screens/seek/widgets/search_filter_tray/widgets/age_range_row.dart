import 'package:flutter/material.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/screens/seek/widgets/search_filter_tray/widgets/arrow_icon.dart';
import 'package:mura/widgets/space.dart';

class AgeRangeRow extends StatefulWidget {
  const AgeRangeRow(
      {super.key,
      required this.startRangeValues,
      required this.endRangeValues,
      required this.textColor,
      required this.increment,
      required this.decrement});
  final String startRangeValues;
  final String endRangeValues;
  final Color textColor;
  final Function() increment;
  final Function() decrement;

  @override
  State<AgeRangeRow> createState() => _AgeRangeRowState();
}

class _AgeRangeRowState extends State<AgeRangeRow> {
  bool _isStartActive = false;
  bool _isEndActive = false;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ArrowIcon(
          isActive: _isStartActive,
          activeAsset: Assets.active_left_arrow,
          inActiveAsset: Assets.inactive_left_arrow,
          stop: double.parse(widget.startRangeValues) <= AppConstants.nonMinorMinAge,
          onRelease: () {
            setState(() {
              _isStartActive = false;
            });
          },
          onHold: () {
            setState(() {
              _isStartActive = true;
              _isEndActive = false;
            });
            widget.decrement();
          },
        ),
        Space(spacing: Spacing.small),
        Container(
          padding: EdgeInsets.symmetric(vertical: Dimensions.THIN_MARGIN),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadiusExtension.thickBorderRadius,
          ),
          width: 75,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
                decoration: BoxDecoration(
                    color: _isStartActive ? AppColors.mainAccent : AppColors.transparent,
                    borderRadius: BorderRadius.all(Radius.circular(5))),
                child: Text(
                  widget.startRangeValues,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _isStartActive ? AppColors.white : widget.textColor),
                ),
              ),
              Space(spacing: Spacing.xsmall),
              Text(
                "-",
                style: TextStyle(fontWeight: FontWeight.bold, color: widget.textColor),
              ),
              Space(spacing: Spacing.xsmall),
              Container(
                padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
                decoration: BoxDecoration(
                    color: _isEndActive ? AppColors.mainAccent : AppColors.transparent,
                    borderRadius: BorderRadius.all(Radius.circular(5))),
                child: Text(
                  widget.endRangeValues,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _isEndActive ? AppColors.white : widget.textColor),
                ),
              ),
            ],
          ),
        ),
        Space(spacing: Spacing.small),
        ArrowIcon(
          stop: double.parse(widget.endRangeValues) >= AppConstants.maximumAge,
          isActive: _isEndActive,
          activeAsset: Assets.active_right_arrow,
          inActiveAsset: Assets.inactive_right_arrow,
          onRelease: () {
            setState(() {
              _isEndActive = false;
            });
          },
          onHold: () {
            setState(() {
              _isEndActive = true;
              _isStartActive = false;
            });
            widget.increment();
          },
        ),
      ],
    );
  }
}
