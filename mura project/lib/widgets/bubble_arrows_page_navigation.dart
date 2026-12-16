import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/widgets/text_display.dart';
import '../miscellaneous/constants/colors.dart';
import '../miscellaneous/constants/dimensions.dart';
import 'tappables/tappable_container.dart';

class BubbleArrowsPageNavigation extends StatelessWidget {
  const BubbleArrowsPageNavigation({
    super.key,
    required this.currentIndex,
    required this.numberOfSections,
    required this.backArrowOnTap,
    required this.frontArrowOnTap,
  });

  final int currentIndex;
  final int numberOfSections;
  final VoidCallback backArrowOnTap;
  final VoidCallback frontArrowOnTap;
  

  @override
  Widget build(BuildContext context) {
    double arrowSize = 40;
    return Row(
      children: [
        Expanded(
          child: currentIndex != 0 ? NavigationArrow(
            iconAlignment: Alignment.centerLeft,
            onTap: () => backArrowOnTap(),
            arrowSize: arrowSize,
            arrowColor: AppColors.white,
            icon: Icons.keyboard_double_arrow_left_outlined,
          ) : SizedBox()
        ),
        SectionCircle(
          iconPosition: currentIndex, 
          activeIndex: currentIndex,
          text: currentIndex == 0 ? AppLanguage.certificationsSubtitle : currentIndex == 1 ? AppLanguage.degreesSubtitle : AppLanguage.areasOfSpecialty 
        ),
        Expanded(
          child: currentIndex == 2 ? SizedBox() : 
          NavigationArrow(
            iconAlignment: Alignment.centerRight,
            onTap: () => frontArrowOnTap(),
            arrowSize: arrowSize,
            arrowColor: AppColors.white,
            icon: Icons.keyboard_double_arrow_right_outlined,
          )
        ),
      ]
    );
  }
}

class NavigationArrow extends StatelessWidget {
  const NavigationArrow({
    super.key,
    required this.onTap,
    required this.arrowSize,
    required this.arrowColor,
    required this.icon,
    this.iconAlignment
  });

  final VoidCallback? onTap;
  final double arrowSize;
  final Color arrowColor;
  final IconData icon;
  final Alignment? iconAlignment;

  @override
  Widget build(BuildContext context) {
    return TappableContainer(
      alignment: iconAlignment,
      onTap: onTap,
      decoration: BoxDecoration(
        color: AppColors.transparent,
        borderRadius: BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING))
      ),
      child: Icon(icon, color: arrowColor, size: arrowSize,),
    );
  }
}

class SectionCircle extends StatelessWidget {
  const SectionCircle({
    super.key,
    required this.iconPosition,
    required this.activeIndex,
    required this.text
  });

  final int iconPosition;
  final int activeIndex;
  final String text;

  @override
  Widget build(BuildContext context) {
    return TextDisplay(text: text, fontWeight: FontWeight.bold, fontSize: FontSize.xlarge,);
  }
}