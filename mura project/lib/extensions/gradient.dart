import 'package:flutter/material.dart';

extension LinearGradientExtension on LinearGradient {
  static imageBoxGradient(Axis axis) => LinearGradient(
        colors: const [Colors.blue, Colors.white70, Colors.blue],
        begin: axis == Axis.vertical ? Alignment.topCenter : Alignment.centerLeft,
        end: axis == Axis.vertical ? Alignment.bottomCenter : Alignment.centerRight,
        stops: const [0, .5, 1],
      );
}
