import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/signup_model.dart';
import 'package:mura/screens/sign_up/pages/additional_info/widgets/drop_down_years_button.dart';
import 'package:mura/screens/sign_up/widgets/signup_input.dart';
import 'package:mura/widgets/input_fields/auto_complete_text_field.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';

class DynamicTextFieldCerts extends StatefulWidget {
  const DynamicTextFieldCerts({
    super.key,
    required this.scrollController,
    required this.maxTextFieldsLength,
    required this.onChanged,
    required this.onChangedAcronym,
    required this.onTap,
    required this.onTapAcronym,
    this.hintText,
    this.certLicensingHints,
    this.hintList,
    this.hintTextAcronym,
    this.validation,
    this.isEnabled = true,
    this.dropDownButtonEnabled = true,
    this.buildGridView = false,
    required this.onYearChanged,
  });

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
  State<DynamicTextFieldCerts> createState() => _DynamicTextFieldCertsState();
}

class _DynamicTextFieldCertsState extends State<DynamicTextFieldCerts> {
  late final List<TextEditingController> _textControllers = List.generate(
      widget.maxTextFieldsLength, (index) => TextEditingController());
  late final List<TextEditingController> _textControllersAcronym =
      List.generate(
          widget.maxTextFieldsLength, (index) => TextEditingController());
  late final List<int> _selectedYears =
      List.generate(widget.maxTextFieldsLength, (index) => DateTime.now().year);
  int _visibleTextFields = 1;
  int hintIndex = 0;
  bool fetchCert = true;
  late SignupModel signupModel;
  bool mostCommon = false;
  List<String> suggestions = [];
  List<String> certSuggestions = [];
  Timer? timer;

  late final List<GlobalKey> globalKey =
      List.generate(widget.maxTextFieldsLength, (index) => GlobalKey());

  @override
  void initState() {
    super.initState();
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
    signupModel = SignupModel.of(context);

    double textFieldHeight =
        34 + Dimensions.SMALL_SPACE; // Height of one text field with spacing
    double maxVisibleHeight =
        textFieldHeight * 4; // Height to show only 4 text fields at a time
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
        : ListView.builder(
                controller: widget.scrollController,
                shrinkWrap: true,
                itemCount: _visibleTextFields,
                itemBuilder: (context, index) {
                  return _textFields(index);
                },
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
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: SignupInput(
                  height: 34,
                  onSubmit: (value) => overlayPortalController.hide(),
                  inputFormatters: [LengthLimitingTextInputFormatter(10)],
                  textAlign: TextAlign.start,
                  isEnabled: widget.isEnabled,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  style: TextStyle(
                    fontSize: FontSize.normal.fontSize,
                    color: FontColor.black.color,
                  ),
                  controller: _textControllersAcronym[index],
                  onTap: () {
                    overlayPortalController.show();
                    setState(() {
                      fetchCert = false;
                    });
                    widget.onTapAcronym();
                  },
                  onChanged: (text) {
                    setState(() {
                      fetchCert = false;
                    });
                    overlayPortalController.show();
                    if (text.isNotEmpty &&
                        index == _visibleTextFields - 1 &&
                        _visibleTextFields < widget.maxTextFieldsLength) {
                      setState(() {
                        _visibleTextFields++;
                        signupModel.visibleTextFieldsLength =
                            _visibleTextFields;
                      });
                    } else if (text.isEmpty && _visibleTextFields > 1) {
                      setState(() {
                        _visibleTextFields--;
                        signupModel.visibleTextFieldsLength =
                            _visibleTextFields;
                      });
                    }
                    widget.onChangedAcronym(_textControllersAcronym);
                  },
                  validation: (value) => widget.validation != null
                      ? widget.validation!(value)
                      : null,
                  decoration: InputDecoration(
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.white),
                      borderRadius: BorderRadius.horizontal(
                        left: Radius.circular(Dimensions.CARD_ROUNDING),
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.white),
                      borderRadius: BorderRadius.horizontal(
                        left: Radius.circular(Dimensions.CARD_ROUNDING),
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
                      fontSize: FontSize.smaller.fontSize,
                    ),
                    contentPadding:
                        EdgeInsets.only(left: Dimensions.NORMAL_MARGIN),
                  ),
                ),
              ),
              Expanded(
                  flex: 3,
                  child: SignupInput(
                    height: 34,
                    isEnabled: widget.isEnabled,
                    onSubmit: (value) => overlayPortalController.hide(),
                    textAlign: TextAlign.start,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    style: TextStyle(
                      fontSize: FontSize.normal.fontSize,
                      color: FontColor.black.color,
                    ),
                    controller: _textControllers[index],
                    onTap: () {
                      overlayPortalController.show();
                      setState(() {
                        fetchCert = true;
                      });
                      widget.onTap();
                    },
                    onChanged: (text) {
                      overlayPortalController.show();
                      setState(() {
                        fetchCert = true;
                      });
                      if (text.isNotEmpty &&
                          index == _visibleTextFields - 1 &&
                          _visibleTextFields < widget.maxTextFieldsLength) {
                        setState(() {
                          _visibleTextFields++;
                          signupModel.visibleTextFieldsLength =
                              _visibleTextFields;
                        });
                      } else if (text.isEmpty && _visibleTextFields > 1) {
                        setState(() {
                          _visibleTextFields--;
                          signupModel.visibleTextFieldsLength =
                              _visibleTextFields;
                        });
                      }
                      widget.onChanged(_textControllers);
                    },
                    validation: (value) => widget.validation != null
                        ? widget.validation!(value)
                        : null,
                    decoration: InputDecoration(
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: AppColors.white),
                        borderRadius: BorderRadius.horizontal(
                          right: Radius.circular(Dimensions.CARD_ROUNDING),
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderSide: BorderSide(color: AppColors.white),
                        borderRadius: BorderRadius.horizontal(
                          right: Radius.circular(Dimensions.CARD_ROUNDING),
                        ),
                      ),
                      filled: true,
                      fillColor: widget.isEnabled
                          ? AppColors.textField
                          : AppColors.glassColor,
                      hintText: widget.isEnabled == false
                          ? null
                          : widget.certLicensingHints != null
                              ? widget.certLicensingHints![hintIndex]
                              : widget.hintText,
                      hintStyle: TextStyle(
                        fontSize: FontSize.normal.fontSize,
                        color: FontColor.hintText.color,
                      ),
                      errorStyle: TextStyle(
                        fontSize: FontSize.smaller.fontSize,
                      ),
                      contentPadding:
                          EdgeInsets.only(left: Dimensions.NORMAL_MARGIN),
                    ),
                  )),
              Space(
                customWidth: Dimensions.SLIM_MARGIN,
              ),
              Expanded(
                flex: 1,
                child: SizedBox(
                  height: 34,
                  child: DropDownYearsButton(
                    onTap: widget.onTap,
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
          SizedBox(
            key: globalKey[index],
            height: Dimensions.SMALL_SPACE,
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
      top: _visibleTextFields > 3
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
                        signupModel.visibleTextFieldsLength =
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
                      widget.onChanged(_textControllers);
                      widget.onChangedAcronym(_textControllersAcronym);
                    }
                  } else {
                    if (_textControllerAcronym.text.isEmpty) {
                      setState(() {
                        _visibleTextFields++;
                        signupModel.visibleTextFieldsLength =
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
                      widget.onChanged(_textControllers);
                      widget.onChangedAcronym(_textControllersAcronym);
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
