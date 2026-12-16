import 'package:flutter/material.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/health_card/widgets/top_input_row/widgets/num_input_header.dart';
import 'package:mura/widgets/input_fields/dialog_input_field.dart';
import 'package:mura/widgets/text_display.dart';

class HealthCardAgeInput extends StatelessWidget {
  const HealthCardAgeInput({
    super.key,
    required this.dateOfBirth,
    required this.age
  });

  final DateTime? dateOfBirth;
  final int? age;

  @override
  Widget build(BuildContext context) {
    String title = dateOfBirth?.formattedDate() ?? "";
    return Padding(
      padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
      child: Column(
        children: [
          HealthCardNumberInputHeader(
            title: title,
            text: age.toString()
          ),
          Opacity(
            opacity: AppConstants.disabledOpacity,
            child: DialogInputField(
              title: title,
              type: DialogInputType.int,
              controller: TextEditingController(text: age.toString()),
              disabled: true,
              suffix: AppConstants.ageYrOldInputSuffix,
              suffixColor: FontColor.deepBlue,
            ),
          )
        ]
      )
    );
  }
}