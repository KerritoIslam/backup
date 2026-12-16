import 'dart:async';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/models/signup_model.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

class SignupInput extends StatefulWidget {
  SignupInput(
      {Key? key,
      this.isGlassContainer = false,
      required this.onChanged,
      this.focusNode,
      this.checkMarkCallBack,
      this.validated,
      this.loading = false,
      this.hintText,
      this.readOnly = false,
      this.obscureText = false,
      this.initText = "",
      this.fontSize,
      this.height,
      this.validation,
      this.keyboardType,
      this.hintList,
      this.onTap,
      this.style,
      this.textAlign = TextAlign.center,
      this.isEnabled,
      this.borderRadius,
      this.contentPadding,
      this.border,
      this.autovalidateMode,
      this.isEmail = false,
      this.validationIcon = false,
      this.inputFormatters,
      this.controller,
      this.decoration,
      this.onSubmit, 
      this.onFieldSubmitted,
      this.focusedBorder,})
      : super(key: key);

  final BorderRadius? borderRadius;
  final TextInputType? keyboardType;
  final Function? validation;
  final TextStyle? style;
  final InputDecoration? decoration;
  final Function()? checkMarkCallBack;
  final Function(String) onChanged;
  final String? hintText;
  final AutovalidateMode? autovalidateMode;
  final bool loading;
  final bool isGlassContainer;
  final bool readOnly;
  final bool? validated;
  final bool isEmail;
  final List<String>? hintList;
  final TextEditingController? controller;
  final String initText;
  final double? height;
  final FocusNode? focusNode;
  final double? fontSize;
  final bool obscureText;
  final Function()? onTap;
  final Function(String value)? onFieldSubmitted;
  final textAlign;
  final bool? isEnabled;
  final EdgeInsetsGeometry? contentPadding;
  final InputBorder? border;
  final InputBorder? focusedBorder;
  final bool validationIcon;
  final List<TextInputFormatter>? inputFormatters;
  final Function(String value)? onSubmit;

  @override
  SignupInputState createState() => SignupInputState();
}

class SignupInputState extends State<SignupInput> {
  GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late TextEditingController controller;
  String? errorMessage = null;
  int expertiseIndex = 0;
  Timer? timer;
  bool fieldTapped = false;
  late FocusNode focusNode;
  late SignupModel signupModel;

  @override
  void initState() {
    focusNode = widget.focusNode ?? FocusNode();
    controller =
        widget.controller ?? TextEditingController(text: widget.initText);
    focusNode.addListener(_onFocusChange);
    super.initState();

    timer = Timer.periodic(
      const Duration(milliseconds: 1500),
      (timer) {
        setState(() {
          expertiseIndex == 4 ? expertiseIndex = 0 : expertiseIndex++;
        });
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    signupModel = SignupModel.of(context);
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void _onFocusChange() {
    if (!focusNode.hasFocus) {
      if (widget.isEmail) {
        _submitField(signupModel, widget.controller?.text ?? '');
      } else {
        widget.onSubmit!(widget.controller?.text ?? '');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    signupModel = SignupModel.of(context);
    return widget.isGlassContainer
        ? GlassContainer(
            height: widget.height,
            alternateColor: AppColors.responseCard,
            noGradient: true,
            opacity: 1,
            margin: EdgeInsets.zero,
            padding: EdgeInsets.zero,
            rounding:
                BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING)),
            child: textInputContent(signupModel))
        : SizedBox(height: widget.height, child: textInputContent(signupModel));
  }

  Form textInputContent(SignupModel signupModel) {
    return Form(
        key: _formKey,
        child: TextFormField(
          onFieldSubmitted: widget.onFieldSubmitted,
          readOnly: widget.loading || widget.readOnly,
          enabled: widget.isEnabled,
          onTap: widget.onTap,
          autovalidateMode:
              widget.autovalidateMode ?? AutovalidateMode.onUserInteraction,
          onChanged: (value) {
            final newText = value.replaceFirst(RegExp(r'^\s+'), '');
            if (controller.text != newText) {
              controller.text = newText;
              controller.selection =
                  TextSelection.collapsed(offset: newText.length);
            }
            if (widget.isEmail) {
              signupModel.emailValidationError = "";
            }
            signupModel.submited = false;
            widget.onChanged(controller.text);
          },
          focusNode: focusNode,
          controller: controller,
          obscureText: widget.obscureText,
          textAlign: widget.textAlign,
          style: widget.style ??
              TextStyle(
                fontSize: widget.fontSize ?? FontSize.normal.fontSize,
                color: widget.isGlassContainer
                    ? FontColor.white.color
                    : FontColor.black.color,
              ),
          decoration: widget.decoration ??
              InputDecoration(
                  border: widget.border ??
                      OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(Dimensions.CARD_ROUNDING),
                      ),
                  focusedBorder: widget.focusedBorder,
                  enabledBorder: widget.border,
                  filled: !widget.isGlassContainer,
                  fillColor: widget.isGlassContainer
                      ? null
                      : widget.isEnabled == false
                          ? AppColors.glassColor
                          : AppColors.textField,
                  hintText: widget.isEnabled == false
                      ? null
                      : widget.hintList == null
                          ? widget.hintText
                          : widget.hintList![expertiseIndex],
                  hintStyle: TextStyle(
                      fontSize: widget.fontSize ?? FontSize.normal.fontSize,
                      color: widget.isGlassContainer
                          ? FontColor.white.color.withOpacity(0.8)
                          : FontColor.hintText.color),
                  errorStyle: TextStyle(
                    fontSize: 0.001,
                  ),
                  contentPadding: widget.contentPadding ??
                      EdgeInsets.only(left: Dimensions.NORMAL_MARGIN),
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
                      : widget.validationIcon == true
                          ? GestureDetector(
                              onTap: () {
                                if (mounted &&
                                    widget.checkMarkCallBack != null) {
                                  widget.checkMarkCallBack!();
                                }
                              },
                              child: Container(
                                margin: EdgeInsets.only(
                                    right: Dimensions.SLIM_MARGIN),
                                height: 5,
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: widget.validated ??
                                            _formKey.currentState?.validate() ==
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
                          : null,
                  suffixIconConstraints: BoxConstraints(
                    minHeight: 20,
                  ),
                  errorBorder: OutlineInputBorder(
                      borderRadius: widget.borderRadius ??
                          BorderRadius.circular(Dimensions.CARD_ROUNDING),
                      borderSide: BorderSide(
                          color: signupModel.submited ||
                                  (widget.isEmail &&
                                      signupModel
                                          .emailValidationError.isNotEmpty)
                              ? AppColors.red
                              : AppColors.transparent)),
                  focusedErrorBorder: widget.border?.copyWith(
                      borderSide: BorderSide(
                          color: signupModel.submited
                              ? AppColors.red
                              : AppColors.mainAccent,
                          width: 2))),
          keyboardType: widget.keyboardType,
          validator: (value) =>
              widget.validation != null ? widget.validation!(value) : null,
          inputFormatters: widget.keyboardType == TextInputType.number
              ? [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                ]
              : widget.inputFormatters,
        ));
  }

  void _submitField(SignupModel signupModel, String value) {
    if (widget.validation != null) {
      final validation = widget.validation!(value);
      if (validation == null) {
        signupModel.emailValidationError = "";
        widget.onSubmit!(value);
      } else {
        if (widget.isEmail) {
          signupModel.emailValidationError = validation;
        }
      }
    } else {
      widget.onSubmit!(value);
    }
  }

  clearText() => setState(() {
        controller.text = "";
      });
}
