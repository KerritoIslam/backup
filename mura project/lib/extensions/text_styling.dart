
import 'package:flutter/material.dart';

extension FontWeightExtension on FontWeight {
  static get dialogInputValueFontWeight => FontWeight.bold;
  static get dialogInputHintFontWeight => FontWeight.normal;
}

extension TextAlignExtension on TextAlign {
  static get dialogInputTextAlign => TextAlign.center;
  static get dialogInputMultiLineTextAlign => TextAlign.left;
}