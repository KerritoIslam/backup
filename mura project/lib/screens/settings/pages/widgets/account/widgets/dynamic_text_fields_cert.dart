import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/credentials.dart';
import 'package:mura/screens/sign_up/pages/additional_info/widgets/drop_down_years_button.dart';
import 'package:mura/screens/sign_up/widgets/signup_input.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class ProfileDynamicTextFieldCerts extends StatefulWidget {
  const ProfileDynamicTextFieldCerts({
    super.key,
    required this.certifications,
    required this.scrollController,
    required this.maxTextFieldsLength,
    required this.onChanged,
    required this.onChangedAcronym,
    required this.onTap,
    required this.onTapAcronym,
    required this.hintText,
    this.certLicensingHints,
    this.hintList,
    this.hintTextAcronym,
    this.validation,
    this.isEnabled = true,
    this.dropDownButtonEnabled = true,
    this.buildGridView = false,
    required this.onYearChanged,
  });

  final List<Certification> certifications;
  final ScrollController scrollController;
  final String? hintText;
  final List<String>? certLicensingHints;
  final String? hintTextAcronym;
  final List<String>? hintList;
  final int maxTextFieldsLength;
  final bool isEnabled;
  final bool dropDownButtonEnabled;
  final bool buildGridView;
  final Function(List<TextEditingController>) onChanged;
  final Function(List<TextEditingController>) onChangedAcronym;
  final VoidCallback onTap;
  final VoidCallback onTapAcronym;
  final Function(String?)? validation;
  final Function(List<int>) onYearChanged;

  @override
  State<ProfileDynamicTextFieldCerts> createState() =>
      _DynamicTextFieldCertsState();
}

class _DynamicTextFieldCertsState extends State<ProfileDynamicTextFieldCerts> {
  late final List<TextEditingController> _textControllers = List.generate(
      widget.maxTextFieldsLength, (index) => TextEditingController());
  late final List<TextEditingController> _textControllersAcronym =
      List.generate(
          widget.maxTextFieldsLength, (index) => TextEditingController());
  late final List<bool> _isCliked =
      List.generate(widget.maxTextFieldsLength, (index) => false);
  late final List<bool> _isReadOnly =
      List.generate(widget.maxTextFieldsLength, (index) => true);
  late final List<bool> _isVerify =
      List.generate(widget.maxTextFieldsLength, (index) => false);
  late final List<bool> _isDelete =
      List.generate(widget.maxTextFieldsLength, (index) => false);
  late final List<int> _selectedYears =
      List.generate(widget.maxTextFieldsLength, (index) => DateTime.now().year);
  late final List<FocusNode> _focusNodes =
      List.generate(widget.maxTextFieldsLength, (index) => FocusNode());
  late final List<FocusNode> _acronymFocusNodes =
      List.generate(widget.maxTextFieldsLength, (index) => FocusNode());
  late int _visibleTextFields;
  int hintIndex = 0;
  bool fetchCert = true;
  bool mostCommon = false;
  List<String> suggestions = [];
  List<String> certSuggestions = [];
  Timer? timer;

  late final List<GlobalKey> globalKey =
      List.generate(widget.maxTextFieldsLength, (index) => GlobalKey());
  late final List<GlobalKey> secondGlobalKey =
      List.generate(widget.maxTextFieldsLength, (index) => GlobalKey());

  @override
  void initState() {
    super.initState();
    _visibleTextFields = widget.certifications.length + 1;
    for (var i = 0; i < widget.certifications.length; i++) {
      _textControllers[i].text = widget.certifications[i].fullText;
      _textControllersAcronym[i].text = widget.certifications[i].acronym;
      _selectedYears[i] = widget.certifications[i].year;
    }
    timer = Timer.periodic(
      const Duration(milliseconds: 1500),
      (timer) {
        setState(() {
          hintIndex = Random().nextInt(widget.hintList!.length);
        });
      },
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  List<String> _filterHints(String input, List<String> hints) {
    final filteredHints =
        hints.where((hint) => hint.toLowerCase().contains(input)).toList();
    if (!mostCommon) {
      return filteredHints.take(5).toList();
    }
    return filteredHints;
  }

  @override
  Widget build(BuildContext context) {
    return widget.buildGridView
        ? GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              mainAxisExtent: Dimensions.SMALL_SPACE + 34,
              crossAxisCount: 2,
              crossAxisSpacing: Dimensions.SLIM_MARGIN,
            ),
            controller: widget.scrollController,
            shrinkWrap: true,
            itemCount: _visibleTextFields,
            itemBuilder: (context, index) {
              return _textFields(index);
            },
          )
        : Column(
            children: [
              Space(
                spacing: Spacing.small,
              ),
              ListView.builder(
                controller: widget.scrollController,
                shrinkWrap: true,
                itemCount: _visibleTextFields,
                itemBuilder: (context, index) {
                  return _textFields(index);
                },
              ),
            ],
          );
  }

