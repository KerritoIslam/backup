import 'package:flutter/material.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/widgets/tappables/tappable_icon.dart';
import 'package:mura/widgets/text_display.dart';

import '../../../../miscellaneous/constants/app_language.dart';
import 'goal_badge.dart';

class GoalCard extends StatelessWidget {
  const GoalCard(
      {super.key,
      required this.onTap,
      required this.hasAccess,
      required this.editTitleOnly,
      required this.onGoalTitleChange,
      required this.height,
      required this.goal,
      required this.editOnTap,
      required this.titleFieldEnabled,
      required this.controller,
      required this.focusNode,
      this.profileView = false});

  final VoidCallback onTap;
  final bool hasAccess;
  final bool editTitleOnly;
  final Function(String)? onGoalTitleChange;
  final double height;
  final Goal goal;
  final VoidCallback editOnTap;
  final bool titleFieldEnabled;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool profileView;

  @override
  Widget build(BuildContext context) {
    Color? progressColor;
    if (_showProgressBar) {
      final uncompleteGoals = goal.steps?.where((e) => e.scheduledXDay(DateTime.now()) && !e.wasDoneToday) ?? [];
      if ((goal.endDate?.isSameDay(DateTime.now()) ?? false) && uncompleteGoals.isEmpty) {
        progressColor = AppColors.spcardcolor;
      } else if (goal.percentComplete() == 1) {
        progressColor = AppColors.spcardcolor;
      } else {
        progressColor = AppColors.white;
      }
    }
    return InkWell(
      splashColor: AppColors.inkSplash,
      onTap: onTap,
      child: Stack(
        children: [
          if (_showProgressBar)
            Container(
                height: 20,
                width: double.infinity,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(Dimensions.CARD_ROUNDING),
                        topRight: Radius.circular(Dimensions.CARD_ROUNDING)),
                    border: Border.all(
                      color: AppColors.mainAccent,
                    )),
                child: FractionallySizedBox(
                    widthFactor: goal.percentComplete(),
                    alignment: AlignmentDirectional.centerStart,
                    child: Container(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.only(
                              topLeft:
                                  Radius.circular(Dimensions.CARD_ROUNDING - 1),
                              topRight: Radius.circular(
                                  Dimensions.CARD_ROUNDING - 1)),
                          color: progressColor),
                    ))),
          Container(
            height: height,
            margin: !_showProgressBar
                ? EdgeInsets.only(top: Dimensions.NORMAL_MARGIN)
                : EdgeInsets.only(top: Dimensions.NORMAL_MARGIN),
            decoration: BoxDecoration(
              color: AppColors.mainAccent,
              borderRadius:
                  BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow,
                  offset: Offset(0, 10.0),
                  blurRadius: 5.0,
                )
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                sp.Space(spacing: sp.Spacing.small),
                if (_showEditTitleIcon)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: TappableIcon(Icons.edit,
                        color: AppColors.buttonText, onTap: editOnTap),
                  ),
                sp.Space(spacing: sp.Spacing.small),
                if (_showGoalBadge)
                  GoalBadge(
                    tag: AppLanguage.pTag,
                    height: height,
                  ),
                if (_showEditTitleIcon) ...[
                  sp.Space(spacing: sp.Spacing.small),
                ] else ...[
                  sp.Space(spacing: sp.Spacing.normal),
                ],
                if (!editTitleOnly)
                  Expanded(
                      child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: RichText(
                              text: TextSpan(children: [
                            TextSpan(
                                text: "${goal.title!} ",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: FontSize.header.fontSize,
                                    color: FontColor.primary.color,
                                    fontFamily: FontFamily.primary.name)),
                          ])))),
                if (editTitleOnly)
                  Expanded(
                    child: Container(
                      color: titleFieldEnabled ? AppColors.white : null,
                      child: TextField(
                        style: TextStyle(
                          fontSize: FontSize.header.fontSize,
                          fontWeight: FontWeight.bold,
                        ),
                        controller: controller,
                        enabled: titleFieldEnabled,
                        cursorColor: AppColors.black,
                        showCursor: titleFieldEnabled,
                        focusNode: focusNode,
                        onChanged: (String value) => onGoalTitleChange?.call(controller.text),
                      ),
                    ),
                  )
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool get _showProgressBar =>
      hasAccess && goal.programId == null && profileView;

  bool get _showEditTitleIcon =>
      hasAccess && (goal.programId == null || !profileView);

  bool get _showGoalBadge => goal.programId != null;
}
