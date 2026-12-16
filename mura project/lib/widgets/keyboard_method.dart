// import 'package:flutter/material.dart';
// import 'package:mura/widgets/text_display.dart';
// import '../miscellaneous/constants/app_language.dart';
// import '../miscellaneous/constants/colors.dart';


// class SendMethod extends StatelessWidget {
//   const SendMethod({super.key, this.child, this.controller, this.height, this.onTap, this.focusNode,    });
//   final Widget? child;
//   final VoidCallback? onTap;
//   final TextEditingController? controller;
//   final double? height;
//   final FocusNode? focusNode;

//   final double opacityTopLeft = 0.4;
//   final double opacityBottomRight = 0.0;
//   final double backgroundBlur = 10;
//   final double layerBlur = 1;

//   @override
//   Widget build(BuildContext context) {
//     return TextFormField(
//       textInputAction: TextInputAction.send,
//       onFieldSubmitted: (controller){onTap;},
//       focusNode: focusNode,
//       controller: controller,
//       textAlign: TextAlign.start,
//       maxLines: null,
//       style: TextStyle(
//         fontSize: FontSize.normal.fontSize,
//         color: FontColor.primary.color,
//       ),
//       decoration: InputDecoration(
//         filled: true,
//         border: InputBorder.none,
//         fillColor: AppColors.textField,
//         hintText: AppLanguage.enterMessage,
//         hintStyle: TextStyle(
//             fontSize: FontSize.normal.fontSize,
//             color: FontColor.hintText.color
//         ),
//       ),
//     );
//   }
// }



// class PostMethod extends StatelessWidget {
//   const PostMethod({super.key, this.child, this.controller, this.height, this.onTap, this.focusNode});
//   final Widget? child;
//   final VoidCallback? onTap;
//   final TextEditingController? controller;
//   final double? height;
//   final FocusNode? focusNode;

//   @override
//   Widget build(BuildContext context) {
//     return TextFormField(
//       textInputAction: TextInputAction.done,
//       cursorColor: Colors.deepOrangeAccent,
//       onFieldSubmitted:(value){ onTap;},
//       focusNode: focusNode,
//       controller: controller,
//       textAlign: TextAlign.start,
//       maxLines: null,
//       style: TextStyle(
//         fontSize: FontSize.normal.fontSize,
//         color: FontColor.primary.color,
//       ),
//       decoration: InputDecoration(
//         filled: true,
//         border: InputBorder.none,
//         fillColor: AppColors.textField,
//         hintText: AppLanguage.enterMessage,
//         hintStyle: TextStyle(
//             fontSize: FontSize.normal.fontSize,
//             color: FontColor.hintText.color
//         ),
//       ),
//     );
//   }
// }




// class SearchMethod extends StatelessWidget {
//   const SearchMethod({super.key, this.child, this.controller, this.height, this.onTap, this.focusNode,    });
//   final Widget? child;
//   final VoidCallback? onTap;
//   final TextEditingController? controller;
//   final double? height;
//   final FocusNode? focusNode;

//   @override
//   Widget build(BuildContext context) {
//     return TextFormField(
//       textInputAction: TextInputAction.search,
//       cursorColor: Colors.deepOrangeAccent,
//       onFieldSubmitted:(value){ onTap;},
//       focusNode: focusNode,
//       controller: controller,
//       textAlign: TextAlign.start,
//       maxLines: null,
//       style: TextStyle(
//         fontSize: FontSize.normal.fontSize,
//         color: FontColor.primary.color,
//       ),
//       decoration: InputDecoration(
//         filled: true,
//         border: InputBorder.none,
//         fillColor: AppColors.textField,
//         hintText: AppLanguage.enterMessage,
//         hintStyle: TextStyle(
//             fontSize: FontSize.normal.fontSize,
//             color: FontColor.hintText.color
//         ),
//       ),
//     );
//   }
// }




// class DoneMethod extends StatelessWidget {
//   const DoneMethod({super.key, this.child, this.controller, this.height, this.onTap, this.focusNode,    });
//   final Widget? child;
//   final VoidCallback? onTap;
//   final TextEditingController? controller;
//   final double? height;
//   final FocusNode? focusNode;

