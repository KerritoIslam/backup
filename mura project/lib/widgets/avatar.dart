import 'dart:io';

import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'dart:math' as math;

enum MediaSourceType { web, asset, file }

class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    this.status,
    required this.sourceUrl,
    this.isInput = false,
    required this.height,
    required this.width,
    this.imageSource = MediaSourceType.web,
    this.customBorder,
    this.shouldRound = true,
    this.onTap,
    this.tapDisabled = false,
    this.makeCircle = false,
    this.borderRadius,
  });
  final bool isInput;
  final double height;
  final double width;
  final Border? customBorder;
  final bool shouldRound;
  final MediaSourceType imageSource;
  final String sourceUrl;
  final String? status;
  final VoidCallback? onTap;
  final bool tapDisabled;
  final bool makeCircle;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    return !tapDisabled
        ? TappableContainer(onTap: () => _handleTap(context), child: _avatar)
        : _avatar;
  }

  Widget get _avatar {
    return SizedBox(
      height: height,
      width: width,
      child: Stack(
        children: [
          Container(
            height: height,
            width: width,
            // margin: EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppColors.mainAccent,
              border: customBorder,
              borderRadius: borderRadius ?? BorderRadius.all(_radius),
              image: sourceUrl.isEmpty
                  ? null
                  : DecorationImage(
                      image: imageSource == MediaSourceType.asset
                          ? AssetImage(sourceUrl)
                          : imageSource == MediaSourceType.web
                              ? NetworkImage(sourceUrl)
                              : FileImage(File(sourceUrl)) as ImageProvider,
                      fit: BoxFit.cover,
                    ),
            ),
            child: sourceUrl.isNotEmpty
                ? null
                : isInput ? Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.rotationY(math.pi)
                            ..rotateZ(-math.pi / 1.5), 
                          child: Icon(Icons.attachment, color: AppColors.white),
                        )
                   : Icon(Icons.camera_alt,color: AppColors.white),
          ),
          status == 'online'
              ? Align(
                  alignment: Alignment.topRight,
                  child: Container(
                    height: 16,
                    width: 16,
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: 4,
                      ),
                    ),
                  ),
                )
              : Center(
                  // child: Text(
                  //   "$status 0",
                  //   style: TextStyle(
                  //     fontSize: 20,
                  //     color: Colors.red,
                  //     fontWeight: FontWeight.w900,
                  //   ),
                  // ),
                  ),
        ],
      ),
    );
  }

  _handleTap(BuildContext context) {
    if (onTap != null) {
      onTap!();
    } else {
      if (sourceUrl.isNotEmpty) {
        AppDialog.expandImage(context, imageUrl: sourceUrl, imageSource: imageSource);
      }
    }
  }

  Radius get _radius {
    if (makeCircle) {
      return Radius.circular(120);
    } else if (shouldRound) {
      return Radius.circular(Dimensions.CARD_ROUNDING);
    } else {
      return Radius.zero;
    }
  }
}
