import 'package:flutter/cupertino.dart';
import '../../../../miscellaneous/constants/colors.dart';
import '../../../../miscellaneous/constants/dimensions.dart';
import '../../../text_display.dart';

class GoalBadge extends StatelessWidget {
  const GoalBadge({super.key, required this.tag, required this.height});
  final String tag;
  final double height;
  @override
  Widget build(BuildContext context) {
    return Container(
        margin: EdgeInsets.only(
            top: Dimensions.SLIM_NORMAL_MARGIN,
            bottom: Dimensions.SLIM_NORMAL_MARGIN),
        padding: EdgeInsets.only(
            left: Dimensions.SLIM_NORMAL_MARGIN,
            right: Dimensions.SLIM_NORMAL_MARGIN),
        decoration: BoxDecoration(
          color: AppColors.mainAccent,
          borderRadius:
              BorderRadius.all(Radius.circular(Dimensions.SMALL_CARD_ROUNDING)),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              offset: Offset(0.0, 1.0),
              blurRadius: 3.0,
            ),
            BoxShadow(
              color: AppColors.shadow,
              offset: Offset(1.0, 0.0),
              blurRadius: 3.0,
            ),
            BoxShadow(
              color: AppColors.shadow,
              offset: Offset(0.0, 0.0),
              blurRadius: 3.0,
            ),
          ],
        ),
        child: Center(
          child: Text(tag,
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: FontSize.mainTabTitle.fontSize,
                  color: FontColor.dialogInputHint.color,
                  fontFamily: FontFamily.primary.name)),
        ));
  }
}
