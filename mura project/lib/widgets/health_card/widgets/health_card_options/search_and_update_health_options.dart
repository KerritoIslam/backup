import 'package:flutter/material.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/invite/widgets/search_text_field.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';

class SearchAndUpdateHealthOptions extends StatefulWidget {
  const SearchAndUpdateHealthOptions({super.key});

  @override
  State<SearchAndUpdateHealthOptions> createState() => _SearchAndUpdateHealthOptionsState();
}

class _SearchAndUpdateHealthOptionsState extends State<SearchAndUpdateHealthOptions> {
  @override
  Widget build(context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.XLARGE_MARGIN,
        vertical: Dimensions.SLIM_MARGIN,
      ),
      child: SearchTextField(
        hinttext: AppLanguage.searchHealthOptionCards,
        onSearch: (value) {}
      ),
    );
  }
}

