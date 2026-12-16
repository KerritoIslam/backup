import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';

class PagePositionCircles extends StatelessWidget {
  const PagePositionCircles({
    super.key,
    required this.numCircles,
    required this.index,
    this.circleSize = 20,
    this.circleColor = AppColors.black
  });

  final int numCircles;
  final int index;
  final double circleSize;
  final Color circleColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
              height: MediaQuery.of(context).size.height * .007,
            child: ListView.builder(
              shrinkWrap: true,
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN),
              itemCount: numCircles,
              itemBuilder: (context, currIndex) => 
                Container(
                        width: MediaQuery.of(context).size.width * .055,
                        decoration: BoxDecoration(
                          color: currIndex == index ? AppColors.mainAccent : AppColors.transparent,
                          borderRadius: BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING)),
                          border: Border.all(width: 1.4, color: AppColors.white),
                        ),
                      )
            )
          ),
        ]
      )
    );
  }
}