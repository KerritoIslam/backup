import 'package:flutter/material.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/signup_model.dart';
import 'package:mura/screens/sign_up/widgets/modified_intl_phonr_number.dart';
import 'package:mura/widgets/text_display.dart';

/*
  Input field for international phone numbers. Formats the input based on 
  selected country.
*/
class IntlPhoneNumberInput extends StatefulWidget {
  const IntlPhoneNumberInput(
      {super.key,
      required this.onChanged,
      required this.hintText,
      required this.keyboardType,
      this.onTap,
      this.loading = false,
      this.validated,
      this.checkMarkCallBack,
      this.onSubmit,
      this.isDisabled = false,
      this.onSelected,
      this.alpha2Code,
      this.readOnly = false,
      this.controller,
      this.phone = "",
      this.countryCode = "",
      this.isoCode = "",
      this.fontSize,
      this.height,
      this.validation,
      this.contentPadding,
      this.textAlign,
      this.border,
      this.fillColor,
      this.textColor,
      this.hintColor,
      this.fontWeight,
      this.suffixIcon,
      this.focusedBorder,
      this.validationIcon = false});

  final dynamic suffixIcon;
  final Function()? checkMarkCallBack;
  final Function(String value)? onSubmit;
  final Function()? onSelected;
  final bool readOnly;
  final bool? validated;
  final bool loading;
  final bool isDisabled;
  final Function()? onTap;
  final String? alpha2Code;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final Function? validation;
  final Function onChanged;
  final String hintText;
  final String phone;
  final String countryCode;
  final String isoCode;
  final double? height;
  final double? fontSize;
  final EdgeInsets? contentPadding;
  final TextAlign? textAlign;
  final OutlineInputBorder? border;
  final Color? fillColor;
  final Color? textColor;
  final Color? hintColor;
  final InputBorder? focusedBorder;
  final FontWeight? fontWeight;
  final bool validationIcon;

  @override
  IntlPhoneNumberInputState createState() => IntlPhoneNumberInputState();
}

class IntlPhoneNumberInputState extends State<IntlPhoneNumberInput> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late TextEditingController controller;
  final FocusNode focusNode = FocusNode();
  late SignupModel signupModel;

  @override
  void initState() {
    controller = widget.controller ?? TextEditingController(text: widget.phone);
    focusNode.addListener(_onFocusChange);
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    signupModel = SignupModel.of(context);
  }

  @override
  void dispose() {
    focusNode.removeListener(_onFocusChange);
    focusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!focusNode.hasFocus) {
      _submitField(widget.controller?.text ?? '', signupModel);
    }
  }

  @override
  Widget build(BuildContext context) {
    PhoneNumber initNumber = PhoneNumber(
      dialCode: widget.countryCode,
      isoCode: widget.isoCode,
    );
    signupModel = SignupModel.of(context);

    return SizedBox(
      height: widget.height,
      child: Form(
          key: _formKey,
          child: ModifiedInternationalPhoneNumberInput(
            focusNode: focusNode,
            alpha2Code: widget.alpha2Code,
            readOnly: widget.loading || widget.readOnly,
            onSelected: widget.onSelected,
            isEnabled: !widget.isDisabled,
            onTap: widget.onTap,
            initialValue: initNumber,
            autoValidateMode: AutovalidateMode.onUserInteraction,
            onInputChanged: (PhoneNumber number) {
              signupModel.phoneValidationError = "";
              widget.onChanged(number);
            },
            textAlign: widget.textAlign ?? TextAlign.center,
            textStyle: inputTextStyle(
                widget.textColor ?? FontColor.black.color, widget.fontWeight),
            selectorTextStyle: inputTextStyle(FontColor.primary.color),
            selectorConfig: const SelectorConfig(
                trailingSpace: false,
                selectorType: PhoneInputSelectorType.DIALOG,
                setSelectorButtonAsPrefixIcon: true,
                leadingPadding: 5),
            inputDecoration: InputDecoration(
                focusedBorder: widget.focusedBorder,
                enabledBorder: widget.border,
                border: widget.border ??
                    OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(Dimensions.CARD_ROUNDING),
                      borderSide: BorderSide(
                          color: signupModel.submited ||
                                  (signupModel.phoneValidationError.isNotEmpty)
                              ? AppColors.red
                              : AppColors.white),
                    ),
                filled: true,
                fillColor: widget.fillColor ?? AppColors.textField,
                hintText: widget.hintText,
                hintStyle: inputTextStyle(
                    widget.hintColor ?? FontColor.hintText.color),
                errorStyle: TextStyle(
                  fontSize: 0.001,
                ),
                contentPadding: widget.contentPadding,
                suffixIcon: widget.loading
                    ? Padding(
                        padding: const EdgeInsets.only(right: 5.0),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: AppColors.mainAccent,
                            strokeWidth: 3.0,
                          ),
                        ),
                      )
                    : widget.suffixIcon ??
                        (widget.validationIcon == true
                            ? GestureDetector(
                                onTap: () {
                                  widget.checkMarkCallBack!();
                                },
                                child: Container(
                                  margin: EdgeInsets.only(
                                      right: Dimensions.SLIM_MARGIN),
                                  height: 5,
                                  decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: widget.validated ??
                                              _formKey.currentState
                                                      ?.validate() ==
                                                  true
                                          ? Colors.green
                                          : AppColors.feintText),
                                  child: Icon(
                                    Icons.check_outlined,
                                    color: AppColors.white,
                                    size: 17,
                                  ),
                                ),
                              )
                            : null),
                suffixIconConstraints: BoxConstraints(minHeight: 20),
                errorBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                        color: signupModel.submited ||
                                (signupModel.phoneValidationError.isNotEmpty)
                            ? AppColors.red
                            : AppColors.white),
                    borderRadius:
                        BorderRadius.circular(Dimensions.CARD_ROUNDING)),
                focusedErrorBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                        color: signupModel.submited ||
                                (signupModel.phoneValidationError.isNotEmpty)
                            ? AppColors.red
                            : Colors.blue,
                        width: 2),
                    borderRadius:
                        BorderRadius.circular(Dimensions.CARD_ROUNDING))),
            spaceBetweenSelectorAndTextField: 0,
            keyboardType: widget.keyboardType,
            ignoreBlank: false,
            textFieldController: widget.controller ?? controller,
            formatInput: true,
            validator: (value) =>
                widget.validation != null ? widget.validation!(value) : null,
          )),
    );
  }

  void _submitField(String value, SignupModel signupModel) {
    if (widget.validation != null) {
      final validation = widget.validation!(value);
      if (validation == null) {
        signupModel.phoneValidationError = "";
        widget.onSubmit!(value);
      } else {
        signupModel.phoneValidationError = validation;
      }
    } else {
      widget.onSubmit!(value);
    }
  }

  inputTextStyle(Color fontColor, [FontWeight? fontWeight]) {
    return TextStyle(
        fontSize: widget.fontSize ?? FontSize.normal.fontSize,
        color: fontColor,
        fontWeight: fontWeight ?? FontWeight.normal);
  }
}
