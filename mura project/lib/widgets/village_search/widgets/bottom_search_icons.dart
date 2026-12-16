import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/village_search/village_search.dart';

class BottomSearchIcons extends StatelessWidget {
  const BottomSearchIcons({
    super.key,
    required this.currSearchType,
    required this.iconSize,
    required this.onTapSearchType
  });

  final SearchType currSearchType;
  final double iconSize;
  final Function(SearchType) onTapSearchType;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      border: Border.all(color: AppColors.transparent, width: 0),
      rounding: BorderRadius.zero,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _icon(icon: Icons.location_city_rounded, searchType: SearchType.business),
          _icon(icon: Icons.school_rounded, searchType: SearchType.expert),
          _icon(icon: Icons.family_restroom_rounded, searchType: SearchType.family),
          _icon(icon: Icons.person_rounded, searchType: SearchType.individual),
          _icon(icon: Icons.fitness_center_rounded, searchType: SearchType.trainer),
        ],
      )
    );
  }

   Widget _icon({IconData? icon, required SearchType searchType}) {
    bool isSelected = searchType == currSearchType;
    return TappableContainer(
      padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
      color: isSelected ? AppColors.white : AppColors.transparent,
      child: Icon(icon,
          size: iconSize,
          color: AppColors.white,
          shadows: const [
                BoxShadow(
                  color: Colors.black54,
                  spreadRadius: 2,
                  blurRadius: 1,
                  offset: Offset(0, 1)
                ),
              ],
            ),
      onTap: () => onTapSearchType(searchType)
    );
  }
}