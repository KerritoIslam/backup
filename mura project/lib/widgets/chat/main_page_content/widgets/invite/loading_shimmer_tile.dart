import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:shimmer/shimmer.dart';

class LoadingShimmerListtiles extends StatelessWidget {
  final int count;
  final double tralingWidth;
  const LoadingShimmerListtiles({required this.count, super.key, this.tralingWidth = 70});

  @override
  Widget build(BuildContext context) {
    if (count == 0) return SizedBox.shrink();
    if (count == 1) {
      return _simmerTile();
    } else {
      return ListView(children: List<Widget>.generate(count, (index) => _simmerTile()));
    }
  }

  SectionContainer _simmerTile() => SectionContainer(
        height: Dimensions.LIST_TILE_HEIGHT,
        rounding: BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING),
        child: ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
          title: _shimmerContainer(
            height: 20,
            width: 185,
            borderRadius: Dimensions.SMALL_CARD_ROUNDING,
          ),
          leading: _shimmerContainer(
            height: Dimensions.SMALL_AVATAR_HEIGHT,
            width: Dimensions.SMALL_AVATAR_HEIGHT,
            borderRadius: Dimensions.CARD_ROUNDING,
          ),
          trailing: _shimmerContainer(
            height: 25,
            width: tralingWidth,
            borderRadius: Dimensions.SMALL_CARD_ROUNDING,
          ),
        ),
      );

  Widget _shimmerContainer({
    required double height,
    required double width,
    required double borderRadius,
  }) {
    return Shimmer.fromColors(
      baseColor: AppColors.feinterDark.withOpacity(0.5),
      highlightColor: AppColors.feinterDark.withOpacity(0.3),
      period: Duration(milliseconds: 3000),
      child: SizedBox(
        height: height,
        width: width,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: Container(
            color: AppColors.feinterDark,
          ),
        ),
      ),
    );
  }
}
