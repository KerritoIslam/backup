import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mura/extensions/global_key.dart';
import 'package:mura/extensions/text_editing_controller.dart';
import 'package:mura/extensions/text_styling.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';
import 'package:mura/widgets/text_display.dart';

enum DialogInputType { string, int, double }

class DialogInputField extends StatefulWidget {
  const DialogInputField({
    super.key,
    this.title,
    required this.controller,
    required this.type,
    this.onChanged,
    this.onSubmitted,
    this.focus,
    this.readOnly = false,
    this.textMaxLength,
    this.digitsBeforeDecimalLimit,
    this.intDigitLimit,
    this.disabled = false,
    this.prefix,
    this.suffix,
    this.suffixColor,
    this.multiline = false,
    this.validator,
    this.noBorder = false,
    this.textAlign,
    this.height,
    this.inputFormatters,
    this.padding,
    this.fontSize,
    this.isDense,
    this.maxLines,
    this.textStyle,
    this.expands = false,
    this.isReturnVisible = true,
    this.textInputAction,
  });

  final String? title;
  final TextEditingController controller;
  final void Function(String value)? onChanged;
  final void Function(String value)? onSubmitted;
  final DialogInputType type;
  final int? textMaxLength;
  final int? digitsBeforeDecimalLimit;
  final int? intDigitLimit;
  final bool disabled;
  final String? prefix;
  final bool readOnly;
  final TextStyle? textStyle;
  final String? suffix;
  final FontColor? suffixColor;
  final bool multiline;
  final String? Function(String?)? validator;
  final bool noBorder;
  final TextAlign? textAlign;
  final FocusNode? focus;
  final double? height;
  final double? fontSize;
  final List<TextInputFormatter>? inputFormatters;
  final EdgeInsetsGeometry? padding;
  final bool? isDense;
  final int? maxLines;
  final bool expands;
  final TextInputAction? textInputAction;
  final bool isReturnVisible;

  @override
  State<DialogInputField> createState() => _DialogInputFieldState();
}

