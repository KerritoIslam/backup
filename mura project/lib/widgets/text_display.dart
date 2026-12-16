import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mura/extensions/string.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';

enum FontSize {
  appbar,
  mainTabTitle,
  mainTabTitleCramped,
  notificationTabTitle,
  cardTitle,
  header,
  xxlarge,
  xlargeplus,
  xlarge,
  large,
  normalPlus,
  normal,
  small,
  xsmall,
  xxmall,
  smaller,
  huge,
  dialogInput,
  xhuge
}

enum FontFamily {
  primary,
  price,
  dashCredentials,
  profileHeader,
}

enum FontCase { indifferent, camel, upper, lower }

enum FontColor {
  appBar,
  primary,
  feint,
  feinter,
  dark,
  darker,
  darkest,
  button,
  tab,
  white,
  replyText,
  programTitle,
  programCategory,
  hintText,
  appAccent,
  unit,
  black,
  website,
  deepBlue,
  darkBlue,
  blueHyperlink,
  hyperlink,
  secondaryAccent,
  error,
  dialogInputHint,
  dialogInputDropdownHint,
  dialogInputValue,
  opacityFeintText,
  opacityWhiteText,
  notificationBlue,
  filterText,
  tertiaryAccent
}

extension TextTypeExtension on FontSize {
  double get fontSize {
    switch (this) {
      case FontSize.huge:
        return Dimensions.HUGE_FONT;
      case FontSize.appbar:
        return Dimensions.APPBAR_FONT;
      case FontSize.cardTitle:
        return Dimensions.CARD_TITLE_FONT;
      case FontSize.header:
        return Dimensions.HEADER_FONT;
      case FontSize.mainTabTitle:
      case FontSize.notificationTabTitle:
        return Dimensions.XLARGE_FONT;
      case FontSize.xxlarge:
        return Dimensions.XXLARGE_FONT;
      case FontSize.xlargeplus:
        return Dimensions.XLARGE_FONT_PLUS;
      case FontSize.xlarge:
        return Dimensions.XLARGE_FONT;
      case FontSize.large:
        return Dimensions.LARGE_FONT;
      case FontSize.normalPlus:
        return Dimensions.NORMAL_PLUS_FONT;
      case FontSize.mainTabTitleCramped:
        return Dimensions.LARGE_FONT;
      case FontSize.normal:
      case FontSize.dialogInput:
        return Dimensions.NORMAL_FONT;
      case FontSize.small:
        return Dimensions.SMALL_FONT;
      case FontSize.xsmall:
        return Dimensions.XSMALL_FONT;
      case FontSize.xxmall:
        return Dimensions.XXSMALL_FONT;
      case FontSize.smaller:
        return Dimensions.SMALLER_FONT;
      case FontSize.xhuge:
        return Dimensions.XHUGE_FONT;
    }
  }
}

extension FontColorExtension on FontColor {
  Color get color {
    switch (this) {
      case FontColor.replyText:
        return AppColors.replyText;
      case FontColor.primary:
        return AppColors.text;
      case FontColor.unit:
        return AppColors.unitcolor;
      case FontColor.feinter:
        return Colors.transparent;
      case FontColor.feint:
        return AppColors.feintText;
      case FontColor.dark:
        return Colors.transparent;
      case FontColor.darker:
        return AppColors.website;
      case FontColor.deepBlue:
        return AppColors.deepBlue;
      case FontColor.darkBlue:
        return AppColors.darkBlue;
      case FontColor.darkest:
      case FontColor.dialogInputValue:
        return AppColors.deepBlue;
      case FontColor.appBar:
      case FontColor.button:
      case FontColor.tab:
        return AppColors.buttonText;
      case FontColor.white:
      case FontColor.dialogInputHint:
        return Colors.white;
      case FontColor.black:
        return Colors.black;
      case FontColor.programTitle:
        return AppColors.programTitle;
      case FontColor.programCategory:
        return AppColors.programCategories;
      case FontColor.hintText:
        return AppColors.textFieldHint;
      case FontColor.appAccent:
        return AppColors.mainAccent;
      case FontColor.blueHyperlink:
        return AppColors.blueHyperlink;
      case FontColor.website:
        return AppColors.website;
      case FontColor.hyperlink:
        return AppColors.programCategories;
      case FontColor.secondaryAccent:
        return AppColors.secondaryAccent;
      case FontColor.error:
        return AppColors.stopAccent;
      case FontColor.dialogInputDropdownHint:
        return AppColors.feinterDark;
      case FontColor.opacityFeintText:
        return AppColors.feintText.withOpacity(0.6);
      case FontColor.opacityWhiteText:
        return AppColors.white.withOpacity(0.6);
      case FontColor.notificationBlue:
        return AppColors.mainAccent;
      case FontColor.tertiaryAccent:
        return AppColors.tertiaryAccent;
      case FontColor.filterText:
      return AppColors.studySelectionColorYellow;
    }
  }
}

