import 'package:flutter/cupertino.dart';
import 'package:icon_decoration/icon_decoration.dart';
import 'package:mura/miscellaneous/constants/colors.dart';

class TappableIcon extends StatelessWidget {
  const TappableIcon(this.icon,
      {super.key, this.size,
      this.color,
      this.onTap,
      this.isDecorated = false,
      this.shadows});
  final VoidCallback? onTap;
  final IconData icon;
  final double? size;
  final Color? color;
  final List<Shadow>? shadows;
  final bool isDecorated;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: DecoratedIcon(
        decoration: isDecorated
            ? IconDecoration(
                border: IconBorder(color: AppColors.thickWhiteBorder, width: 2))
            : null,
        icon: Icon(
          icon,
          size: size,
          color: color,
          shadows: shadows,
        ),
      ),
    );
  }
}
