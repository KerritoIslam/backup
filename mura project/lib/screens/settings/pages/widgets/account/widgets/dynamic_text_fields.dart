import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/screens/sign_up/pages/additional_info/widgets/drop_down_years_button.dart';
import 'package:mura/widgets/input_fields/auto_complete_text_field.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class DynamicTextFieldsProfile extends StatefulWidget {
  const DynamicTextFieldsProfile(
      {super.key,
      required this.scrollController,
      required this.maxTextFieldsLength,
      required this.onChanged,
      required this.onTap,
      this.isAreaOfSpecialty = false,
      this.onChangedYear,
      this.hintText,
      this.isMaster = false,
      this.additionalHint = "",
      this.multIndex = -1,
      this.title,
      this.hintList,
      this.increaseVisibility = false,
      this.validation,
      this.isEnabled = true,
      this.isFellowShip = false,
      this.dropDownButtonEnabled = true,
      this.buildGridView = false,
      required this.degrees});
  final Widget? title;
  final List<dynamic> degrees;
  final int multIndex;
  final bool isMaster;
  final bool increaseVisibility;
  final bool isFellowShip;
  final bool isAreaOfSpecialty;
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
  State<DynamicTextFieldsProfile> createState() => _DynamicTextFieldsState();
}

class _DynamicTextFieldsState extends State<DynamicTextFieldsProfile> {
  late final List<TextEditingController> _textControllers = List.generate(
      widget.maxTextFieldsLength, (index) => TextEditingController());
  late final List<FocusNode> _focusNodes =
      List.generate(widget.maxTextFieldsLength, (index) => FocusNode());
  late final List<int> _selectedYears =
      List.generate(widget.maxTextFieldsLength, (index) => DateTime.now().year);
  late int _visibleTextFields;
  int expertiseIndex = 0;
  Timer? timer;
  bool mostCommon = false;
  late List<bool> isFocusedList =
      List.generate(widget.maxTextFieldsLength, (index) => false);
  late final List<bool> _isCliked =
      List.generate(widget.maxTextFieldsLength, (index) => false);
  late final List<bool> _isReadOnly =
      List.generate(widget.maxTextFieldsLength, (index) => true);
  late final List<bool> _isVerify =
      List.generate(widget.maxTextFieldsLength, (index) => false);
  late final List<bool> _isDelete =
      List.generate(widget.maxTextFieldsLength, (index) => false);

