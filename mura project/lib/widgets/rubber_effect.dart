import 'package:flutter/material.dart';
import 'package:rubber/rubber.dart';

enum RubberEffectType {
  spring,
  scroll,
}

class RubberEffect extends StatefulWidget {
  final Widget child;
  final RubberEffectType type;
  final Function()? onDone;
  const RubberEffect({super.key, required this.child, required this.type, this.onDone});

  @override
  State<RubberEffect> createState() => _RubberEffectState();
}

class _RubberEffectState extends State<RubberEffect> with SingleTickerProviderStateMixin {
  late RubberAnimationController _controller;

  double _dampingValue = DampingRatio.LOW_BOUNCY;
  double _stiffnessValue = Stiffness.LOW;

  @override
  void initState() {
    super.initState();
    // ...removed debug print...
    if (widget.type == RubberEffectType.spring) {
    _controller = RubberAnimationController(
        vsync: this,
        lowerBoundValue: AnimationControllerValue(percentage: 0.0),
        upperBoundValue: AnimationControllerValue(percentage: 0.975),
        springDescription: SpringDescription.withDampingRatio(
            mass: 1, stiffness: _stiffnessValue, ratio: _dampingValue),
        duration: Duration(milliseconds: 300));
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      _controller.animateTo(from: 0.8, to: 0.975, curve: Curves.bounceOut);
      });
    } else {
      _controller = RubberAnimationController(
        vsync: this,
        halfBoundValue: AnimationControllerValue(percentage: 0.5),
        duration: Duration(milliseconds: 200));
    }
    _controller.addListener(() {
      _checkDismiss();
    });

  }

  void _checkDismiss(){
    if (_controller.value < 0.2) {
        widget.onDone?.call();
      }
  }


  @override
  Widget build(BuildContext context) {
    return Container(
        child: RubberBottomSheet(
          animationController: _controller,
          lowerLayer: Container(),
          upperLayer: widget.child,
        ),
      );
  }

  @override
  void dispose() {
    _controller.removeListener(_checkDismiss);
    _controller.dispose();
    super.dispose();
  }
}
