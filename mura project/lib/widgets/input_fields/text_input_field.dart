import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';

class TextInputFormField extends StatefulWidget {
  const TextInputFormField({
    super.key,
    this.multiline = false,
    this.height,
    required this.onChanged,
    this.hintText,
    this.validation,
    this.keyboardType,
    this.initialText,
    this.textFormatters,
    this.prefixText,
    this.thickWhiteBorder = false
  });

  final bool multiline;
  final double? height;
  final Function(String) onChanged;
  final String? hintText;
  final Function(String?)? validation;
  final TextInputType? keyboardType;
  final String? initialText;
  final List<TextInputFormatter>? textFormatters;
  final String? prefixText;
  final bool thickWhiteBorder;
  
  @override
  State<TextInputFormField> createState() => _TextInputFormFieldState();
}

class _TextInputFormFieldState extends State<TextInputFormField> with WidgetsBindingObserver {
  late TextEditingController controller = TextEditingController();
  FocusNode focusNode = FocusNode();

  @override 
  void initState() {
    controller.text = widget.initialText ?? "";
    WidgetsBinding.instance.addObserver(this);
    super.initState();
  }

  // Make sure the focus goes away when keyboard is dismissed
  @override
  void didChangeMetrics() {
    final value = View.of(context).viewInsets.bottom;
    if (MediaQuery.of(context).viewInsets.bottom != 0) {
      if (value == 0) {
        focusNode.unfocus();
      }
    }
    super.didChangeMetrics();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    focusNode.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {

    return SizedBox(
      height: widget.multiline ? MediaQuery.of(context).size.height * .14 : widget.height ?? MediaQuery.of(context).size.height * .08,
      child: TextFormField(
        autovalidateMode: AutovalidateMode.onUserInteraction,
        onChanged: (value){
          widget.onChanged(controller.text);
        },
        controller: controller,
        focusNode: focusNode,
        style: TextStyle(
          fontSize: FontSize.large.fontSize,
          color: FontColor.primary.color,
        ),
        decoration: InputDecoration(
          border: widget.thickWhiteBorder ? MaterialStateOutlineInputBorder.resolveWith(
            (states) => OutlineInputBorder(
              borderSide: BorderSide(
                color: AppColors.thickWhiteBorder,
                width: AppConstants.thickWhiteBorderWidth,
              ),
              borderRadius: BorderRadius.all(
                Radius.circular(Dimensions.CARD_ROUNDING),
              ),
            ),
          ) : OutlineInputBorder(
            borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
          ),
          filled: !widget.thickWhiteBorder,
          fillColor: AppColors.textField,
          hintText: widget.hintText,
          hintStyle: TextStyle(
            fontSize: FontSize.large.fontSize,
            color: FontColor.hintText.color
          ),
          errorStyle: TextStyle(
            fontSize: FontSize.normal.fontSize,
          ),
          prefixText: widget.prefixText,
        ),
        keyboardType: widget.multiline ? TextInputType.multiline : widget.keyboardType,
        maxLines: widget.multiline ? 10 : 1,
        validator: (value) => widget.validation?.call(value),
        inputFormatters: widget.textFormatters ?? [],
      )
    );
  }
}