import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/screens/pchat/main_pchat/widgets/believer_select_list.dart';
import 'package:mura/screens/seek/widgets/search_filter_tray/widgets/text_search.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class AnimatedSearchBar extends StatefulWidget {
  const AnimatedSearchBar(
      {super.key,
      required this.scrollController,
      required this.controller});

  final ScrollController scrollController;
  final TextEditingController controller;

  @override
  State<AnimatedSearchBar> createState() => _AnimatedSearchBarState();
}

class _AnimatedSearchBarState extends State<AnimatedSearchBar> {
  double containerHeight = 34;
  EdgeInsetsGeometry containerMargin =
      EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN, vertical: Dimensions.NORMAL_MARGIN).copyWith(bottom: 0);
  double iconSize = 25;
  late final FocusNode focusNode;

  @override
  void initState() {
    focusNode = FocusNode();
    widget.scrollController.addListener(_scrollListener);
    super.initState();
  }

  @override
  dispose() {
    focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);
    double screenWidth = MediaQuery.of(context).size.width;
    return AnimatedContainer(
      margin: containerMargin,
      curve: Curves.linear,
      height: containerHeight,
      duration: Duration(milliseconds: 300),
      child: Row(
        children: [
          _searchBarTextField(screenWidth),
          Space(customWidth: Dimensions.SLIM_MARGIN),
          FutureBuilder<int>(
            future: database.getProfilebelieverCount,
            builder: (context, snapshot) {
              bool hasbelievers = (snapshot.data ?? 0) != 0;
              return BaseButton(
                onTap: () => _addNewChat(hasbelievers),
                color: !hasbelievers ? AppColors.disabledButton : AppColors.mainAccent,
                width: 44,
                height: 40,
                child: Icon(
                  Icons.create_sharp,
                  color: AppColors.white,
                  size: iconSize,
                ),
              );
            }),
        ]),
    );
  }

  Widget _searchBarTextField(double screenWidth) => Expanded(
      child: Container(
        width: screenWidth * 0.76,
        decoration: BoxDecoration(
            color: AppColors.textField,
            borderRadius: BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING))),
        child: containerHeight == 0
            ? null
            : TextSearch(
                focusNode: focusNode,
                searchController: widget.controller,
                hintText: containerHeight == 0 ? '' : AppLanguage.searchPChat,
                textFontSize: FontSize.large.fontSize,
                filterIconVisible: false,
                hintFontSize: FontSize.large.fontSize,
                searchIconSize: FontSize.huge.fontSize,
                hintStyleHeight: 0.55,
            )
      ),
    );

  void _addNewChat(bool hasbelievers) {
    if (!hasbelievers) {
      AppMethods.showToast(context, message: AppLanguage.nobelieversToContact);
    } else {
      SlidingPopUp.baseSlidingPopUp(
        context,
        Expanded(child: BelieversSelectList()),
        SlidingPopUpHeight.almostFull,
      );
    }
  }

  void _scrollListener() {
    if (widget.scrollController.position.userScrollDirection == ScrollDirection.reverse) {
      if (containerHeight != 0) {
        setState(() {
          containerHeight = 0;
          iconSize = 0;
          containerMargin = EdgeInsets.zero;
          FocusScope.of(context).unfocus();
        });
      }
    }
    if (widget.scrollController.position.userScrollDirection == ScrollDirection.forward) {
      if (containerHeight == 0) {
        setState(() {
          containerHeight = 34;
          iconSize = 25;
          containerMargin = EdgeInsets.symmetric(
              horizontal: Dimensions.SLIM_MARGIN, vertical: Dimensions.NORMAL_MARGIN).copyWith(bottom: 0);
        });
      }
    }
  }
}