  Widget _textFields(int index) {
    final overlayPortalController = OverlayPortalController();
    final _textController = _textControllers[index];
    final _textControllerAcronym = _textControllersAcronym[index];
    return OverlayPortal(
      controller: overlayPortalController,
      overlayChildBuilder: ((context) {
        final RenderBox renderBox =
            globalKey[index].currentContext?.findRenderObject() as RenderBox;
        final position = renderBox.localToGlobal(Offset.zero);
        final filterdHints = _filterHints(
            fetchCert
                ? _textControllers[index].text
                : _textControllersAcronym[index].text,
            fetchCert ? widget.certLicensingHints! : widget.hintList!);
        return widget.hintList != null && widget.certLicensingHints != null
            ? _autoCompleteBox(
                position,
                context,
                filterdHints,
                overlayPortalController,
                _textController,
                _textControllerAcronym)
            : const SizedBox();
      }),
      child: Stack(
        children: [
          if (_isVerify[index] || _isDelete[index])
            Stack(
              children: [
                Container(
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
                            margin:
                                EdgeInsets.only(top: 6, bottom: 2, right: 5),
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
                    padding: EdgeInsets.only(bottom: 4),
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
                      padding: EdgeInsets.only(
                          right: 4.0, left: 4, bottom: Dimensions.SMALL_SPACE),
                      child: Text(
                        AppLanguage.confirmDelete,
                        style: TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    )),
              Expanded(
                child: Column(
                  children: [
                    Stack(
                      children: [
                        Opacity(
                          opacity: _isVerify[index]
                              ? AppConstants.disabledOpacity
                              : 1,
                          child: Row(
                            children: [
                              Expanded(
                                child: SignupInput(
                                  height: 34,
                                  onFieldSubmitted: (value) {
                                    setState(() {
                                      _isReadOnly[index] = true;
                                    });
                                  },
                                  readOnly: _isReadOnly[index] &&
                                      _textControllersAcronym[index]
                                          .text
                                          .isNotEmpty &&
                                      _isCliked[index],
                                  focusNode: _acronymFocusNodes[index],
                                  onSubmit: (value) {
                                    overlayPortalController.hide();
                                    setState(() {
                                      _isReadOnly[index] = true;
                                    });
                                  },
                                  inputFormatters: [
                                    LengthLimitingTextInputFormatter(10)
                                  ],
                                  textAlign: TextAlign.start,
                                  isEnabled: widget.isEnabled,
                                  autovalidateMode:
                                      AutovalidateMode.onUserInteraction,
                                  style: TextStyle(
                                    fontSize: FontSize.normal.fontSize,
                                    color: FontColor.black.color,
                                  ),
                                  controller: _textControllersAcronym[index],
                                  onTap: () {
                                    overlayPortalController.show();
                                    setState(() {
                                      fetchCert = true;
                                      if (_isReadOnly[index] &&
                                          _textControllersAcronym[index]
                                              .text
                                              .isNotEmpty &&
                                          !_isDelete[index] &&
                                          !_isVerify[index]) {
                                        _isCliked[index] = !_isCliked[index];
                                      }
                                    });
                                    if (_isCliked[index]) {
                                      timer?.cancel();
                                      timer = Timer(Duration(seconds: 4), () {
                                        if (mounted) {
                                          setState(() {
                                            _isCliked[index] = false;
                                          });
                                        }
                                      });
                                    }
                                    widget.onTapAcronym();
                                  },
                                  onChanged: (text) {
                                    setState(() {
                                      fetchCert = false;
                                    });
                                    overlayPortalController.show();
                                    if (text.isNotEmpty &&
                                        index == _visibleTextFields - 1 &&
                                        _visibleTextFields <
                                            widget.maxTextFieldsLength) {
                                      setState(() {
                                        _visibleTextFields++;
                                        _visibleTextFields;
                                      });
                                    } else if (text.isEmpty &&
                                        _visibleTextFields > 1) {
                                      setState(() {
                                        _visibleTextFields--;
                                        _visibleTextFields;
                                      });
                                    }
                                    widget.onChangedAcronym(
                                        _textControllersAcronym);
                                  },
                                  validation: (value) =>
                                      widget.validation != null
                                          ? widget.validation!(value)
                                          : null,
                                  decoration: InputDecoration(
                                    focusedBorder: _isReadOnly[index] &&
                                            _textControllersAcronym[index]
                                                .text
                                                .isNotEmpty
                                        ? OutlineInputBorder(
                                            borderSide: BorderSide(
                                                color: AppColors.white),
                                            borderRadius:
                                                BorderRadius.horizontal(
                                              left: Radius.circular(
                                                  Dimensions.CARD_ROUNDING),
                                            ),
                                          )
                                        : null,
                                    enabledBorder: OutlineInputBorder(
                                      borderSide:
                                          BorderSide(color: AppColors.white),
                                      borderRadius: BorderRadius.horizontal(
                                        left: Radius.circular(
                                            Dimensions.CARD_ROUNDING),
                                      ),
                                    ),
                                    border: OutlineInputBorder(
                                      borderSide:
                                          BorderSide(color: AppColors.white),
                                      borderRadius: BorderRadius.horizontal(
                                        left: Radius.circular(
                                            Dimensions.CARD_ROUNDING),
                                      ),
                                    ),
                                    filled: true,
                                    fillColor: widget.isEnabled
                                        ? AppColors.textField
                                        : AppColors.glassColor,
                                    hintText: widget.isEnabled == false
                                        ? null
                                        : widget.hintList == null
                                            ? widget.hintTextAcronym
                                            : widget.hintList![hintIndex],
                                    hintStyle: TextStyle(
                                      fontSize: FontSize.normal.fontSize,
                                      color: FontColor.hintText.color,
                                    ),
                                    errorStyle: TextStyle(
                                      fontSize: FontSize.small.fontSize,
                                    ),
                                    contentPadding: EdgeInsets.only(
                                        left: Dimensions.NORMAL_MARGIN),
                                  ),
                                ),
                              ),
                              Expanded(
                                  flex: ((!_focusNodes[index].hasFocus &&
                                              !_acronymFocusNodes[index]
                                                  .hasFocus) ||
                                          _isReadOnly[index])
                                      ? 3
                                      : 4,
                                  child: SignupInput(
                                    height: 34,
                                    onFieldSubmitted: (value) {
                                      setState(() {
                                        _isReadOnly[index] = true;
                                      });
                                    },
                                    readOnly: _isReadOnly[index] &&
                                        _textControllers[index]
                                            .text
                                            .isNotEmpty &&
                                        _isCliked[index],
                                    focusNode: _focusNodes[index],
                                    isEnabled: widget.isEnabled,
                                    onSubmit: (value) {
                                      overlayPortalController.hide();
                                      setState(() {
                                        _isReadOnly[index] = true;
                                      });
                                    },
                                    textAlign: TextAlign.start,
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                    style: TextStyle(
                                      fontSize: FontSize.normal.fontSize,
                                      color: FontColor.black.color,
                                    ),
                                    controller: _textControllers[index],
                                    onTap: () {
                                      overlayPortalController.show();
                                      setState(() {
                                        fetchCert = true;
                                        if (_isReadOnly[index] &&
                                            _textControllers[index]
                                                .text
                                                .isNotEmpty &&
                                            !_isDelete[index] &&
                                            !_isVerify[index]) {
                                          _isCliked[index] = !_isCliked[index];
                                        }
                                      });
                                      if (_isCliked[index]) {
                                        timer?.cancel();
                                        timer = Timer(Duration(seconds: 4), () {
                                          if (mounted) {
                                            setState(() {
                                              _isCliked[index] = false;
                                            });
                                          }
                                        });
                                      }
                                      widget.onTap();
                                    },
                                    onChanged: (text) {
                                      overlayPortalController.show();
                                      setState(() {
                                        fetchCert = true;
                                      });
                                      if (text.isNotEmpty &&
                                          index == _visibleTextFields - 1 &&
                                          _visibleTextFields <
                                              widget.maxTextFieldsLength) {
                                        setState(() {
                                          _visibleTextFields++;
                                          _visibleTextFields;
                                        });
                                      } else if (text.isEmpty &&
                                          _visibleTextFields > 1) {
                                        setState(() {
                                          _visibleTextFields--;
                                          _visibleTextFields;
                                        });
                                      }
                                      widget.onChanged(_textControllers);
                                    },
                                    validation: (value) =>
                                        widget.validation != null
                                            ? widget.validation!(value)
                                            : null,
                                    decoration: InputDecoration(
                                      focusedBorder: _isReadOnly[index] &&
                                              _textControllers[index]
                                                  .text
                                                  .isNotEmpty
                                          ? OutlineInputBorder(
                                              borderSide: BorderSide(
                                                  color: AppColors.white),
                                              borderRadius:
                                                  BorderRadius.horizontal(
                                                right: Radius.circular(
                                                    Dimensions.CARD_ROUNDING),
                                              ),
                                            )
                                          : null,
                                      enabledBorder: OutlineInputBorder(
                                        borderSide:
                                            BorderSide(color: AppColors.white),
                                        borderRadius: BorderRadius.horizontal(
                                          right: Radius.circular(
                                              Dimensions.CARD_ROUNDING),
                                        ),
                                      ),
                                      border: OutlineInputBorder(
                                        borderSide:
                                            BorderSide(color: AppColors.white),
                                        borderRadius: BorderRadius.horizontal(
                                          right: Radius.circular(
                                              Dimensions.CARD_ROUNDING),
                                        ),
                                      ),
                                      filled: true,
                                      fillColor: widget.isEnabled
                                          ? AppColors.textField
                                          : AppColors.glassColor,
                                      hintText: widget.isEnabled == false
                                          ? null
                                          : widget.certLicensingHints != null
                                              ? widget.certLicensingHints![
                                                  hintIndex]
                                              : widget.hintText,
                                      hintStyle: TextStyle(
                                        fontSize: FontSize.normal.fontSize,
                                        color: FontColor.hintText.color,
                                      ),
                                      errorStyle: TextStyle(
                                        fontSize: FontSize.small.fontSize,
                                      ),
                                      contentPadding: EdgeInsets.only(
                                          left: Dimensions.NORMAL_MARGIN),
                                    ),
                                  )),
                              if (((!_focusNodes[index].hasFocus &&
                                          !_acronymFocusNodes[index]
                                              .hasFocus) ||
                                      _isReadOnly[index]) &&
                                  !_isDelete[index] &&
                                  !_isVerify[index])
                                Space(
                                  customWidth: Dimensions.SLIM_MARGIN,
                                ),
                              if (((!_focusNodes[index].hasFocus &&
                                          !_acronymFocusNodes[index]
                                              .hasFocus) ||
                                      _isReadOnly[index]) &&
                                  !_isDelete[index] &&
                                  !_isVerify[index])
                                Expanded(
                                  flex: 1,
                                  child: SizedBox(
                                    height: 34,
                                    child: DropDownYearsButton(
                                      onTap: widget.onTap,
                                      initialYear: _selectedYears[index],
                                      onYearChanged: (year) {
                                        setState(() {
                                          _selectedYears[index] = year;
                                          widget.onYearChanged(_selectedYears);
                                        });
                                      },
                                    ),
                                  ),
                                ),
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
                                          widget.certifications[index]
                                              .isVerified) {
                                        AppMethods.showToast(context,
                                            message:
                                                AppLanguage.alreadyVerified);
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
                    SizedBox(
                      key: globalKey[index],
                      height: Dimensions.SMALL_SPACE,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Positioned _autoCompleteBox(
      Offset position,
      BuildContext context,
      List<String> filterdHints,
      OverlayPortalController _overlayPortalController,
      TextEditingController _textController,
      TextEditingController _textControllerAcronym) {
    return Positioned(
      top: _visibleTextFields > 5
          ? position.dy -
              30 -
              (mostCommon
                  ? (min(filterdHints.length, 8) * 38)
                  : (min(filterdHints.length, 5) * 38) + 20)
          : position.dy + 5,
      left: Dimensions.SLIM_MARGIN,
      right: Dimensions.SLIM_MARGIN,
      child: Container(
        width: MediaQuery.of(context).size.width - Dimensions.SLIM_MARGIN,
        decoration: BoxDecoration(
          color: Colors.white, // Set the background color to white
          borderRadius: BorderRadius.circular(5), // Small rounded corners
        ),
        height: filterdHints.isEmpty
            ? 0
            : mostCommon
                ? (min(filterdHints.length, 8) * 38)
                : (min(filterdHints.length, 5) * 38) + 20,
        child: ListView.builder(
          itemCount: mostCommon
              ? filterdHints.length
              : min(filterdHints.length, 5) + 1, // +1 for the button
          itemBuilder: (context, index) {
            if (index == min(filterdHints.length, 5) && !mostCommon) {
              // Button's position
              return GestureDetector(
                onTap: () {
                  setState(() {
                    mostCommon = true;
                  });
                },
                child: Padding(
                  padding: EdgeInsets.only(top: Dimensions.SLIM_MARGIN),
                  child: Text(
                    AppLanguage.commonEntries,
                    style: TextStyle(fontSize: Dimensions.XSMALL_FONT),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            return SizedBox(
              height: 38,
              child: ListTile(
                onTap: () {
                  _overlayPortalController.hide();
                  if (fetchCert) {
                    if (_textController.text.isEmpty) {
                      setState(() {
                        _visibleTextFields++;
                        _visibleTextFields;
                      });
                      _textController.text = filterdHints[index];
                      _textControllerAcronym.text = widget.hintList![widget
                          .certLicensingHints!
                          .indexOf(filterdHints[index])];
                      widget.onChanged(_textControllers);
                      widget.onChangedAcronym(_textControllersAcronym);
                    } else {
                      _textController.text = filterdHints[index];
                      _textControllerAcronym.text = widget.hintList![widget
                          .certLicensingHints!
                          .indexOf(filterdHints[index])];
                    }
                  } else {
                    if (_textControllerAcronym.text.isEmpty) {
                      setState(() {
                        _visibleTextFields++;
                        _visibleTextFields;
                      });
                      _textControllerAcronym.text = filterdHints[index];
                      _textController.text = widget.certLicensingHints![
                          widget.hintList!.indexOf(filterdHints[index])];
                      widget.onChanged(_textControllers);
                      widget.onChangedAcronym(_textControllersAcronym);
                    } else {
                      _textControllerAcronym.text = filterdHints[index];
                      _textController.text = widget.certLicensingHints![
                          widget.hintList!.indexOf(filterdHints[index])];
                    }
                  }
                },
                title: Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: Text(
                        fetchCert
                            ? widget.hintList![widget.certLicensingHints!
                                .indexOf(filterdHints[index])]
                            : filterdHints[index],
                        style: TextStyle(fontSize: Dimensions.SMALL_FONT),
                        overflow: TextOverflow.ellipsis, // Add this line
                        maxLines:
                            1, // Ensures the text does not wrap to a new line
                      ),
                    ),
                    Space(
                      customWidth: Dimensions.SLIM_MARGIN,
                    ),
                    Expanded(
                      flex: 4,
                      child: Text(
                        fetchCert
                            ? filterdHints[index]
                            : widget.certLicensingHints![
                                widget.hintList!.indexOf(filterdHints[index])],
                        style: TextStyle(fontSize: Dimensions.SMALL_FONT),
                        overflow: TextOverflow.ellipsis, // Add this line
                        maxLines:
                            1, // Ensures the text does not wrap to a new line
                      ),
                    )
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
