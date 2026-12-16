import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';

class ArrowIcon extends StatefulWidget {
  const ArrowIcon(
      {super.key,
      required this.activeAsset,
      required this.inActiveAsset,
      required this.isActive,
      required this.onHold,
      required this.onRelease,
      required this.stop});
  final String activeAsset;
  final String inActiveAsset;
  final bool isActive;
  final bool stop;
  final Function() onHold;
  final Function() onRelease;

  @override
  State<ArrowIcon> createState() => _ArrowIconState();
}

class _ArrowIconState extends State<ArrowIcon> {
  late Timer _holdTimer;

  @override
  void initState() {
    super.initState();
    _holdTimer = Timer(Duration(milliseconds: 100), () {});
  }

  @override
  void dispose() {
    _holdTimer.cancel();
    super.dispose();
  }

  void _startHoldTimer() {
    _holdTimer = Timer.periodic(Duration(milliseconds: 100), (_) {
      if (!widget.stop) {
        widget.onHold();
      }else{
        _stopHoldTimer();
      }
    });
  }

  void _stopHoldTimer() {
    _holdTimer.cancel();
    widget.onRelease();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: _startHoldTimer,
      onLongPressUp: _stopHoldTimer,
      child: Image.asset(
        widget.isActive ? widget.activeAsset : widget.inActiveAsset,
        height: Dimensions.SMALL_BUTTON_DIAM,
      ),
    );
  }
}
