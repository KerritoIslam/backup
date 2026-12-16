import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/signup_model.dart';
import 'package:mura/screens/sign_up/pages/additional_info/widgets/drop_down_years_button.dart';
import 'package:mura/widgets/input_fields/auto_complete_text_field.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class DynamicTextFields extends StatefulWidget {
  const DynamicTextFields(
      {super.key,
      required this.scrollController,
      required this.maxTextFieldsLength,
      required this.onChanged,
      required this.onTap,
      this.onChangedYear,
      this.hintText,
      this.isMaster = false,
      this.additionalHint = "",
      this.multIndex = -1,
      this.hintList,
      this.increaseVisibility = false,
      this.validation,
      this.isEnabled = true,
      this.isFellowShip = false,
      this.dropDownButtonEnabled = true,
      this.buildGridView = false});
  final int multIndex;
  final bool isMaster;
  final bool increaseVisibility;
  final bool isFellowShip;
  final ScrollController scrollController;
  final String? hintText;
  final String additionalHint;
  final List<String>? hintList;
  final int maxTextFieldsLength;
  final bool isEnabled;
  final bool dropDownButtonEnabled;
  final bool buildGridView;
  final Function(List<TextEditingController>, int index) onChanged;
  final Function(int index, int value)? onChangedYear;
  final Function(int index) onTap;
  final Function(String?)? validation;

  @override
  State<DynamicTextFields> createState() => _DynamicTextFieldsState();
}

