import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';

class StepTrayArrow extends StatelessWidget {
  const StepTrayArrow({super.key, required this.left, required this.onTap});

  final bool left;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TappableContainer(
        onTap: onTap,
        child: Icon(
          
            left ? Icons.arrow_back_ios_rounded : Icons.arrow_forward_ios_rounded,
          size: Dimensions.SMALL_ICON_DIAM,
          color: Color.fromARGB(255, 18, 20, 119),
        )
    );
  }
}