extension FontCaseExtension on FontCase {
  String convertText(String text) {
    switch (this) {
      case FontCase.indifferent:
        return text;
      case FontCase.camel:
        if (text.trim().isEmpty) return "";
        List<String> words = text.trim().split(" ");
        return words
            .map((word) => word.length > 1
                ? word.substring(0, 1).toUpperCase() + word.substring(1, word.length)
                : word.toUpperCase())
            .toList()
            .join(' ');
      case FontCase.upper:
        return text.toUpperCase();
      case FontCase.lower:
        return text.toLowerCase();
    }
  }
}

extension FontFamilyExtension on FontFamily {
  String get name {
    switch (this) {
      case FontFamily.primary:
        return 'Nunito';
      case FontFamily.price:
        return 'NotoSans';
      case FontFamily.dashCredentials:
        return 'Montserrat';
      case FontFamily.profileHeader:
        return 'Oswald';
    }
  }
}

class TextDisplay extends StatelessWidget {
  const TextDisplay({
    super.key,
    required this.text,
    this.fontFamily = FontFamily.primary,
    this.textAlign = TextAlign.start,
    this.fontWeight = FontWeight.normal,
    this.fontSize = FontSize.normal,
    this.fontCase = FontCase.indifferent,
    this.fontColor = FontColor.primary,
    this.overflow = TextOverflow.fade,
    this.prefix,
    this.obscureText = false,
    this.hardCodedSize,
    this.maxLines,
    this.fontHeight,
    this.softWrap,
    this.decoration,
    this.fontStyle,
    this.boldedPhrases,
  });
  final String text;
  final FontFamily? fontFamily;
  final TextAlign? textAlign;
  final FontWeight? fontWeight;
  final FontSize? fontSize;
  final FontCase? fontCase;
  final FontColor? fontColor;
  final TextOverflow? overflow;
  final bool? obscureText;
  final int? maxLines;
  final double? fontHeight;
  final bool? softWrap;
  final double? hardCodedSize;
  final TextDecoration? decoration;
  final List<String>? boldedPhrases;
  final FontStyle? fontStyle;
  final String? prefix;

  @override
  Widget build(BuildContext context) {
    String formattedText = fontCase!.convertText(text);
    if (obscureText ?? false) formattedText = formattedText.replaceAll(RegExp(r"."), "*");
    return (boldedPhrases ?? []).isNotEmpty
        ? RichText(
            text: _buildBoldedTextSpan((prefix ?? "") + formattedText),
            textAlign: textAlign ?? TextAlign.left,
            maxLines: maxLines,
            softWrap: softWrap ?? false,
            overflow: overflow ?? TextOverflow.fade,
          )
        : Text(
            (prefix ?? "") + formattedText,
            textAlign: textAlign,
            maxLines: maxLines,
            softWrap: softWrap,
            style: styles(withBold: true),
          );
  }

