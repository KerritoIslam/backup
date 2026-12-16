import 'package:flutter/material.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/extensions/time_of_day.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';
import 'package:mura/widgets/text_display.dart';

import '../miscellaneous/constants/app_language.dart';

class TimeChooser extends StatefulWidget {
  const TimeChooser(
      {super.key,
      this.onSelected,
      this.initialValue,
      this.value,
      this.fontColor = FontColor.button,
      this.fontWeight = FontWeight.bold,
      this.hint = AppLanguage.selectTime,
      this.thickWhiteBorder = false,
      this.horizontalPadding,
      this.textAlign});

  final TimeOfDay? initialValue;
  final TimeOfDay? value;
  final Function(TimeOfDay)? onSelected;
  final FontColor fontColor;
  final FontWeight fontWeight;
  final String? hint;
  final bool thickWhiteBorder;
  final double? horizontalPadding;
  final TextAlign? textAlign;

  @override
  TimeChooserState createState() => TimeChooserState();
}

class TimeChooserState extends State<TimeChooser> {
  TimeOfDay now = TimeOfDay.now();
  TimeOfDay? selectedTime;

  @override
  void initState() {
    selectedTime = widget.value ?? widget.initialValue;
    super.initState();
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
        context: context,
        initialTime: selectedTime ?? now,
        initialEntryMode: TimePickerEntryMode.input,
        confirmText: AppLanguage.ok,
        cancelText: AppLanguage.cancel,
        helpText: AppLanguage.selectTime,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
            child: child ?? Container(),
          );
        });
    if (widget.onSelected != null && picked != null) {
      widget.onSelected!(picked);
    }
    setState(() {
      selectedTime = picked;
    });
  }

  @override
  Widget build(BuildContext context) {
    selectedTime = widget.value ?? selectedTime;
    String formattedTime = selectedTime != null ? selectedTime!.toFormattedString : "";
    return Container(
      padding: widget.thickWhiteBorder
          ? EdgeInsets.symmetric(
              vertical: Dimensions.SLIM_MARGIN,
              horizontal: widget.horizontalPadding ?? Dimensions.SLIM_MARGIN)
          : null,
      decoration: widget.thickWhiteBorder
          ? BoxDecoration(
              border: Border.all(
                color: AppColors.thickWhiteBorder,
                width: AppConstants.thickWhiteBorderWidth,
              ),
              borderRadius: BorderRadiusExtension.thickBorderRadius)
          : null,
      child: TappableText(
        onTap: () => _selectTime(context),
        text: formattedTime.isNotEmpty ? formattedTime : widget.hint ?? AppLanguage.selectTime,
        fontColor: widget.fontColor,
        fontSize: FontSize.large,
        fontWeight: widget.fontWeight,
        textAlign: widget.textAlign,
      ),
    );
  }

  void resetSelected() => setState(
        () => selectedTime = null,
      );
}
