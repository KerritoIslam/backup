import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/space.dart';

import '../../../../../extensions/text_styling.dart';
import '../../../../../miscellaneous/constants/app_constants.dart';
import '../social_card/social_card_object.dart';

class LinkEditRow extends StatefulWidget {
  const LinkEditRow({
    super.key,
    required this.socialCardObjects,
    required this.index,
    required this.rowHeight,
    required this.onChanged,
    required this.hasError,
    required this.onErrorChanged,
    this.showButton = true
  });

  final List<SocialCardObject> socialCardObjects;
  final int index;
  final double rowHeight;
  final Function(String) onChanged;
  final bool hasError;
  final Function(bool) onErrorChanged;
  final bool showButton;

  @override
  State<LinkEditRow> createState() => _LinkEditRowState();
}

class _LinkEditRowState extends State<LinkEditRow> {
  final List<TextEditingController> _controllers = [];
  List<String> blacklistedWebsites = [
    'www.onlyfans.com',
    'www.pornhub.com',
    'www.xvideos.com',
    'www.bellesa.com',
    'www.xnxx.com',
    'www.xhamster.com',
    "www.reddit.com",
    "www.snapchat.com",
  ];
  List<TextInputFormatter> formatters = [];
  bool disabled = true;
  bool _hasErrors = false;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    _hasErrors = widget.hasError;
    for (var e in widget.socialCardObjects) {
      _controllers.add(TextEditingController(text: e.link));
    }
    if (widget.socialCardObjects[widget.index].link != "") {
      disabled = false;
    }
    if (_controllers[widget.index].text ==
        widget.socialCardObjects[widget.index].hintText) {
      _controllers[widget.index].clear();
      widget.socialCardObjects[widget.index].link = "";

      disabled = true;
    }
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) {
        setState(() {
          disabled = false;
          if (_controllers[widget.index].text ==
              widget.socialCardObjects[widget.index].hintText) {
            _controllers[widget.index].clear();
            widget.socialCardObjects[widget.index].link = "";
            disabled = true;
          }
        });
      }
    });
    super.initState();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.index != 0) {
      formatters.add(PrefixInputFormatter(
        prefix: widget.socialCardObjects[widget.index].hintText!,
      ));
    }
    return Padding(
        padding: EdgeInsets.symmetric(vertical: Dimensions.SLIM_MARGIN),
        child: Row(
          children: [
            if(widget.showButton)
              Expanded(
                  child: Opacity(
                opacity: disabled ? AppConstants.disabledOpacity : 1.0,
                child: Container(
                    height: widget.rowHeight,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(
                          Radius.circular(Dimensions.SMALL_CARD_ROUNDING)),
                      gradient: widget.socialCardObjects[widget.index].gradient
                          ? LinearGradient(colors: [
                              widget
                                  .socialCardObjects[widget.index].gradientStart!,
                              widget.socialCardObjects[widget.index].gradientEnd!
                            ])
                          : null,
                      color: widget.socialCardObjects[widget.index].color,
                    ),
                    child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          widget.socialCardObjects[widget.index].fullText,
                          style: TextStyle(
                              color: widget
                                  .socialCardObjects[widget.index].textColor,
                              fontWeight: FontWeight.bold),
                        ))),
              )),
              Space(),
            Expanded(
                flex: 3,
                child: Container(
                    height: widget.rowHeight,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(
                          Radius.circular(Dimensions.SMALL_CARD_ROUNDING)),
                      border: Border.all(
                          width: AppConstants.thickWhiteBorderWidth,
                          color: _hasErrors && widget.index == 0
                              ? AppColors.red
                              : AppColors.white),
                    ),
                    child: TextFormField(
                        focusNode: _focusNode,
                        style: TextStyle(
                            color: AppColors.deepBlue,
                            fontWeight:
                                FontWeightExtension.dialogInputValueFontWeight),
                        inputFormatters: formatters,
                        onChanged: (String text) {
                          widget.onChanged(text);

                          if (_controllers[widget.index].text ==
                              widget.socialCardObjects[widget.index].hintText) {
                            widget.socialCardObjects[widget.index].link = "";
                            setState(() {
                              disabled = true;
                            });
                          }
                          if (widget.index == 0) {
                            if (text.contains('tiny.cc') ||
                                text.contains('linktr.ee') ||
                                text.contains('bit.ly') ||
                                blacklistedWebsites.contains(text)) {
                              setState(() {
                                _hasErrors = true;
                              });

                              widget.onErrorChanged(true);
                            } else {
                              setState(() {
                                _hasErrors = false;
                              });
                              widget.onErrorChanged(
                                  false); // Notify the parent widget about the error
                            }

                            widget.onChanged(text);
                          }
                        },
                        onTap: () {
                          setState(() {
                            disabled = false;
                          });
                          if (widget.index != 0) {
                            if (widget.socialCardObjects[widget.index].link ==
                                    "" ||
                                _controllers[widget.index].text == "") {
                              setState(() {
                                _controllers[widget.index].text = widget
                                    .socialCardObjects[widget.index].hintText!;
                              });
                            }
                          }
                        },
                        controller: _controllers.length > widget.index
                            ? _controllers[widget.index]
                            : null,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText:
                              widget.socialCardObjects[widget.index].hintText,
                          hintStyle: TextStyle(color: AppColors.white),
                          contentPadding: EdgeInsets.only(bottom: 10, left: 10),
                        ))))
          ],
        ));
  }
}

class PrefixInputFormatter extends TextInputFormatter {
  final String prefix;

  PrefixInputFormatter({required this.prefix});

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.length < prefix.length) {
      return TextEditingValue(
        text: prefix,
        selection: TextSelection.collapsed(offset: prefix.length),
      );
    } else if (!newValue.text.startsWith(prefix)) {
      return oldValue;
    }
    return newValue;
  }
}
