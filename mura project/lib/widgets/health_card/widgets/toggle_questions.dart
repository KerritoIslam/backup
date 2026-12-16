import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/health_card.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/toggle_switch.dart';

class HealthCardToggleQuestions extends StatelessWidget {
  const HealthCardToggleQuestions({
    super.key,
    required this.healthCard,
    required this.onChangeHealthCard,
    required this.fontColor,
    this.alreadyInProgram = false,
    required this.currentUserIsHealthCardOwner, 
    required this.isDisabled
  });

  final bool isDisabled;
  final HealthCard healthCard;
  final Function(HealthCard) onChangeHealthCard;
  final FontColor fontColor;
  final bool alreadyInProgram;
  final bool currentUserIsHealthCardOwner;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: _toggleQuestions.length,
      itemBuilder: (context, index) {
        return Row(
          children: [
            Expanded(
              flex: 5,
              child: Padding(
                padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
                child: TextDisplay(
                  text: _toggleQuestions[index].question,
                  fontColor: fontColor,
                  fontHeight: alreadyInProgram ? 1.3 : 1.15,
                ) 
              )
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN),
              child: Opacity(
                opacity: isDisabled ? AppConstants.disabledOpacity : 1,
                child: ToggleSwitchButton(
                  value: _toggleQuestions[index].value,
                  onChanged: (bool isSelected) => _toggleQuestions[index].onChange(),
                  disabled: !currentUserIsHealthCardOwner,
                ),
              )
            )
          ],
        );
      },
    );
  }

  List<HealthCardQuestion> get _toggleQuestions => [
    HealthCardQuestion(
      AppLanguage.healthCardQuestionHeardCondition, 
      healthCard.heartCondition,
      () => onChangeHealthCard(healthCard.copyWith(heartCondition: !healthCard.heartCondition))
    ),
    HealthCardQuestion(
      AppLanguage.healthCardQuestionChestPainDuringActivity,
      healthCard.chestPainDuringActivity,
      () => onChangeHealthCard(healthCard.copyWith(chestPainDuringActivity: !healthCard.chestPainDuringActivity))
    ),
    HealthCardQuestion(
      AppLanguage.healthCardQuestionChestPainAtRest,
      healthCard.chestPainAtRest,
      () => onChangeHealthCard(healthCard.copyWith(chestPainAtRest: !healthCard.chestPainAtRest))
    ),
    HealthCardQuestion(
      AppLanguage.healthCardQuestionDizzyLossOfConscious,
      healthCard.dizzyLossOfConscious,
      () => onChangeHealthCard(healthCard.copyWith(dizzyLossOfConscious: !healthCard.dizzyLossOfConscious))
    ),
    HealthCardQuestion(
      AppLanguage.healthCardQuestionBoneOrJoinProblem,
      healthCard.boneOrJoinProblem,
      () => onChangeHealthCard(healthCard.copyWith(boneOrJoinProblem: !healthCard.boneOrJoinProblem))
    ),
    HealthCardQuestion(
      AppLanguage.healthCardQuestionDrugsForBPOrHeartCondition,
      healthCard.drugsForBPOrHeartCondition,
      () => onChangeHealthCard(healthCard.copyWith(drugsForBPOrHeartCondition: !healthCard.drugsForBPOrHeartCondition))
    ),
  ];
}

class HealthCardQuestion{
  HealthCardQuestion(this.question, this.value, this.onChange);
  final String question;
  final bool value;
  final Function() onChange;
}