class _DialogInputFieldState extends State<DialogInputField>
    with WidgetsBindingObserver {
  FocusNode focusNode = FocusNode();
  late final GlobalKey _inputKey;

  @override
  void initState() {
    focusNode = widget.focus ?? FocusNode();
    _inputKey = GlobalKey();

    WidgetsBinding.instance.addObserver(this);
    super.initState();
  }

  // Make sure the focus goes away when keyboard is dismissed
  @override
  void didChangeMetrics() {
    /*WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && WidgetsBinding.instance.window.viewInsets.bottom == 0) {
        focusNode.unfocus();
      }
    });*/
    super.didChangeMetrics();
  }

  @override
  void dispose() {
    super.dispose();
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height ??
          MediaQuery.of(context).size.height *
                  (Dimensions.PU_TEXTBOX_INPUT_HEIGHT_FACTOR *
                      (widget.multiline ? 2 : 1)) +
              (widget.validator != null &&
                      widget.validator!(widget.controller.text) != null
                  ? widget.validator!(widget.controller.text)!.isNotEmpty
                      ? AppConstants.dialogValidationErrorHeight
                      : 0
                  : 0),
      child: Opacity(
        opacity: widget.disabled ? AppConstants.disabledOpacity : 1,
        child: Stack(
          children: [
            TextFormField(
              key: _inputKey,
              expands: widget.expands,
              readOnly: widget.readOnly,
              textAlign: widget.textAlign ??
                  (widget.multiline
                      ? TextAlignExtension.dialogInputMultiLineTextAlign
                      : TextAlignExtension.dialogInputTextAlign),
              controller: widget.controller,
              // onFieldSubmitted: null,
              focusNode: focusNode,
              onFieldSubmitted: widget.onSubmitted,
              onTapOutside: (event) {
                if (widget.onSubmitted != null) {
                  widget.onSubmitted!(widget.controller.text);
                }
                focusNode.unfocus();
              },
              onChanged: widget.onChanged,
              style: widget.textStyle ?? TextStyle(
                color: FontColor.dialogInputValue.color,
                fontWeight: FontWeightExtension.dialogInputValueFontWeight,
                fontSize: widget.fontSize,
              ),
              decoration: InputDecoration(
                isDense: widget.isDense,
                hintText: widget.title,
                hintStyle: TextStyle(
                    color: FontColor.dialogInputHint.color,
                    fontWeight: FontWeightExtension.dialogInputHintFontWeight),
                errorMaxLines: 3,
                contentPadding: widget.padding ??
                    EdgeInsets.only(
                        top: widget.multiline ? Dimensions.NORMAL_MARGIN : 0,
                        left: widget.suffix != null
                            ? Dimensions.THIN_MARGIN
                            : Dimensions.NORMAL_MARGIN,
                        right: widget.suffix != null
                            ? Dimensions.THIN_MARGIN
                            : Dimensions.NORMAL_MARGIN),
                border: widget.noBorder
                    ? InputBorder.none
                    : MaterialStateOutlineInputBorder.resolveWith(
                        (states) => OutlineInputBorder(
                          borderSide: BorderSide(
                            color: AppColors.thickWhiteBorder,
                            width: AppConstants.thickWhiteBorderWidth,
                          ),
                          borderRadius: BorderRadius.all(
                            Radius.circular(Dimensions.CARD_ROUNDING),
                          ),
                        ),
                      ),
                prefixIcon: widget.prefix != null
                    ? Padding(
                        padding: EdgeInsets.only(left: Dimensions.NORMAL_MARGIN),
                        child: TextDisplay(
                            text: widget.prefix!,
                            fontWeight: widget.controller.text.isNotEmpty
                                ? FontWeightExtension.dialogInputValueFontWeight
                                : FontWeightExtension.dialogInputHintFontWeight,
                            fontColor: widget.controller.text.isEmpty
                                ? FontColor.dialogInputHint
                                : FontColor.dialogInputValue))
                    : null,
                prefixIconConstraints: BoxConstraints(minWidth: 0, minHeight: 0),
                suffixIcon: widget.suffix != null
                    ? Padding(
                        padding: EdgeInsets.only(
                          right: Dimensions.NORMAL_MARGIN,
                        ),
                        child: TextDisplay(
                            text: widget.suffix!,
                            fontWeight: widget.controller.text.isNotEmpty
                                ? FontWeightExtension.dialogInputValueFontWeight
                                : FontWeightExtension.dialogInputHintFontWeight,
                            fontColor: widget.suffixColor ??
                                (widget.controller.text.isEmpty
                                    ? FontColor.dialogInputHint
                                    : FontColor.dialogInputValue)))
                    : null,
                suffixIconConstraints: BoxConstraints(minWidth: 0, minHeight: 0),
              ),
              keyboardType: _keyboard,
              minLines: 1,
              inputFormatters: widget.inputFormatters ?? _inputFormatters,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: widget.validator,
              enabled: !widget.disabled,
              textInputAction: widget.textInputAction,
              maxLines: widget.expands ? null : widget.maxLines ?? (widget.multiline ? 10 : 1),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Visibility(
                visible: widget.isReturnVisible && _inputKey.getTextFieldHeight() > 50,
                child: TappableIcon(
                  Icons.keyboard_return,
                  size: Dimensions.MEDIUM_ICON_SIZE,
                  color: AppColors.black,
                  onTap: () => widget.controller.insertNewLine(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<TextInputFormatter> get _inputFormatters {
    late String regex;
    if (widget.type == DialogInputType.int) {
      if (widget.intDigitLimit != null) {
        regex = r'^\d{0,' '${widget.intDigitLimit}}';
      } else {
        regex = r'^\d+';
      }
      return [FilteringTextInputFormatter.allow(RegExp(regex))];
    } else if (widget.type == DialogInputType.double) {
      late String regex;
      if (widget.digitsBeforeDecimalLimit != null) {
        regex = r'^\d{0,' '${widget.digitsBeforeDecimalLimit}' r'}(\.\d{0,2})?';
      } else {
        regex = r'^\d+(\.\d{0,2})?';
      }
      if (widget.intDigitLimit != null) {
        regex = r'^\d{0,' '${widget.intDigitLimit}}';
      } else {
        regex = r'^\d+';
      }
      return [FilteringTextInputFormatter.allow(RegExp(regex))];
    } else if (widget.type == DialogInputType.double) {
      late String regex;
      if (widget.digitsBeforeDecimalLimit != null) {
        regex =
            r'^\d{0,' '${widget.digitsBeforeDecimalLimit}' r'}(\.\d{0,2})?';
      } else {
        regex = r'^\d+(\.\d{0,2})?';
      }
      return [FilteringTextInputFormatter.allow(RegExp(regex))];
    } else if (widget.type == DialogInputType.string &&
        widget.textMaxLength != null) {
      return [LengthLimitingTextInputFormatter(widget.textMaxLength!)];
    } else {
      return [];
    }
  }

  TextInputType? get _keyboard {
    if (widget.type == DialogInputType.int) {
      return TextInputType.numberWithOptions(decimal: false);
    } else if (widget.type == DialogInputType.double) {
      return TextInputType.numberWithOptions(decimal: true);
    } else if (widget.type == DialogInputType.string && widget.multiline) {
      return TextInputType.multiline;
    }
    return null;
  }
}
