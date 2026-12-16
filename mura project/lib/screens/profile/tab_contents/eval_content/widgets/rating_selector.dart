import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/screens/profile/tab_contents/eval_content/widgets/eval_rating.dart';

class RatingSelector extends StatelessWidget {
  const RatingSelector(
      {super.key, required this.selectedRating, required this.onTap});

  final String selectedRating;
  final Function(String) onTap;

  @override
  Widget build(BuildContext context) {
    final ratings = [
      Assets.negative,
      Assets.lean_negative,
      Assets.neutral,
      Assets.lean_positive,
      Assets.positive,
    ];
    return SizedBox(
      height: 40,
      child: Row(
          mainAxisAlignment: (selectedRating.isNotEmpty) ? MainAxisAlignment.start : MainAxisAlignment.spaceBetween,
          children: ratings
              .map((asset) => (selectedRating == asset)
                ? Expanded(
                    child: EvalRating(
                    onTap: () => onTap(asset),
                    selectedRating: selectedRating,
                    showPadding: false,
                    asset: asset
                  ))
                : EvalRating(
                  onTap: () => onTap(asset),
                  selectedRating: selectedRating,
                  showPadding: false,
                  asset: asset))
              .toList()),
    );
  }
}