  TextStyle styles({required bool withBold}) => TextStyle(
        fontSize: hardCodedSize ?? fontSize!.fontSize,
        fontFamily: fontFamily!.name,
        fontWeight: withBold ? fontWeight : null,
        color: fontColor!.color,
        overflow: overflow,
        height: fontHeight,
        decoration: decoration,
        fontStyle: fontStyle,
      );

  TextSpan _buildBoldedTextSpan(String formattedText) {
    final List<TextSpan> spans = [];
    // split the text into words
    final List<String> words = formattedText.split(' ');

    // iterate through each word and check if it matches any of the bolded phrases
    for (int i = 0; i < words.length; i++) {
      bool found = false;
      String currentPhrase = words[i];
      String currentSuffix = '';

      // remove "'s" suffix from the current word if present
      if (currentPhrase.endsWith("'s")) {
        currentSuffix = "'s";
        currentPhrase = currentPhrase.substring(0, currentPhrase.length - 2);
      }

      // check if the current word is part of a bolded phrase
      if ((boldedPhrases ?? []).contains(currentPhrase)) {
        found = true;
      }

      if (!found) {
        // check if the current word is the start of a multi-word bolded phrase
        for (int j = i + 1; j < words.length; j++) {
          currentPhrase += ' ${words[j]}';

          // remove "'s" suffix from the current phrase if present
          if (currentPhrase.endsWith("'s")) {
            currentSuffix = "'s";
            currentPhrase = currentPhrase.substring(0, currentPhrase.length - 2);
          }

          if ((boldedPhrases ?? []).contains(currentPhrase)) {
            i = j; // set i to the end of the bolded phrase
            found = true;
            break;
          }
        }
      }

      if (found) {
        spans.add(TextSpan(
          text: '$currentPhrase${currentSuffix.isNotBlank ? "" : " "}',
          style: TextStyle(fontWeight: FontWeight.bold).merge(styles(withBold: false)),
        ));
        if (currentSuffix.isNotEmpty) {
          spans.add(TextSpan(text: '$currentSuffix ', style: styles(withBold: true)));
        }
      } else {
        spans.add(TextSpan(text: '${words[i]} ', style: styles(withBold: true)));
      }
    }

    return TextSpan(children: spans);
  }

  static TextSpan buildTaggedTextSpan(
      String text, 
      List<TaggedMember> taggedMembers, 
      TextStyle style, bool isBlueBubble, 
      String searchNotifier, 
      bool hasFilter,
      {required Function(String value, String tag)? selectUserId
    }) {
    final List<TextSpan> spans = [];
    List<TaggedMember> taggedMembersList = List<TaggedMember>.from(taggedMembers);

    final List<String> searchFilter = hasFilter && searchNotifier.trim().isNotEmpty || isBlueBubble
      ? searchNotifier.toLowerCase().split(RegExp(r'\s+')).where((element) => element.length >= 2).toList()
        : [];

    // Use regex to extract words or tags with white spaces preserved 
    final regex = RegExp(r'(@\w+|\S+|\s+)');
    final matches = regex.allMatches(text);

    for (final match in matches) {
      final word = match.group(0);

      // Check if it's a tagged member
      final taggedMatch = taggedMembersList.firstWhere(
        (tag) => tag.tag == word,
        orElse: () => TaggedMember(userId: '', tag: ''),
      );

      final isTag = taggedMatch.tag.isNotEmpty;

      if (isTag) {
        spans.add(
          TextSpan(
            text: word,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: FontSize.large.fontSize,
              color: AppColors.mainAccent,
              overflow: TextOverflow.ellipsis,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                selectUserId?.call(
                    taggedMatch.tag, taggedMatch.userId);
              },
          ),
        );
        taggedMembersList.removeWhere((element) => element.tag == word);
      } else {
        final hightlightText = searchFilter.any(
          (term) => word!.toLowerCase().contains(term),
        );
        spans.add(
          TextSpan(
            text: word,
            style: hightlightText 
            ? style.copyWith(
                backgroundColor: AppColors.filterColor,
              ) 
            : style,
          ),
        );
      }
    }

