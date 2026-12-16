import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/filter_search_input.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class PChatFilterAppBar extends StatefulWidget {
  const PChatFilterAppBar({
    super.key,
    required this.closeFilter,
    required this.searchController,
  });

  final Function() closeFilter;
  final TextEditingController searchController;

  @override
  State<PChatFilterAppBar> createState() => _PChatFilterAppBarState();
}

class _PChatFilterAppBarState extends State<PChatFilterAppBar> {
  double iconSize = kToolbarHeight * 0.65;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: Scaffold.of(context).appBarMaxHeight ?? 80),
      child: Container(
        color: AppColors.mainAccent,
        width: MediaQuery.of(context).size.width,
        padding: EdgeInsets.symmetric(vertical: Dimensions.SLIM_MARGIN),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Space(),
              Expanded(
                flex: 3,
                child: FilterTextSearch(
                  searchController: widget.searchController,
                  hintFontSize: FontSize.large.fontSize,
                  textFontSize: FontSize.large.fontSize,
                  searchIconSize: FontSize.huge.fontSize,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
                  child: LeaveSeshProgramButton(
                    isFilter: true,
                    sure: false,
                    currentUserIsChatCreator: false,
                    onTap: widget.closeFilter,
                  ),
                ),
              )
            ],
        ),
      ),
    );
  }
}