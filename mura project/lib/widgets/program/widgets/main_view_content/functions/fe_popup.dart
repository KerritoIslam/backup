import 'package:flutter/material.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';
import 'package:mura/widgets/text_display.dart';

void personalProgramFEPopUp(BuildContext context, {required VoidCallback onOkClick, required capacity}) => 
  AppDialog.glassDialog(
    context,
    content: PersonalProgramFEPopupContent(
      onOkClick: onOkClick,
      programCapacity: capacity,
    ),
    height: DialogPopUpHeight.mediumMinus
  );

class PersonalProgramFEPopupContent extends StatelessWidget {
  const PersonalProgramFEPopupContent({
    super.key,
    required this.onOkClick,
    required this.programCapacity,
  });
  final int programCapacity;
  final VoidCallback onOkClick;
  @override
  Widget build(BuildContext context) {
    return _popupShell(
      _messageAndButton(
        context,
        fontSize: FontSize.header,
        message: AppLanguage.personalProgramCannotSkipFEMessage,
        onButtonClick: onOkClick
      ) 
      + [
        Space(),
        TappableText(
          textAlign: TextAlign.center,
          text: AppLanguage.whatIsFE,
          fontColor: FontColor.hyperlink,
          onTap: () => Navigation.goToFullScreenPU(
            context,
            header: AppLanguage.firstExperienceFE,
            bodyText: programCapacity > 1 ? AppLanguage.groupProgramFEExplanation : AppLanguage.personalProgramFEExplanation,
            buttonText: AppLanguage.ok,
          )
        )
      ],
    );
  }

  List<Widget> _messageAndButton(context, {
    required String message,
    required FontSize fontSize,
    TextAlign textAlign = TextAlign.center,
    VoidCallback? onButtonClick,
    bool centeredContent = true,
  }) {
    return [
      Expanded(
        child: centeredContent ? Center(
          child: SingleChildScrollView(
            child: TextDisplay(
              text: message,
              textAlign: textAlign,
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              fontColor: FontColor.button,
            )
          )
        ): SingleChildScrollView(
            child: TextDisplay(
              text: message,
              textAlign: textAlign,
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              fontColor: FontColor.button,
            )
          ),
        ),
      Space(),
      BaseButton(
        text: AppLanguage.ok,
        onTap: (){
          Navigator.pop(context);
          onButtonClick?.call();
        },
      )
    ];
  }

  Widget _popupShell(List<Widget> children) => 
    Padding(
      padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children
      )
    );
}

void groupProgramFEPopUp(BuildContext context, {required VoidCallback onTakeFE, required VoidCallback onSkipFE,}) => 
  AppDialog.glassDialog(
    context,
    content: GroupProgramFEPopupContent(
      onTakeFE: onTakeFE,
      onSkipFE: onSkipFE,
    ),
    height: DialogPopUpHeight.small
  );

class GroupProgramFEPopupContent extends StatelessWidget {
  const GroupProgramFEPopupContent({
    super.key,
    required this.onTakeFE,
    required this.onSkipFE,
  });

  final VoidCallback onSkipFE;
  final VoidCallback onTakeFE;

  @override
  Widget build(BuildContext context) {
    return _popupShell(
      _messageAndButton(
        context,
        fontSize: FontSize.header,
        message: AppLanguage.groupProgramSkipFEMessage,
      ) 
      + [
        Space(),
        TappableText(
          textAlign: TextAlign.center,
          text: AppLanguage.whatIsFE,
          fontColor: FontColor.hyperlink,
          onTap: () => Navigation.goToFullScreenPU(
            context,
            header: AppLanguage.firstExperienceFE,
                      bodyText: AppLanguage.groupProgramFEExplanation,
            buttonText: AppLanguage.ok,
          )
        )
      ],
    );
  }

  List<Widget> _messageAndButton(context, {
    required String message,
    required FontSize fontSize,
    TextAlign textAlign = TextAlign.center,
    bool centeredContent = true,
  }) {
    return [
      Expanded(
        child: centeredContent ? Center(
          child: SingleChildScrollView(
            child: TextDisplay(
              text: message,
              textAlign: textAlign,
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              fontColor: FontColor.button,
            )
          )
        ): SingleChildScrollView(
            child: TextDisplay(
              text: message,
              textAlign: textAlign,
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              fontColor: FontColor.button,
            )
          ),
        ),
      Space(),
      Row(
        children: [
          Expanded(
            child: BaseButton(
              color: AppColors.glassColor,
              fontColor: FontColor.darkest,
              text: AppLanguage.skipFE,
              onTap: (){
                Navigator.pop(context);
                onSkipFE.call();
              },
            ),
          ),
          Space(),
          Expanded(
            child: BaseButton(
              text: AppLanguage.takeFE,
              onTap: (){
                Navigator.pop(context);
                onTakeFE.call();
              },
            ),
          ),
        ],
      )
    ];
  }

  Widget _popupShell(List<Widget> children) => 
    Padding(
      padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children
      )
    );
}