import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mura/extensions/text_styling.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/bubble_tag.dart';
import 'package:mura/widgets/input_fields/dialog_input_field.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class TagsInputField extends StatefulWidget {
  const TagsInputField(
      {super.key,
      this.title,
      required this.controller,
      this.onChanged,
      this.onSubmitted,
      required this.type,
      this.textMaxLength,
      this.digitsBeforeDecimalLimit,
      this.intDigitLimit,
      required this.disabled,
      this.prefix,
      this.suffix,
      this.suffixColor,
      required this.multiline,
      this.validator,
      required this.noBorder,
      this.textAlign,
      this.focus,
      this.height,
      this.fontSize,
      this.inputFormatters,
      this.padding,
      this.isDense});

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

  @override
  TagsInputFieldState createState() {
    return TagsInputFieldState();
  }
}

class TagsInputFieldState extends State<TagsInputField> {
  final FocusNode _tagFocusNode = FocusNode();
  List<String> _tags = [];

  @override
  void initState() {
    super.initState();
    _tags =
        widget.controller.text == "" ? [] : widget.controller.text.split(',');
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height ??
          MediaQuery.of(context).size.height *
                  (Dimensions.PU_TEXTBOX_INPUT_HEIGHT_FACTOR *
                      (widget.multiline ? 2.5 : 1)) +
              (widget.validator != null &&
                      widget.validator!(widget.controller.text) != null
                  ? widget.validator!(widget.controller.text)!.isNotEmpty
                      ? AppConstants.dialogValidationErrorHeight
                      : 0
                  : 0),
      child: TagsInput<String>(
        tags: _tags.join(','),
        multiline: widget.multiline,
        validator: widget.validator,
        values: _tags,
        myDecoration: InputDecoration(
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
        strutStyle: const StrutStyle(fontSize: 15),
        onChanged: _onChanged,
        onSubmitted: _onSubmitted,
        tagBuilder: _tagBuilder,
      ),
    );
  }

  Widget _tagBuilder(BuildContext context, String topping) {
    return ToppingInputTag(
      topping: topping,
      onDeleted: _onTagDeleted,
      onSelected: _onTagTapped,
    );
  }

  void _onTagTapped(String topping) {}

  void _onTagDeleted(String topping) {
    setState(() {
      _tags.remove(topping);
    });
    widget.onChanged!(_tags.join(','));
    if (widget.validator != null) {
        widget.validator!(_tags.join(','));
      }
  }

  void _onSubmitted(String text) {
    if (text.trim().isNotEmpty) {
      setState(() {
        _tags = <String>[..._tags, text.trim()];
      });
      widget.onChanged!(_tags.join(','));
      if (widget.validator != null) {
        widget.validator!(_tags.join(','));
      }
    } else {
      _tagFocusNode.unfocus();
    }
  }

  void _onChanged(List<String> data) {
    setState(() {
      _tags = data;
    });
  }
}

class TagsInput<T> extends StatefulWidget {
  const TagsInput({
    super.key,
    required this.values,
    this.decoration = const InputDecoration(),
    this.style,
    this.strutStyle,
    required this.myDecoration,
    required this.tagBuilder,
    required this.onChanged,
    this.onTagTapped,
    this.onSubmitted,
    this.onTextChanged,
    this.validator,
    required this.multiline,
    required this.tags,
  });

  final InputDecoration myDecoration;
  final List<T> values;
  final InputDecoration decoration;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final ValueChanged<List<T>> onChanged;
  final ValueChanged<T>? onTagTapped;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onTextChanged;
  final String? Function(String?)? validator;
  final bool multiline;
  final Widget Function(BuildContext context, T data) tagBuilder;
  final String tags;

  @override
  TagsInputState<T> createState() => TagsInputState<T>();
}

class TagsInputState<T> extends State<TagsInput<T>> {
  @visibleForTesting
  late final TagsInputEditingController<T> controller;

  String _previousText = '';
  TextSelection? _previousSelection;

  @override
  void initState() {
    super.initState();
    controller =
        TagsInputEditingController<T>(<T>[...widget.values], widget.tagBuilder);
    controller.addListener(_textListener);
  }

  @override
  void dispose() {
    controller.removeListener(_textListener);
    controller.dispose();

    super.dispose();
  }

