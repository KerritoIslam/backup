import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/screens/seek/widgets/age_range_slider.dart';

import '../../../screens/seek/widgets/info_key.dart';

class AgeRow extends StatelessWidget {
  const AgeRow({super.key, required this.onRangeChange, required this.rangeValues});

  final Function(RangeValues) onRangeChange;
  final RangeValues rangeValues;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            children: [
              InfoKey(AppLanguage.age),
              SizedBox(
                height: MediaQuery.of(context).size.height * .06,
                width: MediaQuery.of(context).size.width * .7,
                child: AgeRangeSlider(
                  onRangeChange: (RangeValues values) => onRangeChange(values), 
                  rangeValues: rangeValues,
                  textColor: AppColors.white
                )
              )
            ]
          )
        )
      ]
    );
  }
}