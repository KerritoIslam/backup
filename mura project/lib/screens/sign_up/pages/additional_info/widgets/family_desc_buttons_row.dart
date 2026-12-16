import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';

class FamilyDescButtonsRow extends StatefulWidget {
  const FamilyDescButtonsRow({super.key});

  @override
  State<FamilyDescButtonsRow> createState() => _FamilyDescButtonsRowState();
}

class _FamilyDescButtonsRowState extends State<FamilyDescButtonsRow> {
  int _selectedButton = 1;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextDisplay(fontSize: FontSize.large, fontWeight: FontWeight.w600, text: _selectedButton != 3 ? 'I am an' : 'I am a'),
        AccountTypeButton(
          fontColor: _selectedButton == 1 ? FontColor.white : FontColor.primary,
          selectedButtonColor: _selectedButton == 1 ? AppColors.mainAccent : AppColors.white,
          text: AppLanguage.expert,
          onTap: () {
            setState(() {
              _selectedButton = 1;
            });
          },
        ),
        AccountTypeButton(
          fontColor: _selectedButton == 2 ? FontColor.white : FontColor.primary,
          selectedButtonColor: _selectedButton == 2 ? AppColors.mainAccent : AppColors.white,
          text: AppLanguage.individual,
          onTap: () {
            setState(() {
              _selectedButton = 2;
            });
          },
        ),
        AccountTypeButton(
          fontColor: _selectedButton == 3 ? FontColor.white : FontColor.primary,
          selectedButtonColor: _selectedButton == 3 ? AppColors.mainAccent : AppColors.white,
          text: AppLanguage.trainer,
          onTap: () {
            setState(() {
              _selectedButton = 3;
            });
          },
        ),
      ],
    );
  }
}

class AccountTypeButton extends StatelessWidget {
  const AccountTypeButton(
      {super.key, required this.text, this.selectedButtonColor, this.fontColor, this.onTap});

  final String text;
  final Color? selectedButtonColor;
  final FontColor? fontColor;
  final Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 34,
        width: 80,
        decoration: BoxDecoration(
            color: selectedButtonColor,
            borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
            border: Border.all(color: AppColors.white)),
        child: Center(
          child: TextDisplay(
            fontColor: fontColor,
            text: text,
          ),
        ),
      ),
    );
  }
}
