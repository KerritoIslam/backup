// import 'package:flutter/material.dart';
// import 'package:mura/miscellaneous/constants/app_language.dart';
// import 'package:mura/miscellaneous/constants/colors.dart';
// import 'package:mura/widgets/buttons.dart';
// import 'package:mura/widgets/text_display.dart';
// import '../../miscellaneous/constants/dimensions.dart';

// class BcastPU extends StatelessWidget {
//   const BcastPU({super.key, required this.text, this.width, this.height, this.onTap, this.rounding, this.padding = EdgeInsets.zero, this.isCircle = false, this.showSplash = false, this.child});
//   final String text;
//   final VoidCallback? onTap;
//   final double? width;
//   final double? height;
//   final EdgeInsets padding;
//   final BorderRadius? rounding;
//   final bool isCircle;
//   final bool showSplash;
//   final Widget? child;

//   @override
//   Widget build(BuildContext context) {
//     return
//       Center(
//         child: Container(
//         width: width,
//         height: height,
//         padding: padding,
//         decoration: BoxDecoration(
//           color: const Color(0xFF7D7C7C),
//           shape:  BoxShape.rectangle,
//           borderRadius:  BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING)),
//           border: Border.all(width: 1, color: AppColors.white),
//         ),
//         child: Column(
//           children: [
//             TextDisplay(text: text,),
//           Container(
//             width:80,
//             height: 100,
//             padding: padding,
//             decoration: BoxDecoration(
//               color: AppColors.white,
//               shape:  BoxShape.rectangle,
//               borderRadius:  BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING)),
//               border: Border.all(width: 1, color: AppColors.white),

//             ),
//             child: child,
//           ),
//             BaseButton(
//               text: AppLanguage.bcast,
//             )

//           ],
//         )
//     ),
//       );
//   }
// }