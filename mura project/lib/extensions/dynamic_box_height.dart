import 'package:flutter/material.dart';
import 'package:mura/widgets/text_display.dart';

double getTextBoxHeight(BuildContext context, String text, FontSize fontSize) {
  int textLength = text.length;
  double screenHeight = MediaQuery.of(context).size.height;
  if (textLength > 850) return screenHeight * .50 * fontSizeMultiplier(fontSize);
  if (textLength > 750) return screenHeight * .45 * fontSizeMultiplier(fontSize);
  if (textLength > 650) return screenHeight * .40 * fontSizeMultiplier(fontSize);
  if (textLength > 550) return screenHeight * .35 * fontSizeMultiplier(fontSize);
  if (textLength > 450) return screenHeight * .30 * fontSizeMultiplier(fontSize);
  if (textLength > 350) return screenHeight * .25 * fontSizeMultiplier(fontSize);
  if (textLength > 250) return screenHeight * .20 * fontSizeMultiplier(fontSize);
  if (textLength > 150) return screenHeight * .15 * fontSizeMultiplier(fontSize);
  if (textLength > 75) {
    return screenHeight * .10 * fontSizeMultiplier(fontSize);
  } else {
    return screenHeight * .07 * fontSizeMultiplier(fontSize);
  }
}

double fontSizeMultiplier(FontSize fontSize) {
  switch (fontSize) {
    case FontSize.large:
      return 1.4;
    case FontSize.normal:
    default:
      return 1;
  }
}
