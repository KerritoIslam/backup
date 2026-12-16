import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

RichText buildVillageFourRichText(BuildContext context) {
  // const TextAlign dialogTextAlignment = TextAlign.center;
  const dialogFontSize = 20.0;
  const FontWeight dialogFontWeight = FontWeight.bold;
  const Color dialogFontColor = Colors.white;
  const Color hyperLink = Color(0xFF1D5F85);
  return RichText(
    textAlign: TextAlign.center, // Set overall text alignment
    text: TextSpan(
      style: DefaultTextStyle.of(context).style,
      children: <TextSpan>[
        TextSpan(
            text:
                'On Múra you are not permitted to copy, duplicate and/or download or then redistribute another villager’s work - especially the resources of BETs. Doing so violates the villager’s brand thereby violating our brand policy',
            style: TextStyle(
                fontWeight: dialogFontWeight, fontSize: dialogFontSize, color: dialogFontColor)),
        TextSpan(
            text:
                ' Simply bcasting does not violate this policy. Ultimately, all bcasted posts must be traceable to its original poster - the owner of the work. Learn more about our ',
            style: TextStyle(
                fontWeight: dialogFontWeight, fontSize: dialogFontSize, color: dialogFontColor)),
        TextSpan(
            text: 'brand policy',
            style: TextStyle(
                fontWeight: dialogFontWeight,
                fontSize: dialogFontSize,
                color: hyperLink,
                decoration: TextDecoration.underline),
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                _launchURL();
              }),
        TextSpan(
            text: ' including our Guilty By Association (GBA) clause.',
            style: TextStyle(
                fontWeight: dialogFontWeight, fontSize: dialogFontSize, color: dialogFontColor)),
      ],
    ),
  );
}

RichText buildVillageFiveRichText(BuildContext context) {
  // const TextAlign dialogTextAlignment = TextAlign.center;
  const dialogFontSize = 20.0;
  const FontWeight dialogFontWeight = FontWeight.bold;
  const Color dialogFontColor = Colors.white;
  const Color hyperLink = Color(0xFF1D5F85);
  return RichText(
    textAlign: TextAlign.center, // Set overall text alignment
    text: TextSpan(
      style: DefaultTextStyle.of(context).style,
      children: <TextSpan>[
        TextSpan(
            text:
                'Nudity and sexual content are not permitted on Múra. Doing so violates our safety policy. Learn more about our ',
            style: TextStyle(
                fontWeight: dialogFontWeight, fontSize: dialogFontSize, color: dialogFontColor)),
        TextSpan(
          text: 'safety policy',
          style: TextStyle(
              fontWeight: dialogFontWeight,
              fontSize: dialogFontSize,
              color: hyperLink,
              decoration: TextDecoration.underline),
          recognizer: TapGestureRecognizer()
            ..onTap = () {
              _launchURL();
            },
        ),
        TextSpan(
            text:
                ' including the GBA clause and the limits we have set to protect the impressionable population.',
            style: TextStyle(
                fontWeight: dialogFontWeight, fontSize: dialogFontSize, color: dialogFontColor)),
      ],
    ),
  );
}
RichText buildProgramFiveRichText(BuildContext context) {
  // const TextAlign dialogTextAlignment = TextAlign.center;
  const dialogFontSize = 20.0;
  const FontWeight dialogFontWeight = FontWeight.bold;
  const Color dialogFontColor = Colors.white;
  const Color hyperLink = Color(0xFF1D5F85);
  return RichText(
    textAlign: TextAlign.center, // Set overall text alignment
    text: TextSpan(
      style: DefaultTextStyle.of(context).style,
      children: <TextSpan>[
        TextSpan(
            text:
                'We have taken you through 6 main pages on Múra - Profile, Track, Pchat, Village, Settings and where you are now, Seek. Ensure you’ve completed the checklist on your profile. And while you enjoy all the benefits of Múra remember that violation of ',
            style: TextStyle(
                fontWeight: dialogFontWeight, fontSize: dialogFontSize, color: dialogFontColor)),
        TextSpan(
          text: 'our policies',
          style: TextStyle(
              fontWeight: dialogFontWeight,
              fontSize: dialogFontSize,
              color: hyperLink,
              decoration: TextDecoration.underline),
          recognizer: TapGestureRecognizer()
            ..onTap = () {
              _launchURL();
            },
        ),
        TextSpan(
            text: ' could lead to fines, suspension and even termination.',
            style: TextStyle(
                fontWeight: dialogFontWeight, fontSize: dialogFontSize, color: dialogFontColor)),
      ],
    ),
  );
}
_launchURL() async {
  const url = 'https://www.mura.fit/policies.html';
  if (await canLaunchUrl(Uri.parse(url))) {
    await launchUrl(Uri.parse(url));
  } else {
    throw 'Could not launch $url';
  }
}