//   @override
//   Widget build(BuildContext context) {
//     return TextFormField(
//       textInputAction: TextInputAction.done,
//       cursorColor: Colors.deepOrangeAccent,
//       onFieldSubmitted:(value){ onTap;},
//       focusNode: focusNode,
//       controller: controller,
//       textAlign: TextAlign.start,
//       maxLines: null,
//       style: TextStyle(
//         fontSize: FontSize.normal.fontSize,
//         color: FontColor.primary.color,
//       ),
//       decoration: InputDecoration(
//         filled: true,
//         border: InputBorder.none,
//         fillColor: AppColors.textField,
//         hintText: AppLanguage.enterMessage,
//         hintStyle: TextStyle(
//             fontSize: FontSize.normal.fontSize,
//             color: FontColor.hintText.color
//         ),
//       ),
//     );
//   }
// }




// class ReturnMethod extends StatelessWidget {
//   const ReturnMethod({super.key, this.child, this.controller, this.height, this.onTap, this.focusNode,    });
//   final Widget? child;
//   final VoidCallback? onTap;
//   final TextEditingController? controller;
//   final double? height;
//   final FocusNode? focusNode;

//   @override
//   Widget build(BuildContext context) {
//     return TextFormField(
//       textInputAction: TextInputAction.unspecified,
//       cursorColor: Colors.deepOrangeAccent,
//       onFieldSubmitted:(value){ onTap;},
//       focusNode: focusNode,
//       controller: controller,
//       textAlign: TextAlign.start,
//       maxLines: null,
//       style: TextStyle(
//         fontSize: FontSize.normal.fontSize,
//         color: FontColor.primary.color,
//       ),
//       decoration: InputDecoration(
//         filled: true,
//         border: InputBorder.none,
//         fillColor: AppColors.textField,
//         hintText: AppLanguage.enterMessage,
//         hintStyle: TextStyle(
//             fontSize: FontSize.normal.fontSize,
//             color: FontColor.hintText.color
//         ),
//       ),
//     );
//   }
// }






// class bcastMethod extends StatelessWidget {
//   const bcastMethod({super.key, this.child, this.controller, this.height, this.onTap, this.focusNode,    });
//   final Widget? child;
//   final VoidCallback? onTap;
//   final TextEditingController? controller;
//   final double? height;
//   final FocusNode? focusNode;

//   @override
//   Widget build(BuildContext context) {
//     return TextFormField(
//       textInputAction: TextInputAction.done,
//       cursorColor: Colors.deepOrangeAccent,
//       onFieldSubmitted:(value){ onTap;},
//       focusNode: focusNode,
//       controller: controller,
//       textAlign: TextAlign.start,
//       maxLines: null,
//       style: TextStyle(
//         fontSize: FontSize.normal.fontSize,
//         color: FontColor.primary.color,
//       ),
//       decoration: InputDecoration(
//         filled: true,
//         border: InputBorder.none,
//         fillColor: AppColors.textField,
//         hintText: AppLanguage.enterMessage,
//         hintStyle: TextStyle(
//             fontSize: FontSize.normal.fontSize,
//             color: FontColor.hintText.color
//         ),
//       ),
//     );
//   }
// }





// class respondMethod extends StatelessWidget {
//   const respondMethod({super.key, this.child, this.controller, this.height, this.onTap, this.focusNode,    });
//   final Widget? child;
//   final VoidCallback? onTap;
//   final TextEditingController? controller;
//   final double? height;
//   final FocusNode? focusNode;

//   @override
//   Widget build(BuildContext context) {
//     return TextFormField(
//       textInputAction: TextInputAction.done,
//       cursorColor: Colors.deepOrangeAccent,
//       onFieldSubmitted:(value){ onTap;},
//       focusNode: focusNode,
//       controller: controller,
//       textAlign: TextAlign.start,
//       maxLines: null,
//       style: TextStyle(
//         fontSize: FontSize.normal.fontSize,
//         color: FontColor.primary.color,
//       ),
//       decoration: InputDecoration(
//         filled: true,
//         border: InputBorder.none,
//         fillColor: AppColors.textField,
//         hintText: AppLanguage.enterMessage,
//         hintStyle: TextStyle(
//             fontSize: FontSize.normal.fontSize,
//             color: FontColor.hintText.color
//         ),
//       ),
//     );
//   }
// }


