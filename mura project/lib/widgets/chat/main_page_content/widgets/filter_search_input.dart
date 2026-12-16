import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';

class FilterTextSearch extends StatelessWidget {
  const FilterTextSearch({
    super.key,
    required this.searchController,
    required this.textFontSize,
    required this.hintFontSize,
    required this.searchIconSize,
  });

  final TextEditingController searchController;
  final double textFontSize;
  final double hintFontSize;
  final double searchIconSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: TextFormField(
        controller: searchController,
        style: TextStyle(fontSize: textFontSize, color: FontColor.primary.color),
        decoration: InputDecoration(
          prefixIcon: Icon(Icons.search,
            size: searchIconSize,
            color: AppColors.textFieldHint),
          prefixIconConstraints: BoxConstraints(),
          contentPadding: EdgeInsets.all(0),
          suffixIconConstraints: BoxConstraints(),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: AppColors.textField,
          hintText: AppLanguage.findTheChat,
          hintStyle: TextStyle(fontSize: hintFontSize, color: FontColor.hintText.color),
        ),
      ),
    );
  }
}
