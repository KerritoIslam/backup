import 'package:flutter/material.dart';

import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';

class FilterTag extends StatefulWidget {
  const FilterTag(
      {super.key,
      required this.title,
      required this.badge,
      required this.selected,
      this.hasNewContent = false,
      required this.onTap,
      this.isActivevisible = true});

  final String title;
  final Widget badge;
  final bool selected;
  final bool isActivevisible;
  final bool hasNewContent;
  final Function() onTap;

  @override
  State<StatefulWidget> createState() => _FilterTagState();
}

class _FilterTagState extends State<FilterTag> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.onTap,
      child: Padding(
        padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
        child: Opacity(
          opacity: widget.isActivevisible ? 1 : AppConstants.disabledOpacity,
          child: Stack(
            alignment: Alignment.centerRight,
            children: [
              Container(
                height: Dimensions.TABBAR_HEIGHT,
                padding: EdgeInsets.symmetric(
                    horizontal: Dimensions.SLIM_NORMAL_MARGIN),
                decoration: BoxDecoration(
                    color: widget.selected
                        ? AppColors.mainAccent
                        : AppColors.white,
                    borderRadius:
                        BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING)),
                alignment: Alignment.center,
                child: Padding(
                  padding: EdgeInsets.only(right: Dimensions.XXXLARGE_MARGIN),
                  child: TextDisplay(
                    text: widget.title,
                    fontColor:
                    widget.selected ? FontColor.white : FontColor.black,
                    fontSize: FontSize.mainTabTitle,
                    fontWeight: FontWeight.bold,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              Container(
                height: Dimensions.TABBAR_HEIGHT,
                width: Dimensions.TABBAR_HEIGHT,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: widget.hasNewContent
                        ? AppColors.studySelectionColorOrange
                        : AppColors.mainAccent,
                    borderRadius: BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING)),
                child: widget.badge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