    return TextSpan(children: spans);
  }
}

Widget textWithStroke(
    {required String text,
    required String fontFamily,
    fontWeight = FontWeight.bold,
    double fontSize = 20,
    double strokeWidth = 3,
    Color textColor = Colors.black,
    Color strokeColor = Colors.white,
    fontHeight}) {
  return Stack(
    children: <Widget>[
      Text(
        text,
        style: TextStyle(
            fontSize: fontSize,
            fontFamily: fontFamily,
            fontWeight: fontWeight,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = strokeWidth
              ..color = strokeColor,
            height: fontHeight),
      ),
      Text(text,
          style: TextStyle(
              fontFamily: fontFamily, fontSize: fontSize, color: textColor, height: fontHeight)),
    ],
  );
}

class EditableTextDisplay extends StatefulWidget {
  const EditableTextDisplay(
      {super.key,
      required this.text,
      this.textWidget,
      this.onDone,
      this.isEditable = true,
      this.rowAlign = MainAxisAlignment.center,
      this.columnAlign = CrossAxisAlignment.center,
      this.fontFamily = FontFamily.primary,
      this.textAlign = TextAlign.start,
      this.fontWeight = FontWeight.normal,
      this.fontSize = FontSize.normal,
      this.fontCase = FontCase.indifferent,
      this.fontColor = FontColor.primary,
      this.overflow = TextOverflow.fade,
      this.hintText = "",
      this.isDense = false,
      this.enableReturnIcon = false,
      this.maxLines,
      this.softWrap,
      this.maxLength,
      this.selectionControls,
      this.controller,
      this.border,
      this.hintStyle});
  final Function? onDone;
  final String text;
  final Widget? textWidget;
  final String hintText;
  final MainAxisAlignment rowAlign;
  final CrossAxisAlignment columnAlign;
  final TextAlign textAlign;
  final FontWeight? fontWeight;
  final FontFamily? fontFamily;
  final FontSize? fontSize;
  final bool isEditable;
  final FontCase? fontCase;
  final FontColor? fontColor;
  final TextOverflow? overflow;
  final int? maxLines;
  final bool? softWrap;
  final int? maxLength;
  final TextSelectionControls? selectionControls;
  final TextEditingController? controller;
  final InputBorder? border;
  final TextStyle? hintStyle;
  final bool isDense;
  final bool enableReturnIcon;

  @override
  State<EditableTextDisplay> createState() => _EditableTextDisplayState();
}

class _EditableTextDisplayState extends State<EditableTextDisplay> {
  late TextEditingController controller;

  late final GlobalKey _inputKey;
  int seriesCount = 0;
  String? punctuator;
  bool isEditing = false;

