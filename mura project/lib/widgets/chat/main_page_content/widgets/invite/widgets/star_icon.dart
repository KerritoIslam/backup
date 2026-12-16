import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';

class StarIcon extends StatelessWidget {
  const StarIcon({required Key key, required this.callBack}) : super(key: key);
  final Function() callBack;

  @override
  Widget build(BuildContext context) {
    bool filledStar = true;

    return StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) {
        return IconButton(
          onPressed: () {
            setState(() {
              filledStar = false;
            });
            callBack();
          },
          icon: Icon(
            filledStar ? Icons.star : Icons.star_border,
            color: AppColors.secondaryAccent ,
          ),
        );
      },
    );
  }
}
