import 'package:flutter/material.dart';
import 'package:mura/extensions/text_styling.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/time_chooser.dart';

class DialogTimeChooser extends StatelessWidget {
  const DialogTimeChooser({
    super.key,
    this.value,
    required this.onSelected,
    this.hint,
    this.timeChooserKey
  });

  final TimeOfDay? value;
  final void Function(TimeOfDay value) onSelected;
  final String? hint;
  final GlobalKey? timeChooserKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * Dimensions.PU_TEXTBOX_INPUT_HEIGHT_FACTOR * .9,
      width: MediaQuery.of(context).size.width * .3,
      padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN),
      decoration: BoxDecoration(
        border: Border.all(
          width: AppConstants.thickWhiteBorderWidth,
          color: AppColors.thickWhiteBorder,
        ),
        borderRadius: BorderRadius.all(
          Radius.circular(Dimensions.CARD_ROUNDING),
        ),
      ),
      child: Center(
        child: TimeChooser(
          key: timeChooserKey,
          fontColor: _isTimeSelected ? FontColor.dialogInputValue : FontColor.dialogInputHint,
          fontWeight: _isTimeSelected
            ? FontWeightExtension.dialogInputValueFontWeight
            : FontWeightExtension.dialogInputHintFontWeight,
          hint: hint,
          value: value,
          onSelected: onSelected,
        ),
      ),
    );
  }

  bool get _isTimeSelected => value != null;
}
