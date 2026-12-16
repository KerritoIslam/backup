import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'popups/hold_down_info_popup.dart';

class IntensityIcon extends StatelessWidget {
  const IntensityIcon(
    {super.key, 
    required this.seshProgram, 
    this.size, 
    this.paddingVertical,
    this.alignment,
    this.width,
  });

  final dynamic seshProgram;
  final double? width;
  final double? size;
  final double? paddingVertical;
  final Alignment? alignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? MediaQuery.of(context).size.width *
        Dimensions.SESHVIEW_DD_PARTITION_WIDTH_FACTOR,
      alignment: alignment ?? Alignment.center,
      padding: EdgeInsets.symmetric(vertical: paddingVertical ?? 0), 
      child: HoldDownInfoPU(
        logoTitle: '',
        explanation: '',
        child: Image.asset(_imagePath, height: size)
      )
    );
  }
  
  String get _imagePath {
    bool lowIntensity = seshProgram.lowIntensity;
    bool midIntensity = seshProgram.midIntensity;
    bool highIntensity = seshProgram.highIntensity;
    if (lowIntensity) {
      if (midIntensity) {
        if (highIntensity) {
          return Assets.lmh_intensity;
        } else {
          return Assets.lm_intensity;
        }
      } else if (highIntensity) {
        return Assets.lh_intensity;
      } else {
        return Assets.low_Intensity;
      }

    } else if (midIntensity) {
      if (highIntensity) {
        return Assets.mh_intensity;
      } else {
        return Assets.mid_intensity;
      }

    } else {
      return Assets.high_intensity;
    }
  }
}