  @override
  void initState() {
    _inputKey = GlobalKey();
    if (widget.controller != null) {
      controller = widget.controller!;
    } else {
      controller = TextEditingController(text: widget.text);
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: widget.rowAlign,
      crossAxisAlignment: widget.columnAlign,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.isEditable) _toggleEditingIcon,
        Flexible(
            child: widget.isEditable == true
                ? AnimatedCrossFade(
                    duration: const Duration(milliseconds: 300),
                    firstChild: _inputField,
                    secondChild: widget.textWidget ?? _textDisplay,
                    crossFadeState:
                        isEditing ? CrossFadeState.showFirst : CrossFadeState.showSecond,
                  )
                : _inputField)
      ],
    );
  }

  Widget get _toggleEditingIcon => TappableIcon(
        isEditing ? Icons.done_rounded : Icons.edit,
        color: AppColors.mainAccent,
        onTap: () {
          setState(() {
            isEditing = !isEditing;
          });
          if (controller.text.trim().isNotEmpty || !isEditing) {
            if (!isEditing && widget.onDone != null) widget.onDone!(controller.text);
          }
        },
      );

  Widget get _textDisplay => TextDisplay(
        text: widget.text,
        fontWeight: widget.fontWeight,
        textAlign: widget.textAlign,
        fontSize: widget.fontSize,
        fontFamily: widget.fontFamily,
        fontColor: widget.fontColor,
        softWrap: widget.softWrap,
      );

  Widget get _inputField => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: LayoutBuilder(builder: (context, constraints) {
              return TextField(
                key: _inputKey,
                onChanged: (text) {
                  _cheackForPatternUpdate();
                  if (controller.text.trim().isNotEmpty || !isEditing) {
                    if (!isEditing && widget.onDone != null) widget.onDone!(controller.text);
                  }
                },
                textAlign: widget.textAlign,
                controller: controller,
                maxLines: widget.maxLines,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                    isDense: widget.isDense,
                    contentPadding: EdgeInsets.zero,
                    hintStyle: widget.hintStyle,
                    hintText: widget.hintText,
                    enabledBorder: widget.border,
                    focusedBorder: widget.border,
                    border: InputBorder.none),
                inputFormatters: widget.maxLength != null
                    ? [LengthLimitingTextInputFormatter(widget.maxLength!)]
                    : null,
                selectionControls: widget.selectionControls,
              );
            }),
          ),
          if (_getTextFieldHeight() > 25 && widget.enableReturnIcon)
            Align(
              alignment: Alignment.centerRight,
              child: TappableIcon(
                Icons.keyboard_return,
                size: Dimensions.MEDIUM_ICON_SIZE,
                color: AppColors.black,
                onTap: _onReturnTap,
              ),
            )
        ],
      );

  double _getTextFieldHeight() {
    final RenderBox? renderBox = _inputKey.currentContext?.findRenderObject() as RenderBox?;
    double height = renderBox?.size.height ?? 25.0;
    return height;
  }

  _cheackForPatternUpdate() {
    final content = controller.text;
    String lastText = (content.length > 6) ? content.substring(content.length - 6) : content;

    var start = String.fromCharCode(9312);
    var end = String.fromCharCode(9332);
    RegExp seriesRegex = RegExp(r'\n[./>#~-] [a-zA-Z0-9]');
    RegExp firstRegex = RegExp('\n\t\t\t[$start-$end] ');

    if (seriesCount == 1 && firstRegex.hasMatch(lastText)) {
      controller.value = TextEditingValue(
        text: '${content.substring(0, content.length - 5)}$punctuator ',
        selection: TextSelection.collapsed(offset: content.length - 3),
      );
      seriesCount = 0;
    }
    if (seriesCount == 0 && seriesRegex.hasMatch(lastText)) {
      RegExp punctuationRegex = RegExp(r'\n[./>#~-] ');
      punctuator = lastText[3];
      seriesCount++;
      String seriesStart = String.fromCharCode(9311 + seriesCount);
      var newtext = content.replaceAll(punctuationRegex, '\n\t\t\t$seriesStart ');
      controller.value = TextEditingValue(
        text: newtext,
        selection: TextSelection.collapsed(offset: newtext.length),
      );
    }
  }

  _onReturnTap() {
    var content = controller.text;
    if (seriesCount > 0) {
      String lastText = content.substring(content.length - 6);
      var start = String.fromCharCode(9312);
      var end = String.fromCharCode(9332);
      RegExp seriesEndRegex = RegExp('\n\t\t\t[$start-$end] ');
      if (seriesEndRegex.hasMatch(lastText)) {
        controller.value = TextEditingValue(
          text: content.substring(0, content.length - 5),
          selection: TextSelection.collapsed(offset: content.length - 5),
        );
        seriesCount = 0;
        return;
      }
      seriesCount++;
      String seriesStart = String.fromCharCode(9311 + seriesCount);
      controller.value = TextEditingValue(
        text: '$content\n\t\t\t$seriesStart ',
        selection: TextSelection.collapsed(offset: content.length + 6),
      );
    } else {
      controller.value = TextEditingValue(
        text: '$content\n',
        selection: TextSelection.collapsed(offset: content.length + 1),
      );
    }
  }
}