import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/widgets/text_display.dart';

class ToggleSwitchButton extends StatefulWidget {
  const ToggleSwitchButton({
    super.key,
    required this.value,
    required this.onChanged,
    this.disabled = false
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final bool disabled;

  @override
  State<ToggleSwitchButton> createState() => _ToggleSwitchButtonState();
}

class _ToggleSwitchButtonState extends State<ToggleSwitchButton>
    with SingleTickerProviderStateMixin {
  Animation? _toggleAnimation;
  AnimationController? _animationController;
  BorderRadius rounding = BorderRadius.circular(5);

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(vsync: this, duration: Duration(milliseconds: 100));
    _toggleAnimation = AlignmentTween(
      begin: widget.value ? Alignment.centerRight : Alignment.centerLeft,
      end: widget.value ? Alignment.centerLeft : Alignment.centerRight
    ).animate(CurvedAnimation(parent: _animationController!, curve: Curves.easeInOut));
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width * .1;
    return AnimatedBuilder(
      animation: _animationController!,
      builder: (context, child) {
        return GestureDetector(
          onTap: () {
            if (!widget.disabled) {
              if (_animationController!.isCompleted) {
                _animationController!.reverse();
              } else {
                _animationController!.forward();
              }
              widget.value == false
                ? widget.onChanged(true)
                : widget.onChanged(false);
            }
          },
          child: Container(
            width: width,
            height: width / 2,
            decoration: BoxDecoration(
              borderRadius: rounding,
              border: widget.value ? Border.all(color: AppColors.white) : null,
              color: _toggleAnimation!.value == Alignment.centerLeft
                ? Colors.white
                : Colors.blue,
            ),
            child: Container(
              alignment: widget.value ? Alignment.centerLeft : Alignment.centerRight,
              child: Container(
                alignment: Alignment.center,
                width: width / 2,
                height: width / 2,
                decoration: BoxDecoration(
                  borderRadius: rounding,
                  border: widget.value ? null : Border.all(color: AppColors.feintText),
                  color: Colors.white
                ),
                child: TextDisplay(
                  text: widget.value ? AppLanguage.yes : AppLanguage.no,
                  textAlign: TextAlign.center,
                  fontSize: FontSize.small,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}