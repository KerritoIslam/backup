import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/widgets/text_display.dart';

class ActionCard extends StatelessWidget {
  const ActionCard({
    super.key,
    required this.actionCardHeight,
    required this.onExpandAS,
    required this.onTapEdit,
    required this.hasAccess,
    required this.actionStep,
    required this.isProgramGoalStep,
    this.profileView = false,
    this.showNote = false
  });

  final double actionCardHeight;
  final VoidCallback onExpandAS;
  final VoidCallback onTapEdit;
  final bool hasAccess;
  final ActionStep actionStep;
  final bool isProgramGoalStep;
  final bool profileView;
  final bool showNote;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(left: Dimensions.XXLARGE_MARGIN, right: Dimensions.NORMAL_MARGIN),
      height: actionCardHeight,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius:
            BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING)),
      ),
      alignment: Alignment.centerLeft,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              sp.Space(spacing: sp.Spacing.small),
              if (hasAccess && (!isProgramGoalStep || !profileView))
                GestureDetector(
                  onTap: () => onTapEdit(),
                  child: CircleAvatar(
                    radius: 13,
                    backgroundColor: AppColors.mainAccent,
                    child: Icon(
                      Icons.edit,
                      color: AppColors.buttonText,
                      size: 15,
                    ),
                  ),
                ),
                sp.Space(spacing: sp.Spacing.small),
              Expanded(
                flex: 5,
                child: GestureDetector(
                  onTap: ((profileView && !hasAccess) || !actionStep.hasNote) ? null : () => onExpandAS(),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        actionStep.displayStringWidget(isList: true)
                      ]
                    )
                  ),
                )
              ),
            ],
          ),
          if((hasAccess || !profileView) && showNote && actionStep.hasNote)
          Padding(
            padding: EdgeInsets.only(left: Dimensions.XXXLARGE_MARGIN),
            child: TextDisplay(text: actionStep.note!,),
          )
        ],
      )
    );
  }
}