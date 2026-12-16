import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';

class SearchBoxInput extends StatelessWidget {
  const SearchBoxInput({
    required this.controller,
    required this.hint,
    required this.border,
    required this.onChanged,
    this.isVillage = false,
    super.key
  });

  final TextEditingController controller;
  final String hint;
  final InputBorder border;
  final Function(String) onChanged;
  final bool isVillage;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * Dimensions.PU_SEARCH_BOX_INPUT_HEIGHT_FACTOR,
      margin: EdgeInsets.fromLTRB(
        Dimensions.LARGE_MARGIN,
        Dimensions.LARGE_MARGIN,
        Dimensions.LARGE_MARGIN,
        isVillage ? Dimensions.LARGE_MARGIN : 0,
      ),
      child: TextField(
        controller: controller,
        style: TextStyle(
          color: FontColor.white.color,
          fontSize: FontSize.xxlarge.fontSize,
          fontWeight: FontWeight.bold
        ),
        decoration: InputDecoration(
          hintText: isVillage ? AppLanguage.villageSearchHint(hint) : hint,
          hintStyle: TextStyle(
            color: FontColor.white.color,
            fontWeight: FontWeight.normal
          ),
          focusedBorder: border,
          border: border,
          enabledBorder: border,
          contentPadding: EdgeInsets.all(Dimensions.LARGE_MARGIN)
        ),
        onChanged: (String text) => onChanged(controller.text),
      )
    );
  }
}