import 'package:flutter/material.dart';

extension TestFieldGlobalKey on GlobalKey {
  double getTextFieldHeight() {
    final RenderBox? renderBox = currentContext?.findRenderObject() as RenderBox?;
    double height = renderBox?.size.height ?? 38.0;
    return height;
  }
}