  void _textListener() {
    final String currentText = controller.text;
    const int kObjectReplacementChar = 0xFFFE;
    final String char = String.fromCharCode(kObjectReplacementChar);
    String cleanedText = currentText.replaceAll(RegExp(char), '').trim();

    if (cleanedText.endsWith(',') && cleanedText.length <= 13) {
      widget.onSubmitted!(cleanedText.substring(0, cleanedText.length - 1));
    }
    if (cleanedText.length > 13) {
      if (cleanedText.endsWith(',')) {
        widget.onSubmitted!(cleanedText.substring(0, cleanedText.length - 1));
      } else {
        AppMethods.showToast(context, message: AppLanguage.enterAComma);
        cleanedText = cleanedText.substring(0, 13);
        controller.value = controller.value.copyWith(
          text: cleanedText,
          selection: TextSelection(
              baseOffset: cleanedText.length, extentOffset: cleanedText.length),
          composing: TextRange.empty,
        );
      }
    } else {
      if (_previousSelection != null) {
        final int currentNumber = countReplacements(currentText);
        final int previousNumber = countReplacements(_previousText);

        final int cursorEnd = _previousSelection!.extentOffset;
        final int cursorStart = _previousSelection!.baseOffset;

        final List<T> values = <T>[...widget.values];
        if (currentNumber < previousNumber && currentNumber != values.length) {
          if (cursorStart == cursorEnd) {
            values.removeRange(cursorStart - 1, cursorEnd);
          } else {
            if (cursorStart > cursorEnd) {
              values.removeRange(cursorEnd, cursorStart);
            } else {
              values.removeRange(cursorStart, cursorEnd);
            }
          }
          widget.onChanged(values);
        }
      }
    }

    _previousText = currentText;
    _previousSelection = controller.selection;
  }

  static int countReplacements(String text) {
    return text.codeUnits
        .where(
            (int u) => u == TagsInputEditingController.kObjectReplacementChar)
        .length;
  }

  @override
  Widget build(BuildContext context) {
    controller.updateValues(<T>[...widget.values]);

    return TextFormField(
      validator: (value) => widget.validator!(widget.tags),
      maxLines: widget.multiline ? 10 : 1,
      decoration: widget.myDecoration,
      textInputAction: TextInputAction.done,
      style: widget.style,
      strutStyle: widget.strutStyle,
      controller: controller,
      onChanged: (String value) =>
          widget.onTextChanged?.call(controller.textWithoutReplacements),
      onFieldSubmitted: (String value) =>
          widget.onSubmitted?.call(controller.textWithoutReplacements),
    );
  }
}

class TagsInputEditingController<T> extends TextEditingController {
  TagsInputEditingController(this.values, this.tagBuilder)
      : super(
          text: String.fromCharCode(kObjectReplacementChar) * values.length,
        );

  // This constant character acts as a placeholder in the TextField text value.
  // There will be one character for each of the InputTag displayed.

  static const int kObjectReplacementChar = 0xFFFE;

  List<T> values;

  final Widget Function(BuildContext context, T data) tagBuilder;

  /// Called whenever Tag is either added or removed
  /// from the outside the context of the text field.
  void updateValues(List<T> values) {
    if (values.length != this.values.length) {
      final String char = String.fromCharCode(kObjectReplacementChar);
      final int length = values.length;
      value = TextEditingValue(
        text: char * length,
        selection: TextSelection.collapsed(offset: length),
      );
      this.values = values;
    }
  }

  String get textWithoutReplacements {
    final String char = String.fromCharCode(kObjectReplacementChar);
    return text.replaceAll(RegExp(char), '');
  }

  String get textWithReplacements => text;

  @override
  TextSpan buildTextSpan(
      {required BuildContext context,
      TextStyle? style,
      required bool withComposing}) {
    final Iterable<WidgetSpan> tagWidgets =
        values.map((T v) => WidgetSpan(child: tagBuilder(context, v)));

    return TextSpan(
      style: style,
      children: <InlineSpan>[
        ...tagWidgets,
        if (textWithoutReplacements.isNotEmpty)
          TextSpan(text: textWithoutReplacements)
      ],
    );
  }
}

class ToppingInputTag extends StatelessWidget {
  const ToppingInputTag({
    super.key,
    required this.topping,
    required this.onDeleted,
    required this.onSelected,
  });

  final String topping;
  final ValueChanged<String> onDeleted;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 4),
      child: BubbleTag(
        color: AppColors.sgTagCardColor,
        stringWidget: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextDisplay(
              text: topping,
              fontColor: FontColor.programTitle,
              fontWeight: FontWeight.bold,
            ),
            Space(),
            GestureDetector(
              child: Icon(
                Icons.close,
                color: AppColors.programTitle,
                size: 15,
              ),
              onTap: () => onDeleted(topping),
            )
          ],
        ),
      ),
    );
  }
}
