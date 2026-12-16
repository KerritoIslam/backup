import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';

class BottomPadIconTrey extends StatelessWidget {
  const BottomPadIconTrey({
    super.key,
    required this.onTapUnderline,
    required this.onTapListing,
    required this.onTapDelete,
    required this.onTapLock,
    required this.onTapSendLater,
    required this.isPageLined,
    required this.isSure,
    required this.isLocked});

  final VoidCallback onTapUnderline;
  final VoidCallback onTapListing;
  final VoidCallback onTapDelete;
  final VoidCallback onTapLock;
  final VoidCallback onTapSendLater;

  final bool isPageLined;
  final bool isSure;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      border: Border.all(color: AppColors.transparent, width: 0),
      rounding: BorderRadius.zero,
      padding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
      height: Dimensions.LIST_TILE_HEIGHT,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // UnderLine alignment notebook icon
          SizedBox(
            height: Dimensions.NORMAL_ICON_SIZE,
            width: Dimensions.NORMAL_ICON_SIZE,
            child: TappableContainer(
              onTap: onTapUnderline,
              margin: EdgeInsets.all(Dimensions.SMALLER_FONT),
              decoration: BoxDecoration(
                  color: AppColors.glassColor,
                  border: Border.all(color: Colors.grey, width: 2),
                  borderRadius:
                      BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING)),
              child: isPageLined
                  ? SizedBox.shrink()
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(4,
                          (index) => Container(height: 1.5, color: Colors.grey))),
            ),
          ),

          // List Row Name Change: Listing
          TappableContainer(
            onTap: onTapListing,
            height: Dimensions.NORMAL_ICON_SIZE,
            width: Dimensions.NORMAL_ICON_SIZE,
            child: Icon(Icons.list, size: Dimensions.MEDIUM_ICON_SIZE),
          ),

          // Delete Button For Deleting this Note
          SizedBox(
            height: Dimensions.NORMAL_ICON_SIZE,
            child: TappableContainer(
              onTap: onTapDelete,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  shape: isSure ? BoxShape.rectangle : BoxShape.circle,
                  borderRadius: isSure
                    ? BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING)
                    : null,
                  color: Colors.redAccent),
              padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
              margin: EdgeInsets.all(Dimensions.SLIM_MARGIN),
              child: isSure
                  ? TextDisplay(
                      text: AppLanguage.sure,
                      fontColor: FontColor.white,
                      fontWeight: FontWeight.bold)
                  : Icon(Icons.delete_rounded,
                      color: Colors.white.withOpacity(0.9)),
            ),
          ),

          // Lock Icon For Locking this Note
          TappableContainer(
            onTap: onTapLock,
            height: Dimensions.NORMAL_ICON_SIZE,
            width: Dimensions.NORMAL_ICON_SIZE,
            child: Icon(
              isLocked ? Icons.lock : Icons.lock_open,
              size: Dimensions.LOCK_ICON_SIZE),
          ),

          // Send Later icon sor saving this note in Pchat or other Chats.
          TappableContainer(
            onTap: onTapSendLater,
            height: Dimensions.NORMAL_ICON_SIZE,
            width: Dimensions.NORMAL_ICON_SIZE,
            child: Icon(Icons.history_toggle_off,
                size: Dimensions.MEDIUM_ICON_SIZE))
        ],
      ));
  }
}