class _DynamicTextFieldsState extends State<DynamicTextFields> {
  late final List<TextEditingController> _textControllers = List.generate(
      widget.maxTextFieldsLength, (index) => TextEditingController());
  late final List<FocusNode> _focusNodes =
      List.generate(widget.maxTextFieldsLength, (index) => FocusNode());
  int _visibleTextFields = 1;
  int expertiseIndex = 0;
  late SignupModel signupModel;
  Timer? timer;
  bool mostCommon = false;
  late List<bool> isFocusedList =
      List.generate(widget.maxTextFieldsLength, (index) => false);

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < _focusNodes.length; i++) {
      _focusNodes[i].addListener(() {
        setState(() {
          isFocusedList[i] = _focusNodes[i].hasFocus;
        });
        if (!_focusNodes[i].hasFocus) {
          setState(() {
            mostCommon = false;
          });
        }
      });
    }
    if (widget.hintList != null) {
      timer = Timer.periodic(
        const Duration(milliseconds: 1500),
        (timer) {
          setState(() {
            expertiseIndex = Random().nextInt(widget.hintList!.length);
          });
        },
      );
    }
  }

  @override
  void dispose() {
    super.dispose();
    timer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    signupModel = SignupModel.of(context);
    signupModel.visibleTextFieldsLength =
        _visibleTextFields; // Make this accessible

    return widget.buildGridView == true
        ? GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                mainAxisExtent: Dimensions.SMALL_SPACE + 34,
                crossAxisCount: 2,
                crossAxisSpacing: Dimensions.SLIM_MARGIN),
            controller: widget.scrollController,
            shrinkWrap: true,
            itemCount: _visibleTextFields,
            itemBuilder: (context, index) {
              return _textFields(index);
            },
          )
        : ListView.builder(
            controller: widget.scrollController,
            shrinkWrap: true,
            itemCount: _visibleTextFields,
            itemBuilder: (context, index) {
              return _textFields(index);
            });
  }

  Widget _textFields(int index) {
    bool isError = (!widget.buildGridView &&
        signupModel.inputIndex == ((index + 1) * widget.multIndex) &&
        signupModel.validationError.isNotEmpty);
    return Column(
      children: [
        Space(
          spacing: Spacing.small,
        ),
        Row(
          children: [
            Expanded(
              flex: 4,
              child: SizedBox(
                height: 34,
                child: widget.buildGridView && widget.hintList != null
                    ? AutocompleteTextField<String>(
                        focusNode: _focusNodes[index],
                        enabled: widget.isEnabled,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        style: TextStyle(
                          fontSize: FontSize.normal.fontSize,
                          color: FontColor.black.color,
                        ),
                        controller: _textControllers[index],
                        onTap: () {
                          _textControllers[index].text += " ";
                          _textControllers[index].text =
                              _textControllers[index].text.trim();
                          if (widget.hintText != AppLanguage.areaOfSpecialty) {
                            for (var controller in _textControllers) {
                              String currentText = controller.text;
                              if (!currentText
                                  .startsWith("${widget.hintText} ")) {
                                controller.value = TextEditingValue(
                                  text: "${widget.hintText!} ",
                                  selection: TextSelection.collapsed(
                                      offset: widget.hintText!.length + 1),
                                );
                              }
                            }
                          }
                          widget.onTap(index + 1);
                        },
                        onChanged: (text) {
                          signupModel.validationError = "";
                          if (text.isNotEmpty &&
                              index == _visibleTextFields - 1 &&
                              _visibleTextFields < widget.maxTextFieldsLength) {
                            setState(() {
                              _visibleTextFields++;
                            });
                          } else if (text.isEmpty && _visibleTextFields > 1) {
                            setState(() {
                              _visibleTextFields--;
                              // No need to explicitly remove controller, ListView/GridView rebuilds
                            });
                          }
                          // Pass the updated list of controllers and the current index back
                          widget.onChanged(_textControllers, index);
                        },
                        validator: (value) => widget.validation != null
                            ? widget.validation!(value)
                            : null,
                        decoration: _inputDecoration(isError, index),
                        suggestionsCallback: (value) async {
                          return _filterHints(value);
                        },
                        itemBuilder: (context, item) {
                          return _buildSuggestionItem(item);
                        },
                        onSelected: (value) {
                          if (_textControllers[index].text.isEmpty) {
                            setState(() {
                              _visibleTextFields++;
                            });
                          }
                          setState(() {
                            mostCommon = false;
                          });
                          _textControllers[index].text = value;
                          widget.onChanged(_textControllers, index);
                        },
                        emptyBuilder: (context) {
                          return SizedBox.shrink();
                        },
                      )
                    : Stack(
                        children: [
                          TextFormField(
                            focusNode: _focusNodes[index],
                            enabled: widget.isEnabled,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            style: TextStyle(
                              fontSize: FontSize.normal.fontSize,
                              color: !isFocusedList[index] &&
                                      _textControllers[index].text.trim() ==
                                          widget.hintText
                                  ? FontColor.hintText.color
                                  : FontColor.black.color,
                            ),
                            controller: _textControllers[index],
                            onTap: () {
                              _handleHintPrefix();
                              widget.onTap(index + 1);
                            },
                            onChanged: (text) {
                              String prefix = "${widget.hintText} ";

                              if (text.length < prefix.length ||
                                  !text.startsWith(prefix)) {
                                // Restore prefix if user tries to delete it
                                _textControllers[index].value =
                                    TextEditingValue(
                                  text: prefix,
                                  selection: TextSelection.collapsed(
                                      offset: prefix.length),
                                );
                                return;
                              }

                              // Normal flow
                              signupModel.validationError = "";
                              if (text.isNotEmpty &&
                                  index == _visibleTextFields - 1 &&
                                  _visibleTextFields <
                                      widget.maxTextFieldsLength) {
                                setState(() {
                                  _visibleTextFields++;
                                });
                              } else if (text == prefix &&
                                  _visibleTextFields > 1) {
                                setState(() {
                                  _visibleTextFields--;
                                });
                              }

                              widget.onChanged(_textControllers, index);
                            },
                            validator: (value) => widget.validation != null
                                ? widget.validation!(value)
                                : null,
                            decoration: _inputDecoration(isError, index),
                          ),
                          if (_textControllers[index].text.isEmpty)
                            _buildAdditionalHint(index),
                        ],
                      ),
              ),
            ),
            if (widget.dropDownButtonEnabled) ...[
              Space(
                customWidth: Dimensions.SLIM_MARGIN,
              ),
              Expanded(
                  child: widget.isEnabled
                      ? DropDownYearsButton(
                          onTap: () => widget.onTap(index),
                          onYearChanged: (int value) {
                            widget.onChangedYear!(index, value);
                          },
                        )
                      : SizedBox(
                          height: 34,
                          child: TextFormField(
                            enabled: false,
                            decoration: InputDecoration(
                              fillColor: AppColors.glassColor,
                              filled: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                    Dimensions.CARD_ROUNDING),
                              ),
                            ),
                          ),
                        ))
            ],
          ],
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(bool isError, int index) {
    return InputDecoration(
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
        borderSide: BorderSide(
          color: isError ? AppColors.red : AppColors.mainAccent,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
        borderSide: BorderSide(
          color: isError ? AppColors.red : AppColors.white,
        ),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
        borderSide: BorderSide(
          color: isError ? AppColors.red : AppColors.white,
        ),
      ),
      filled: true,
      fillColor: widget.isEnabled ? AppColors.textField : AppColors.glassColor,
      hintText: widget.isEnabled == false ||
              _textControllers[index].text.isNotEmpty ||
              _focusNodes[index].hasFocus
          ? null
          : widget.hintList == null
              ? widget.hintText
              : widget.hintList![expertiseIndex],
      hintStyle: TextStyle(
        fontSize: FontSize.normal.fontSize,
        color: FontColor.hintText.color,
      ),
      errorStyle: TextStyle(
        fontSize: FontSize.smaller.fontSize,
      ),
      contentPadding: EdgeInsets.only(left: Dimensions.NORMAL_MARGIN),
    );
  }

  Widget _buildAdditionalHint(int index) {
    final shouldShowHint =
        _textControllers[index].text.isEmpty && !isFocusedList[index];

    if (!shouldShowHint) return SizedBox.shrink();

    return Positioned(
      top: 6.5,
      left: widget.isFellowShip
          ? 105
          : widget.isMaster
              ? 92
              : 100,
      right: 0,
      child: IgnorePointer(
        child: Text(
          widget.additionalHint,
          style: TextStyle(
            fontSize: FontSize.normal.fontSize,
            color: FontColor.hintText.color,
          ),
        ),
      ),
    );
  }

  void _handleHintPrefix() {
    if (widget.hintText != AppLanguage.areaOfSpecialty) {
      for (var controller in _textControllers) {
        String prefix = "${widget.hintText} ";
        String currentText = controller.text;
        if (!currentText.startsWith(prefix)) {
          controller.value = TextEditingValue(
            text: prefix,
            selection: TextSelection.collapsed(offset: prefix.length),
          );
        }
      }
    }
  }

  List<String> _filterHints(String value) {
    if (_textControllers.isNotEmpty &&
        _textControllers.first.text.trim().isEmpty) {
      if (mostCommon) {
        return widget.hintList!;
      }
      setState(() {
        mostCommon = false;
      });
      return widget.hintList!.take(5).toList();
    }
    final filteredHints = widget.hintList!
        .where((hint) => hint.toLowerCase().contains(value.toLowerCase()))
        .toList();
    if (!mostCommon) {
      return filteredHints.take(5).toList();
    }
    return filteredHints;
  }

  Widget _buildSuggestionItem(String item) {
    final filteredHints = widget.hintList!
        .where((hint) => hint
            .toLowerCase()
            .contains(_textControllers.first.text.toLowerCase()))
        .toList()
        .take(5);
    return (!mostCommon &&
            filteredHints.isNotEmpty &&
            item == filteredHints.last &&
            filteredHints.length == 5)
        ? Column(
            children: [
              SizedBox(
                height: 38,
                child: ListTile(
                  title: Text(
                    item,
                    style: TextStyle(fontSize: Dimensions.SMALL_FONT),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    mostCommon = true;
                  });
                  _textControllers.first.text += " ";
                  _textControllers.first.text =
                      _textControllers.first.text.trim();
                },
                child: Text(
                  AppLanguage.commonEntries,
                  style: TextStyle(fontSize: Dimensions.XSMALL_FONT),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          )
        : SizedBox(
            height: 38,
            child: ListTile(
              title: Text(
                item,
                style: TextStyle(fontSize: Dimensions.SMALL_FONT),
              ),
            ),
          );
  }
}
