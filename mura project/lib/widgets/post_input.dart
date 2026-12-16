import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';
import 'package:mura/widgets/text_display.dart';

class PostInput extends StatelessWidget {
  const PostInput({
    super.key,
    required this.focusNode,
    this.disabled = false,
    required this.controller,
    this.uploadPost,
    this.showCamera = true});

  final bool disabled;
  final FocusNode focusNode;
  final TextEditingController controller;
  final Function()? uploadPost;
  final bool showCamera;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 85,
      padding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN,
          vertical: Dimensions.SLIM_MARGIN),
      decoration: BoxDecoration(
          color: AppColors.transparent,
          borderRadius: BorderRadius.all(
              Radius.circular(Dimensions.CARD_ROUNDING))
      ),
      child: Column(
        children: [
          Space(spacing: Spacing.xsmall,),
          Expanded(
              child: TextFormField(
                enabled: !disabled,
                textInputAction: TextInputAction.go,
                focusNode: focusNode,
                controller: controller,
                textAlign: TextAlign.start,
                style: TextStyle(
                  fontSize: FontSize.normal.fontSize,
                  color: FontColor.primary.color,
                ),
                decoration: InputDecoration(
                      border: MaterialStateOutlineInputBorder.resolveWith(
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
                      contentPadding: EdgeInsets.fromLTRB(20.0, 10.0, 20.0, 10.0),
                      fillColor: AppColors.textField,
                      hintText: AppLanguage.addPost,
                      hintStyle: TextStyle(fontSize: FontSize.normal.fontSize, color: Colors.white),
                    ),
              )
          ),
          if(uploadPost!=null) 
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (showCamera)
                  const Icon(
                    Icons.camera_alt_rounded, color: AppColors.mainAccent,
                    size: 18,),
                Space(),
                TappableIcon(
                  Icons.send_rounded, color: AppColors.mainAccent, size: 18,
                  onTap: uploadPost,
                )
              ],
            )
        ],
      ),
    );
  }
}