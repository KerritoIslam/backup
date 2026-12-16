import 'package:flutter/material.dart';
import 'package:mura/extensions/global_key.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:flutter/services.dart' as service;
import '../../../../../miscellaneous/constants/app_constants.dart';
import '../../../../../miscellaneous/constants/dimensions.dart';

class EvalPostInput extends StatefulWidget {
  const EvalPostInput(
      {super.key,
      required this.onSubmitted,
      required this.evaluationController,
      required this.snapHeight,
      required this.onHeightChange});

  final Function(String value) onSubmitted;
  final double snapHeight;
  final Function(double height) onHeightChange;
  final TextEditingController evaluationController;

  @override
  State<EvalPostInput> createState() => _EvalPostInputState();
}

class _EvalPostInputState extends State<EvalPostInput> {
  FocusNode focusNode = FocusNode();
  late final GlobalKey _inputKey;
  late double height;

  @override
  void initState() {
    super.initState();
    height = widget.snapHeight;
    _inputKey = GlobalKey();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      height: widget.snapHeight,
      duration: Duration(milliseconds: 1),
      child: SingleChildScrollView(
        child: TextFormField(
            key: _inputKey,
            textInputAction: TextInputAction.send,
            onFieldSubmitted: widget.onSubmitted,
            onChanged: (value) =>
                Future.delayed(Duration(milliseconds: 100), () {
                  if (mounted) {
                    double textFieldHeight = _inputKey.getTextFieldHeight();
                    double currentHeight = (textFieldHeight < height)
                        ? height
                        : (textFieldHeight < 1.5 * height)
                            ? textFieldHeight
                            : height * 1.5;
                    if (widget.snapHeight != currentHeight) {
                      widget.onHeightChange(currentHeight);
                    }
                  }
                }),
            focusNode: focusNode,
            controller: widget.evaluationController,
            textAlign: TextAlign.start,
            minLines: 1,
            maxLines: 20,
            keyboardType: TextInputType.multiline,
            style: TextStyle(
              fontSize: FontSize.large.fontSize,
              color: FontColor.primary.color,
            ),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: AppLanguage.evalHint,
              contentPadding: EdgeInsets.all(Dimensions.THIN_MARGIN),
              hintStyle: TextStyle(
                  fontSize: FontSize.large.fontSize,
                  color: FontColor.hintText.color),
            ),
            inputFormatters: [
              service.LengthLimitingTextInputFormatter(
                  AppConstants.villagePostCharacterLimit),
            ]),
      ),
    );
  }
}
