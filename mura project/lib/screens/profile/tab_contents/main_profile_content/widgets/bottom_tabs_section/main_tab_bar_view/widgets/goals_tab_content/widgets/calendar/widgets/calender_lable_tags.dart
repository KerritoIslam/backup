import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/calendar.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/space.dart' as sp;

class CalenderLableTags extends StatelessWidget {
  const CalenderLableTags({
    super.key,
    required this.calMonth,
  });

  final CalendarMonth calMonth;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        _buildInfoCard(2, 0),
        sp.Space(spacing: sp.Spacing.small),
        _buildInfoCard(2, 2),
        sp.Space(spacing: sp.Spacing.small),
        _buildInfoCard(1, 4),
      ],
    );
  }

  SizedBox _buildInfoCard(int index, int row) => SizedBox(
      height: Dimensions.NORMAL_CARD_HEIGHT,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: List.generate(
            index,
            (index) => Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_SPACE),
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      Container(
                          constraints: BoxConstraints(
                              minWidth: Dimensions.NORMAL_CARD_HEIGHT * 3),
                          decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.white,
                                width: AppConstants.thickWhiteBorderWidth,
                              ),
                              borderRadius: BorderRadius.circular(
                                  Dimensions.SMALL_CARD_ROUNDING)),
                          child: Row(
                            children: [
                              SizedBox(width: Dimensions.NORMAL_CARD_HEIGHT),
                              Center(
                                  child: TextDisplay(
                                      text: _getLabelText(
                                          index + row),
                                      fontWeight: FontWeight.w700))
                            ],
                          )),
                      Container(
                        width: Dimensions.NORMAL_CARD_HEIGHT,
                        height: Dimensions.NORMAL_CARD_HEIGHT,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                              Dimensions.SMALL_CARD_ROUNDING),
                          color: AppColors.white,
                        ),
                        child: _buildIconWidget(index + row),
                      ),
                    ],
                  ),
                )).toList(),
      ));

  Widget _buildIconWidget(int index) {
    switch (index) {
      case 0:
        return Stack(
          alignment: Alignment.topCenter,
          children: const [
            TextDisplay(
                text: "*",
                fontWeight: FontWeight.w700,
                fontSize: FontSize.normalPlus),
            Column(
              children: [
                sp.Space(),
                TextDisplay(
                    text: "6",
                    fontWeight: FontWeight.w700,
                    fontSize: FontSize.normalPlus),
              ],
            ),
          ],
        );
      case 1:
        return Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius:
                  BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING),
              border: Border.all(
                color: AppColors.black,
                width: AppConstants.thickWhiteBorderWidth,
              )),
          child: TextDisplay(
              text: '24',
              fontWeight: FontWeight.w700,
              fontSize: FontSize.normalPlus),
        );
      case 2:
        return Container(
          margin: EdgeInsets.all(Dimensions.SMALLER_SPACE),
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.stopAccent.withOpacity(0.5)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Icon(Icons.circle, color: AppColors.calendarDayASDot, size: 7),
              TextDisplay(
                  text: '19',
                  fontWeight: FontWeight.w700,
                  fontSize: FontSize.normalPlus),
            ],
          ),
        );
      case 3:
        return Container(
          margin: EdgeInsets.all(Dimensions.SMALLER_SPACE),
          decoration: BoxDecoration(
              shape: BoxShape.circle, color: AppColors.completedActionStep),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Icon(Icons.circle, color: AppColors.calendarDayASDot, size: 7),
              TextDisplay(
                  text: '8',
                  fontWeight: FontWeight.w700,
                  fontSize: FontSize.normalPlus),
            ],
          ),
        );
      default:
        return Container(
          decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius:
                  BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING),
              border: Border.all(
                color: AppColors.goalCompletionDate.withOpacity(0.5),
                width: AppConstants.thickWhiteBorderWidth,
              )),
          child: Stack(
            alignment: Alignment.topCenter,
            children: const [
              Icon(Icons.circle, color: AppColors.calendarDayASDot, size: 7),
              Center(
                child: TextDisplay(
                    text: '9',
                    fontWeight: FontWeight.w700,
                    fontSize: FontSize.normalPlus),
              ),
            ],
          ),
        );
    }
  }

  String _getLabelText(int index) {
    switch (index) {
      case 0:
        return 'Has AS';
      case 1:
        return 'Current Day';
      case 2:
        return 'Incomplete AS';
      case 3:
        return 'AS Completed';
      case 4:
        return 'Goal Ends';
      default:
        return AppLanguage.blank;
    }
  }
}
