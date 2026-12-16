import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/widgets/tappables/tappable_container.dart';

import '../miscellaneous/constants/dimensions.dart';
import 'text_display.dart';

class OptionsMenu extends StatefulWidget {
  const OptionsMenu({super.key, required this.listItems, this.customChild, this.customWidth, this.customOnTapUp, this.customOnTapDown, this.isDisabled = false, this.sentProgram});

  final List<OptionsMenuItem> listItems;
  final Widget? customChild;
  final double? customWidth;
  final Function? customOnTapUp;
  final Function? customOnTapDown;
  final bool isDisabled;
  final bool? sentProgram;

  @override
  State<OptionsMenu> createState() => _OptionsMenuState();
}

class _OptionsMenuState extends State<OptionsMenu> {
  bool _isDown = false;
  
  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    double maxHeight = widget.sentProgram ?? false ? screenHeight : screenHeight / 3;
    double totalHeight = MediaQuery.of(context).size.height * .045 * widget.listItems.length;
    double menuWidth = screenWidth / 3;
    double xTap = 0;
    double yTap = 0;
    // double alignX = 0;
    // double alignY = 0;
    double offsetX = 0;
    double offsetY = 0;

    return TappableContainer(
      child: widget.customChild ??
          Icon(Icons.more_vert_rounded, color: _isDown ? AppColors.mainAccent : AppColors.black),
      onTapUp: (details) {
        xTap = details.globalPosition.dx;
        yTap = details.globalPosition.dy;
        offsetX = xTap / screenWidth;
        if (yTap < screenHeight / 2) {
          // alignY = ((yTap + totalHeight / 8) - (screenHeight / 2)) / (screenHeight / 2);
          offsetY = widget.sentProgram ?? false ? (((totalHeight / 5)) / screenHeight) : ((yTap + (totalHeight / 5)) / screenHeight);
        } else {
          // alignY = ((yTap + totalHeight / 1.16) - (screenHeight / 2)) / (screenHeight / 2);
          offsetY = (yTap + (totalHeight / 1.16)) / screenHeight;
        }
      },
      onTapDown: (details) {
        if (widget.isDisabled) return;
        setState(() {
          _isDown = true;
        });
        widget.customOnTapDown?.call();
      },
      onTap: () => widget.isDisabled ? null : showDialog(
        context: context,
        barrierColor: Colors.black54.withOpacity(0),
        builder: (context) => PopScope(
          onPopInvoked: (_) {
            setState(() {
              _isDown = false;
            });
            widget.customOnTapUp?.call();
          },
          child: Align(
            alignment: FractionalOffset(offsetX, offsetY),
            child: Container(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
                    color: AppColors.white),
                width: widget.customWidth ?? menuWidth,
                height:
                    totalHeight > maxHeight ? maxHeight : totalHeight + (2 * Dimensions.SLIM_MARGIN),
                child: Padding(
                  padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: widget.listItems.length,
                    itemBuilder: (context, index) {
                      return widget.listItems[index];
                    },
                  ),
                )),
          ),
        ),
      ),
    );
  }
}

class OptionsMenuItem extends StatelessWidget {
  const OptionsMenuItem(
      {super.key,
      required this.text,
      required this.onTap,
      this.icon,
      this.iconColor,
      this.customChild,
      required this.isLast,
      this.width, 
      this.isExpel,
      this.pchat});

  final TextDisplay? text;
  final VoidCallback? onTap;
  final dynamic icon;
  final Color? iconColor;
  final Widget? customChild;
  final bool isLast;
  final double? width;
  final bool? isExpel;
  final Widget? pchat;

  @override
  Widget build(BuildContext context) {
    if (customChild != null) {
      return customChild!;
    } else {
      return TappableContainer(
          width: width,
          height: MediaQuery.of(context).size.height * .045,
          padding: EdgeInsets.symmetric(vertical: Dimensions.SLIM_MARGIN),
          decoration: BoxDecoration(
              border:
                  isLast ? null : Border(bottom: BorderSide(width: 1, color: AppColors.feintDark)),
              color: Colors.white),
          onTap: onTap,
          child: Row(children: [
            if(isExpel == true)
            Container(
               decoration: BoxDecoration(
                color: AppColors.stopAccent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.white,
                  width: 0
                )
               ),
                child: GestureDetector(
                  onTap: onTap,
                  child: Icon(Icons.close_sharp, color: AppColors.white),
                )
              ),
            if (icon != null && icon is IconData)
              Icon(icon, color: iconColor ?? AppColors.feintDark),
            if (icon != null && icon is AssetImage)
              ImageIcon(icon, color: iconColor ?? AppColors.feintDark),
            sp.Space(spacing: sp.Spacing.small),
            Expanded(child: text!)
          ]));
    }
  }
}
