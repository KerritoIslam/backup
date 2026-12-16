import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';

class CalendarAllMonthButton extends StatelessWidget {
  const CalendarAllMonthButton({
    super.key,
    required this.onAllMonthClick,
    required this.monthOnly
  });

  final VoidCallback onAllMonthClick;
  final bool monthOnly;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.NORMAL_MARGIN,
        vertical: Dimensions.SLIM_MARGIN
      ),
      child: SectionContainer(
        width: MediaQuery.of(context).size.width * (monthOnly ? .1 : .2),
        child: Center(
          child: TappableText(
            text: monthOnly ? AppLanguage.all : AppLanguage.month,
            onTap: onAllMonthClick
          )
        )
      )
    );
  }
}