  @override
  void initState() {
    super.initState();
    _visibleTextFields = widget.degrees.length + 1;
    for (var i = 0; i < widget.degrees.length; i++) {
      _textControllers[i].text = widget.isAreaOfSpecialty
          ? widget.degrees[i]
          : widget.degrees[i].fullText;
      if (!widget.isAreaOfSpecialty) {
        _selectedYears[i] = widget.degrees[i].year;
      }
    }
    for (int i = 0; i < _focusNodes.length; i++) {
      _focusNodes[i].addListener(() {
        setState(() {
          isFocusedList[i] = _focusNodes[i].hasFocus;
        });
        if (!_focusNodes[i].hasFocus) {
          // Correctly reference the overlay controller for the current index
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
    return widget.buildGridView == true
        ? GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                mainAxisExtent: Dimensions.SMALL_SPACE + 34,
                crossAxisCount: 2,
                crossAxisSpacing: Dimensions.SLIM_MARGIN),
            controller: widget.scrollController,
            shrinkWrap: true,
            itemCount: widget.title != null
                ? _visibleTextFields + 1
                : _visibleTextFields,
            itemBuilder: (context, index) {
              if (widget.title != null && index == 0) {
                return Padding(
                  padding: EdgeInsets.only(top: Dimensions.SMALL_SPACE),
                  child: widget.title!,
                );
              }
              return _textFields(widget.title != null ? index - 1 : index);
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
    return Stack(
      children: [
        if (_isVerify[index] || _isDelete[index])
          Stack(
            children: [
              Container(
                margin: EdgeInsets.only(top: 6),
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.red,
                  borderRadius: BorderRadius.all(
                    Radius.circular(Dimensions.CARD_ROUNDING),
                  ),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 34,
                    width: _isDelete[index] ? 60 : 34,
                  ),
                  Expanded(
                    child: Stack(
                      children: [
                        Container(
                          height: 22,
                          margin: EdgeInsets.only(top: 12, bottom: 2, right: 5),
                          decoration: BoxDecoration(
                            color: AppColors.transparent,
                            borderRadius: BorderRadius.all(
                              Radius.circular(Dimensions.CARD_ROUNDING),
                            ),
                            boxShadow: [
                              BoxShadow(
                                  color: AppColors.black.withOpacity(0.5),
                                  blurRadius: 2,
                                  spreadRadius: 5,
                                  offset: Offset(-2, 0)),
                            ],
                          ),
                        ),
                        Container(
                          height: 34,
                          margin: EdgeInsets.only(top: 6),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.all(
                              Radius.circular(Dimensions.CARD_ROUNDING),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isVerify[index])
              SizedBox(
                height: 34,
                width: 34,
                child: Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _isDelete[index] = true;
                          _isVerify[index] = false;
                          if (_isDelete[index]) {
                            timer?.cancel();
                            timer = Timer(Duration(seconds: 2), () {
                              if (mounted && _isDelete[index]) {
                                setState(() {
                                  _isDelete[index] = false;
                                });
                              }
                            });
                          }
                        });
                      },
                      child: Icon(
                        Icons.delete,
                        color: AppColors.white,
                      )),
                ),
              ),
            if (_isDelete[index])
              GestureDetector(
                  onTap: () {
                    setState(() {
                      _isVerify[index] = false;
                      _isDelete[index] = false;
                    });
                    // implement delete logic here
                  },
                  child: Padding(
                    padding: EdgeInsets.only(right: 4.0, left: 4, top: 4),
                    child: Text(
                      AppLanguage.confirmDelete,
                      style: TextStyle(
                          color: AppColors.white, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  )),
            Expanded(
              child: Column(
                children: [
                  Space(
                    spacing: Spacing.small,
                  ),
                  Stack(
                    children: [
                      Opacity(
                        opacity:
                            _isVerify[index] ? AppConstants.disabledOpacity : 1,
                        child: Row(
                          children: [
                            Expanded(
                              flex: _focusNodes[index].hasFocus &&
                                      !_isReadOnly[index]
                                  ? 1
                                  : 4,
                              child: SizedBox(
                                height: 34,
                                child: widget.buildGridView &&
                                        widget.hintList != null
                                    ? AutocompleteTextField<String>(
                                        direction: VerticalDirection.up,
                                        focusNode: _focusNodes[index],
                                        enabled: widget.isEnabled,
                                        autovalidateMode:
                                            AutovalidateMode.onUserInteraction,
                                        style: TextStyle(
                                          fontSize: FontSize.normal.fontSize,
                                          color: FontColor.black.color,
                                        ),
                                        controller: _textControllers[index],
                                        onTap: () {
                                          _textControllers[index].text += " ";
                                          _textControllers[index].text =
                                              _textControllers[index]
                                                  .text
                                                  .trim();
                                          if (widget.hintText !=
                                              AppLanguage.areaOfSpecialty) {
                                            for (var controller
                                                in _textControllers) {
                                              String currentText =
                                                  controller.text;
                                              if (!currentText.startsWith(
                                                  "${widget.hintText} ")) {
                                                controller.value =
                                                    TextEditingValue(
                                                  text: "${widget.hintText!} ",
                                                  selection:
                                                      TextSelection.collapsed(
                                                          offset: widget
                                                                  .hintText!
                                                                  .length +
                                                              1),
                                                );
                                              }
                                            }
                                          }
                                          widget.onTap(index + 1);
                                        },
                                        onChanged: (text) {
                                          if (text.isNotEmpty &&
                                              index == _visibleTextFields - 1 &&
                                              _visibleTextFields <
                                                  widget.maxTextFieldsLength) {
                                            setState(() {
                                              _visibleTextFields++;
                                              if (widget.increaseVisibility) {
                                                _visibleTextFields;
                                              }
                                            });
                                          } else if (text.isEmpty &&
                                              _visibleTextFields > 1) {
                                            setState(() {
                                              _visibleTextFields--;
                                              if (widget.increaseVisibility) {
                                                _visibleTextFields;
                                              }
                                            });
                                          }
                                          if (widget.hintText !=
                                              AppLanguage.areaOfSpecialty) {
                                            for (var controller
                                                in _textControllers) {
                                              String currentText =
                                                  controller.text;
                                              if (!currentText.startsWith(
                                                  "${widget.hintText} ")) {
                                                controller.value =
                                                    TextEditingValue(
                                                  text: "${widget.hintText!} ",
                                                  selection:
                                                      TextSelection.collapsed(
                                                          offset: widget
                                                                  .hintText!
                                                                  .length +
                                                              1),
                                                );
                                              }
                                            }
                                          }
                                          widget.onChanged(
                                              _textControllers, index + 1);
                                        },
                                        validator: (value) =>
                                            widget.validation != null
                                                ? widget.validation!(value)
                                                : null,
                                        decoration: InputDecoration(
                                            focusedBorder: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(
                                                    Dimensions.CARD_ROUNDING),
                                                borderSide: BorderSide(
                                                    color:
                                                        AppColors.mainAccent)),
                                            enabledBorder: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(
                                                    Dimensions.CARD_ROUNDING),
                                                borderSide: BorderSide(
                                                    color: AppColors.white)),
                                            border: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(
                                                    Dimensions.CARD_ROUNDING),
                                                borderSide: BorderSide(
                                                    color: AppColors.white)),
                                            filled: true,
                                            fillColor: widget.isEnabled
                                                ? AppColors.textField
                                                : AppColors.glassColor,
                                            hintText: widget.isEnabled == false
                                                ? null
                                                : widget.hintList == null
                                                    ? widget.hintText
                                                    : widget.hintList![
                                                        expertiseIndex],
                                            hintStyle: TextStyle(
                                                fontSize:
                                                    FontSize.normal.fontSize,
                                                color: FontColor.hintText.color),
                                            errorStyle: TextStyle(
                                              fontSize: FontSize.small.fontSize,
                                            ),
                                            contentPadding: EdgeInsets.only(left: Dimensions.NORMAL_MARGIN)),
                                        suggestionsCallback: (value) async {
                                          if (_textControllers[index]
                                              .text
                                              .trim()
                                              .isEmpty) {
                                                 if (!mostCommon) {
                                            return widget.hintList!
                                                .take(5)
                                                .toList();
                                          }
                                            return widget.hintList!.take(5).toList();
                                          }
                                          final filteredHints = widget.hintList!
                                              .where((hint) => hint
                                                  .toLowerCase()
                                                  .contains(value))
                                              .toList();
                                          if (!mostCommon) {
                                            return filteredHints
                                                .take(5)
                                                .toList();
                                          }
                                          return filteredHints;
                                        },
                                        itemBuilder: (context, item) {
                                          final filteredHints = widget.hintList!
                                              .where((hint) => hint
                                                  .toLowerCase()
                                                  .contains(
                                                      _textControllers[index]
                                                          .text))
                                              .toList()
                                              .take(5);
                                          return (!mostCommon &&
                                                  filteredHints.isNotEmpty &&
                                                  item == filteredHints.last &&
                                                  filteredHints.length == 5)
                                              ? Column(
                                                  children: [
                                                    GestureDetector(
                                                      onTap: () {
                                                        setState(() {
                                                          mostCommon = true;
                                                        });
                                                        _textControllers[index]
                                                            .text += " ";
                                                        _textControllers[index]
                                                                .text =
                                                            _textControllers[
                                                                    index]
                                                                .text
                                                                .trim();
                                                      },
                                                      child: Text(
                                                        AppLanguage
                                                            .commonEntries,
                                                        style: TextStyle(
                                                            fontSize: Dimensions
                                                                .XSMALL_FONT),
                                                        textAlign:
                                                            TextAlign.center,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      height: 38,
                                                      child: ListTile(
                                                        title: Text(
                                                          item,
                                                          style: TextStyle(
                                                              fontSize: Dimensions
                                                                  .SMALL_FONT),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                )
                                              : SizedBox(
                                                  height: 38,
                                                  child: ListTile(
                                                    title: Text(
                                                      item,
                                                      style: TextStyle(
                                                          fontSize: Dimensions
                                                              .SMALL_FONT),
                                                    ),
                                                  ),
                                                );
                                        },
                                        onSelected: (value) {
                                          if (_textControllers[index]
                                              .text
                                              .isEmpty) {
                                            setState(() {
                                              _visibleTextFields++;
                                              if (widget.increaseVisibility) {
                                                _visibleTextFields;
                                              }
                                            });
                                          }
                                          setState(() {
                                            mostCommon = false;
                                          });
                                          _textControllers[index].text = value;
                                          widget.onChanged(
                                              _textControllers, index + 1);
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
                                            onFieldSubmitted: (value) {
                                              setState(() {
                                                _isReadOnly[index] = true;
                                              });
                                            },
                                            readOnly: _isReadOnly[index] &&
                                                _textControllers[index]
                                                    .text
                                                    .replaceFirst(
                                                        widget.hintText ?? "",
                                                        "")
                                                    .trim()
                                                    .isNotEmpty && _isCliked[index],
                                            autovalidateMode: AutovalidateMode
                                                .onUserInteraction,
                                            style: TextStyle(
                                              fontSize:
                                                  FontSize.normal.fontSize,
                                              color: !isFocusedList[index] &&
                                                      _textControllers[index]
                                                              .text
                                                              .trim() ==
                                                          widget.hintText
                                                  ? FontColor.hintText.color
                                                  : FontColor.black.color,
                                            ),
                                            controller: _textControllers[index],
                                            onTap: () {
                                              setState(() {
                                                if (_isReadOnly[index] &&
                                                    _textControllers[index]
                                                        .text
                                                        .replaceFirst(
                                                            widget.hintText ??
                                                                "",
                                                            "")
                                                        .trim()
                                                        .isNotEmpty &&
                                                    !_isDelete[index] &&
                                                    !_isVerify[index]) {
                                                  _isCliked[index] =
                                                      !_isCliked[index];
                                                }
                                              });
                                              if (_isCliked[index]) {
                                                timer?.cancel();
                                                timer = Timer(
                                                    Duration(seconds: 4), () {
                                                  if (mounted) {
                                                    setState(() {
                                                      _isCliked[index] = false;
                                                    });
                                                  }
                                                });
                                              }
                                              if (widget.hintText !=
                                                  AppLanguage.areaOfSpecialty) {
                                                for (var controller
                                                    in _textControllers) {
                                                  String currentText =
                                                      controller.text;
                                                  if (!currentText.startsWith(
                                                      "${widget.hintText} ")) {
                                                    controller.value =
                                                        TextEditingValue(
                                                      text:
                                                          "${widget.hintText!} ",
                                                      selection: TextSelection
                                                          .collapsed(
                                                              offset: widget
                                                                      .hintText!
                                                                      .length +
                                                                  1),
                                                    );
                                                  }
                                                }
                                              }
                                              widget.onTap(index + 1);
                                            },
                                            onChanged: (text) {
                                              if (text.isNotEmpty &&
                                                  index ==
                                                      _visibleTextFields - 1 &&
                                                  _visibleTextFields <
                                                      widget
                                                          .maxTextFieldsLength) {
                                                setState(() {
                                                  _visibleTextFields++;
                                                  if (widget
                                                      .increaseVisibility) {
                                                    _visibleTextFields;
                                                  }
                                                });
                                              } else if (text.isEmpty &&
                                                  _visibleTextFields > 1) {
                                                setState(() {
                                                  _visibleTextFields--;
                                                  if (widget
                                                      .increaseVisibility) {
                                                    _visibleTextFields;
                                                  }
                                                });
                                              }
                                              if (widget.hintText !=
                                                  AppLanguage.areaOfSpecialty) {
                                                for (var controller
                                                    in _textControllers) {
                                                  String currentText =
                                                      controller.text;
                                                  if (!currentText.startsWith(
                                                      "${widget.hintText} ")) {
                                                    controller.value =
                                                        TextEditingValue(
                                                      text:
                                                          "${widget.hintText!} ",
                                                      selection: TextSelection
                                                          .collapsed(
                                                              offset: widget
                                                                      .hintText!
                                                                      .length +
                                                                  1),
                                                    );
                                                  }
                                                }
                                              }
                                              widget.onChanged(
                                                  _textControllers, index + 1);
                                            },
                                            validator: (value) =>
                                                widget.validation != null
                                                    ? widget.validation!(value)
                                                    : null,
                                            decoration: InputDecoration(
                                                focusedBorder: _isReadOnly[index] &&
                                                        _textControllers[index]
                                                            .text
                                                            .replaceFirst(
                                                                widget.hintText ??
                                                                    "",
                                                                "")
                                                            .trim()
                                                            .isNotEmpty
                                                    ? OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(
                                                            Dimensions
                                                                .CARD_ROUNDING),
                                                        borderSide: BorderSide(
                                                            color: AppColors
                                                                .white))
                                                    : null,
                                                enabledBorder: OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            Dimensions
                                                                .CARD_ROUNDING),
                                                    borderSide: BorderSide(
                                                        color: AppColors.white)),
                                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING), borderSide: BorderSide(color: AppColors.white)),
                                                filled: true,
                                                fillColor: widget.isEnabled ? AppColors.textField : AppColors.glassColor,
                                                hintText: widget.isEnabled == false
                                                    ? null
                                                    : widget.hintList == null
                                                        ? widget.hintText
                                                        : widget.hintList![expertiseIndex],
                                                hintStyle: TextStyle(fontSize: FontSize.normal.fontSize, color: FontColor.hintText.color),
                                                errorStyle: TextStyle(
                                                  fontSize:
                                                      FontSize.small.fontSize,
                                                ),
                                                contentPadding: EdgeInsets.only(left: Dimensions.NORMAL_MARGIN)),
                                          ),
                                          // Additional hint text with reduced opacity
                                          if (isFocusedList[index] &&
                                              _textControllers[index]
                                                      .text
                                                      .trim() ==
                                                  widget.hintText)
                                            Positioned(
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
                                                      fontSize: FontSize
                                                          .normal.fontSize,
                                                      color: FontColor
                                                          .hintText.color),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                              ),
                            ),
                            if (widget.dropDownButtonEnabled &&
                                !_isDelete[index] &&
                                !_isVerify[index] &&
                                (!_focusNodes[index].hasFocus ||
                                    _isReadOnly[index])) ...[
                              Space(
                                customWidth: Dimensions.SLIM_MARGIN,
                              ),
                              Expanded(
                                  child: widget.isEnabled
                                      ? DropDownYearsButton(
                                          initialYear: _selectedYears[index],
                                          onTap: () => widget.onTap(index),
                                          onYearChanged: (int value) {
                                            widget.onChangedYear!(index, value);
                                            _selectedYears[index] = value;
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
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        Dimensions
                                                            .CARD_ROUNDING),
                                              ),
                                            ),
                                          ),
                                        ))
                            ],
                          ],
                        ),
                      ),
                      if (_isCliked[index])
                        SizedBox(
                          height: 34,
                          child: Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: ElevatedButton(
                                  onPressed: () {
                                    setState(() {
                                      _isCliked[index] = false;
                                      _isReadOnly[index] = false;
                                      for (int i = 0;
                                          i < _isReadOnly.length;
                                          i++) {
                                        if (i != index) {
                                          _isReadOnly[i] = true;
                                        }
                                      }
                                    });
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        AppColors.white.withOpacity(0.9),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(
                                            Dimensions.CARD_ROUNDING),
                                        bottomLeft: Radius.circular(
                                            Dimensions.CARD_ROUNDING),
                                      ),
                                    ),
                                    shadowColor:
                                        AppColors.black.withOpacity(0.2),
                                    elevation: 5,
                                  ),
                                  child: Text(
                                    AppLanguage.edit,
                                    style: TextStyle(
                                        color: AppColors.black,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: ElevatedButton(
                                  onPressed: () {
                                    if (_textControllers[index]
                                            .text
                                            .isNotEmpty &&
                                        widget.degrees[index].isVerified) {
                                      AppMethods.showToast(context,
                                          message: AppLanguage.alreadyVerified);
                                      setState(() {
                                        _isCliked[index] = false;
                                      });
                                    } else {
                                      setState(() {
                                        _isCliked[index] = false;
                                        _isVerify[index] = true;
                                        Timer? _timer;
                                        _timer =
                                            Timer(Duration(seconds: 4), () {
                                          if (mounted) {
                                            setState(() {
                                              _isVerify[index] = false;
                                              _timer?.cancel();
                                            });
                                          }
                                        });
                                      });
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        AppColors.white.withOpacity(0.9),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.only(
                                        topRight: Radius.circular(
                                            Dimensions.CARD_ROUNDING),
                                        bottomRight: Radius.circular(
                                            Dimensions.CARD_ROUNDING),
                                      ),
                                    ),
                                    shadowColor:
                                        AppColors.black.withOpacity(0.2),
                                    elevation: 5,
                                  ),
                                  child: Text(
                                    AppLanguage.verify,
                                    style: TextStyle(
                                        color: AppColors.black,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              Space(
                                customWidth: Dimensions.SLIM_MARGIN,
                              ),
                              Expanded(
                                  flex: 1,
                                  child: SizedBox(
                                    height: 34,
                                  ))
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
