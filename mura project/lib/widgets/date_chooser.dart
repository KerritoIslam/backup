import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/widgets/text_display.dart';

import '../miscellaneous/constants/app_language.dart';

class DateChooser extends StatefulWidget {
  const DateChooser({super.key, 
    this.onSelected,
    this.initialValue,
    this.promptText = AppLanguage.selectDate,
    this.fontColor = FontColor.button,
    this.fontWeight = FontWeight.bold,
    this.fontSize = FontSize.large,
    this.textAlign,
    this.yearsBefore = 0,
    this.yearsAfter = 1,
    this.firstAvailableDate,
    this.lastAvailableDate,
    this.textOverride,
    this.initialTapAction,
    this.value,
    this.disabled = false,
    this.thickWhiteBorder = false,
    this.horizontalPadding,
  });

  final DateTime? initialValue;
  final Function? onSelected;
  final String promptText;
  final FontColor fontColor;
  final FontWeight fontWeight;
  final FontSize fontSize;
  final TextAlign? textAlign;
  final int yearsBefore;
  final int yearsAfter;
  final DateTime? firstAvailableDate;
  final DateTime? lastAvailableDate;
  final String? textOverride;
  final VoidCallback? initialTapAction;
  final DateTime? value;
  final bool disabled;
  final bool thickWhiteBorder;
  final double? horizontalPadding;

  @override
  State<DateChooser> createState() => _DateChooserState();
}

class _DateChooserState extends State<DateChooser> {
  DateTime now = DateTime.now();
  DateTime? selectedDate;

  Future<void> _selectDate(BuildContext context) async {
    final yearsBefore = widget.yearsBefore;
    final yearsAfter = widget.yearsAfter;

    DateTime firstDate = widget.firstAvailableDate ?? (yearsBefore > 0? now.subtract(Duration(days: yearsBefore.abs() * 365)): now.add(Duration(days: yearsBefore.abs() * 365)));
    DateTime lastDate = widget.lastAvailableDate ?? (yearsAfter > 0? now.add(Duration(days: yearsAfter.abs() * 365)): now.subtract(Duration(days: yearsAfter.abs() * 365)));
    DateTime initialDate = selectedDate ?? (now.isBefore(lastDate) && now.isAfter(firstDate)? now: firstDate);

    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: initialDate,
        firstDate: firstDate,
        lastDate: lastDate
    );
    if(picked != null) {
      widget.onSelected?.call(picked);
    }
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    selectedDate ??= widget.initialValue;
    if (widget.value != null) {
      selectedDate = widget.value;
    }
    return Container(
      padding: widget.thickWhiteBorder ? EdgeInsets.symmetric(vertical: Dimensions.SLIM_MARGIN, horizontal: widget.horizontalPadding ?? Dimensions.SLIM_MARGIN) : null,
      decoration: widget.thickWhiteBorder ? BoxDecoration(
              border: Border.all(
                color: AppColors.thickWhiteBorder,
                width: AppConstants.thickWhiteBorderWidth,
              ),
              borderRadius: BorderRadiusExtension.thickBorderRadius
            ) : null,
      child: TappableText(
        onTap: () {
          if (!widget.disabled) {
            _selectDate(context);
          }
          if (widget.initialTapAction != null) widget.initialTapAction!();
        },
        text: widget.textOverride != null ? widget.textOverride! : selectedDate == null? widget.promptText: "${selectedDate!.toLocal()}".split(' ')[0],
        fontColor: selectedDate == null? widget.fontColor : FontColor.black,
        fontSize: widget.fontSize,
        fontWeight: widget.fontWeight,
        textAlign: widget.textAlign,
      ),
    );
  }
}

class InputDateChooser extends StatelessWidget {
  const InputDateChooser({super.key, 
    this.height = Dimensions.SIGNUP_INPUT_HEIGHT,
    this.onSelected,
    this.initialValue,
    this.promptText = AppLanguage.selectDate,
    this.yearsBefore = 0,
    this.yearsAfter = 1,
    this.fontSize = FontSize.normal,
    this.initialTapAction,
    this.borderColor = AppColors.textFieldHint
  });

  final double height;
  final DateTime? initialValue;
  final Function? onSelected;
  final String promptText;
  final int yearsBefore;
  final int yearsAfter;
  final VoidCallback? initialTapAction;
  final Color borderColor;
  final FontSize fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
        height: height,
        decoration: BoxDecoration(
          border: Border.all(
              color: borderColor
          ),
          borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
          color: AppColors.textField,
        ),
        child: Center(
            child: DateChooser(
              initialValue: initialValue,
              fontColor: FontColor.hintText,
              fontWeight: FontWeight.normal,
              fontSize: fontSize,
              promptText: promptText,
              onSelected: onSelected,
              yearsAfter: yearsAfter,
              yearsBefore: yearsBefore,
              initialTapAction: initialTapAction
            )
        )
    );
  }
}