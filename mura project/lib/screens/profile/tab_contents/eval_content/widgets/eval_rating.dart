import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';

class EvalRating extends StatelessWidget {
  const EvalRating({
    super.key,
    this.showPadding = true,
    required this.onTap,
    required this.selectedRating,
    required this.asset
  });

  final bool showPadding;
  final VoidCallback onTap;
  final String selectedRating;
  final String asset;

  @override
  Widget build(BuildContext context) {
    double iconHeight = (selectedRating == asset) ? 40 : 35;
    final negetive = [Assets.lean_negative, Assets.negative];
    return Row(
      mainAxisAlignment: asset == Assets.neutral ? MainAxisAlignment.center : MainAxisAlignment.start,
      children: [
        if(selectedRating  == asset && negetive.contains(asset))
          Expanded(child: TextDisplay(text: _assetToAppLanguage, fontWeight: FontWeight.bold, fontSize: FontSize.large, fontColor: FontColor.black, textAlign: asset == Assets.negative ? TextAlign.left : TextAlign.center)),
    
        Padding(
          padding: showPadding? EdgeInsets.only(right: 17) : EdgeInsets.zero,
          child: GestureDetector(
            onTap: () => onTap(),
            child: CircleAvatar(
              radius: 0.5 * iconHeight,
              backgroundColor: selectedRating == asset? AppColors.black: AppColors.transparent,
              child: Opacity(
                opacity: (selectedRating == asset || selectedRating.isEmpty) ? 1 : 0.25,
                child: Image.asset(
                  asset,
                  height: selectedRating == asset? 0.9 * iconHeight: iconHeight,
                ),
              )
            )
          )
        ),
        
        if(selectedRating  == asset && asset == Assets.neutral) 
          Padding(
            padding: EdgeInsets.only(left: Dimensions.SLIM_MARGIN),
            child: TextDisplay(text: _assetToAppLanguage, fontWeight: FontWeight.bold, fontSize: FontSize.large, fontColor: FontColor.black, textAlign: TextAlign.center),
          )
        else if(selectedRating  == asset && !negetive.contains(asset)) 
          Expanded(child: TextDisplay(text: _assetToAppLanguage, fontWeight: FontWeight.bold, fontSize: FontSize.large, fontColor: FontColor.black, textAlign: asset == Assets.positive ? TextAlign.right : TextAlign.center)),
      ],
    );
  }

  String get _assetToAppLanguage {
    switch (asset) {
      case Assets.lean_negative:
        return AppLanguage.leanNegative;
      case Assets.negative:
        return AppLanguage.negative;
      case Assets.neutral:
        return AppLanguage.neutral;
      case Assets.lean_positive:
        return AppLanguage.leanPositive;
      case Assets.positive:
        return AppLanguage.positive;
      default:
        return "";
    }
  }
}