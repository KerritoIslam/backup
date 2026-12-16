import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/glass_container.dart';

class IntroVideoCameraUpload extends StatelessWidget {
  const IntroVideoCameraUpload({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: MediaQuery.of(context).size.width * .01,
        bottom: MediaQuery.of(context).size.width * .01,
      ),
      child: Align(
        alignment: Alignment.bottomLeft,
        child: GlassContainer(
          height: 30,
          width: 30,
          circularRadius: Dimensions.CARD_ROUNDING,
          child: Icon(Icons.file_upload_outlined, color: AppColors.mainAccent),
          onTap: () => onTap(),
        ),
      ),
    );
  }
}
