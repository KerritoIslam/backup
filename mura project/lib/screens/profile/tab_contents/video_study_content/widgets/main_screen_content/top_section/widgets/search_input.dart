import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';

import '../../../../../../../seek/widgets/search_filter_tray/widgets/text_search.dart';

class ProfileVideoStudySearchInput extends StatefulWidget {
  const ProfileVideoStudySearchInput(
      {super.key, required this.onChanged, required this.hintText, required this.containerHeight, this.initialSearchQuery});

  final Function(String) onChanged;
  final String hintText;
  final String? initialSearchQuery;
  final double containerHeight;

  @override
  State<ProfileVideoStudySearchInput> createState() => _ProfileVideoStudySearchInputState();
}

class _ProfileVideoStudySearchInputState extends State<ProfileVideoStudySearchInput> {
  late final TextEditingController controller;
  late final FocusNode focusNode;

  @override
  void initState() {
    controller = TextEditingController(text: widget.initialSearchQuery);
    focusNode = FocusNode();
    super.initState();
  }

  @override
  dispose() {
    controller.dispose();
    focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      height: widget.containerHeight,
      decoration: BoxDecoration(
        color: AppColors.textField,
        borderRadius: BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING)),
      ),
      child: TextSearch(
        searchController: controller,
        focusNode: focusNode,
        hintText: widget.hintText,
        textFontSize: FontSize.large.fontSize,
        searchIconSize: FontSize.huge.fontSize,
        hintFontSize: FontSize.large.fontSize,
        filterIconVisible: false,
        onChanged: (String value) => widget.onChanged(value),
        hintStyleHeight: 0.69)
      );
  }
}
