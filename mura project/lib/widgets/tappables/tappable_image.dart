import 'package:flutter/widgets.dart';

class TappableImage extends StatelessWidget {
  const TappableImage( 
      {super.key,
      required this.assetPath,
      this.onTap,
      this.width,
      this.height,
      this.opacity});

  final String assetPath;
  final VoidCallback? onTap;
  final double? width;
  final double? height;
  final double? opacity;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: onTap,
      child: Opacity(
        opacity: opacity ?? 1,
          child: Image.asset(
            assetPath,
            width: width,
            height: height,
            opacity: opacity != null ? AlwaysStoppedAnimation(opacity!) : null,
        ),
        ));
  }
}
