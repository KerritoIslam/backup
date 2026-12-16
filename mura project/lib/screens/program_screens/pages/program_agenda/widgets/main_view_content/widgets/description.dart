import 'package:flutter/material.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';

class Description extends StatefulWidget {
  const Description({super.key, required this.program});

  final Program program;

  @override
  State<Description> createState() => _DescriptionState();
}

class _DescriptionState extends State<Description> {
  bool showAgenda = false;

  @override
  Widget build(BuildContext context) {
    return TappableContainer(
      padding: EdgeInsets.only(
        top: 0,
        bottom: showAgenda ? Dimensions.XXXLARGE_MARGIN : Dimensions.SLIM_MARGIN,
        left: 0,
        right: Dimensions.SLIM_MARGIN,
      ),
      width: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.thickWhiteBorder,
            width: AppConstants.thickWhiteBorderWidth,
          ),
          borderRadius: BorderRadiusExtension.thickBorderRadius),
      height: showAgenda ? null : MediaQuery.of(context).size.height * .1,
      child: TextDisplay(
        text: widget.program.description ?? "",
        fontSize: FontSize.large,
        softWrap: true,
      ),
      onTap: () => setState(() => setState(() => showAgenda = !showAgenda)),
    );
  }
}
