import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/text_display.dart';

class AnimatedBottomTabBar extends StatefulWidget {
  const AnimatedBottomTabBar({
    super.key,
    required this.tabController,
    required this.tabList,
    this.onTap,
    this.scrollControllers,
    this.pressNotifier,
  });

  final TabController tabController;
  final List<Tab> tabList;
  final List<ScrollController>? scrollControllers;
  final Function(String? value)? onTap;
  final ValueNotifier? pressNotifier;

  @override
  State<AnimatedBottomTabBar> createState() => _AnimatedBottomTabBarState();
}

class _AnimatedBottomTabBarState extends State<AnimatedBottomTabBar> {
  bool _isScrolling = false;

  @override
  void initState() {
    widget.pressNotifier?.addListener(() {
      setState(() {
        _isScrolling = widget.pressNotifier?.value;
      });
    });
    if (widget.scrollControllers?.isNotEmpty ?? false) {
      for (var controller in widget.scrollControllers!) {
        controller.addListener(() {
          Future.delayed(
            Duration(milliseconds: 1500),
            () {
              if (_isScrolling !=
                  controller.position.isScrollingNotifier.value) {
                setState(() {
                  _isScrolling = !_isScrolling;
                });
              }
            },
          );
        });
      }
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double margin =
        _isScrolling ? 0 : (Dimensions.LARGE_MARGIN + Dimensions.TABBAR_HEIGHT);
    return AnimatedPositioned(
      top: MediaQuery.sizeOf(context).height - margin,
      left: Dimensions.XLARGE_MARGIN,
      duration: AppConstants.animationDuration,
      curve: Curves.linearToEaseOut,
      child: GlassContainer(
        height: Dimensions.TABBAR_HEIGHT,
        width: MediaQuery.of(context).size.width - Dimensions.XXXLARGE_MARGIN,
        noGradient: true,
        // opacity: 1,
        rounding: BorderRadius.circular(Dimensions.CARD_ROUNDING),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
          child: TabBar(
            controller: widget.tabController,
            indicator: BoxDecoration(
              color: AppColors.blue,
              boxShadow: const [
                BoxShadow(
                  offset: Offset(0.0, 0.0),
                  color: Colors.black45,
                  blurRadius: 3,
                ),
                BoxShadow(
                  offset: Offset(0.0, 0.0),
                  color: Colors.black45,
                  blurRadius: 3,
                )
              ],
            ),
            indicatorSize: TabBarIndicatorSize.tab,
  	        indicatorPadding: EdgeInsets.zero,
            padding: EdgeInsets.zero,
            labelPadding: EdgeInsets.zero,
            labelColor: AppColors.white,
            unselectedLabelColor: AppColors.black,
            labelStyle: TextStyle(
                fontSize: FontSize.mainTabTitleCramped.fontSize,
                fontWeight: FontWeight.bold,
                overflow: TextOverflow.visible),
            onTap: (tabIndex) =>
                widget.onTap?.call(widget.tabList[tabIndex].text),
            tabs: widget.tabList,
          ),
        ),
      ),
    );
  }
}
