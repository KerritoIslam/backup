import 'package:flutter/material.dart';
import 'package:mura/extensions/text_styling.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/date_chooser.dart';
import 'package:mura/widgets/text_display.dart';

class DialogDateChooser extends StatefulWidget {
  final DateTime? value;
  final void Function(DateTime value) onSelected;
  final String promptText;
  final DateTime? firstAvailableDate;
  final DateTime? lastAvailableDate;
  final Function()? initialTapAction;
  final bool disabled;

  const DialogDateChooser({
    super.key,
    this.value,
    required this.onSelected,
    required this.promptText,
    this.firstAvailableDate,
    this.lastAvailableDate,
    this.initialTapAction,
    this.disabled = false,
  });

  @override
  State<DialogDateChooser> createState() => _DialogDateChooserState();
}

class _DialogDateChooserState extends State<DialogDateChooser> {
  bool get _isDateSelected => widget.value != null;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: widget.disabled ? AppConstants.disabledOpacity : 1,
      child: Container(
        height: MediaQuery.of(context).size.height *
            Dimensions.PU_TEXTBOX_INPUT_HEIGHT_FACTOR,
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
          child: DateChooser(
              textAlign: TextAlignExtension.dialogInputTextAlign,
              firstAvailableDate: widget.firstAvailableDate,
              lastAvailableDate: widget.lastAvailableDate,
              promptText: widget.promptText,
              onSelected: widget.onSelected,
              fontColor: _isDateSelected
                  ? FontColor.dialogInputValue
                  : FontColor.dialogInputHint,
              fontWeight: _isDateSelected
                  ? FontWeightExtension.dialogInputValueFontWeight
                  : FontWeightExtension.dialogInputHintFontWeight,
              value: widget.value,
              initialTapAction: widget.initialTapAction,
              disabled: widget.disabled
          ),
        ),
      ),
    );
  }
}
