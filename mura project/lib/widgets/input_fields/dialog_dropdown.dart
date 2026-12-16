import 'package:flutter/material.dart';
import 'package:mura/extensions/text_styling.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class DialogDropdown extends StatelessWidget {
  const DialogDropdown({
    super.key,
    this.value,
    required this.values,
    this.labels,
    this.defaultValue,
    this.hint,
    this.onChanged,
    this.disabled = false,
    this.width,
    this.leadingIconColor,
    this.iconDisabledColor = Colors.grey,
    this.contentOpacity,
  });
  
  final String? value;
  final List<String> values;
  final List<String>? labels;
  final String? defaultValue;
  final String? hint;
  final void Function(String?)? onChanged;
  final bool disabled;
  final double? width;
  final FontColor? leadingIconColor;
  final Color iconDisabledColor;
  final double? contentOpacity;

  List<DropdownMenuItem<String>> get items => values.map((v) {
        String label = labels?[values.indexOf(v)] ?? v;

      return DropdownMenuItem(
        value: v,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            border: values.indexOf(v) == values.length - 1 ? null : Border(bottom: BorderSide(width: 1, color: AppColors.transparent))
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Space(customHeight: ((kMinInteractiveDimension - Dimensions.LARGE_FONT) / 2) - 3.1,),
              FittedBox(
                child: TextDisplay(
                  text: label,
                  fontColor: FontColor.primary,
                  fontSize: FontSize.large,
                ),
              ),
            ],
          ),
        )
      );
    }).toList();

  @override
  Widget build(BuildContext context) {
    return SectionContainer(
      height: MediaQuery.of(context).size.height * Dimensions.PU_TEXTBOX_INPUT_HEIGHT_FACTOR,
      width: width,
      padding: EdgeInsets.only(left: Dimensions.SLIM_MARGIN),
      borderWidth: AppConstants.thickWhiteBorderWidth,
      child: DropdownButtonHideUnderline(
        child: Opacity(
            opacity:
                disabled ? AppConstants.disabledOpacity : contentOpacity ?? 1,
          child: DropdownButton(
            isExpanded: true,
            value: value ?? defaultValue,
            items: items,
            style: TextStyle(
              fontWeight: FontWeightExtension.dialogInputValueFontWeight,
              fontSize: FontSize.dialogInput.fontSize,
              color: FontColor.dialogInputValue.color,
            ),
            iconEnabledColor: leadingIconColor != null ? leadingIconColor!.color : FontColor.dialogInputHint.color,
            iconDisabledColor: iconDisabledColor,
            hint: hint == null 
              ? null 
              : TextDisplay(
                text: hint!,
                fontWeight: FontWeightExtension.dialogInputHintFontWeight,
                fontColor: FontColor.dialogInputValue,
                fontSize: FontSize.dialogInput,
              ),
            onChanged: disabled ? null : onChanged,
            selectedItemBuilder: (context) => values.map((value) {
              String label = labels?[values.indexOf(value)] ?? value;
        
              return Align(
                alignment: Alignment.centerLeft,
                child: TextDisplay(
                  text: label,
                  fontWeight: FontWeightExtension.dialogInputValueFontWeight,
                  fontColor: FontColor.primary,
                  fontSize: FontSize.dialogInput,
                ),
              );
            },).toList(),
              ),
        ),
    ));
  }
}
