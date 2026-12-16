import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/pagination.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/screens/village/filter_list_enum.dart';
import 'package:mura/widgets/filter_tag.dart';

class VillagePostFilterRow extends StatelessWidget {
  const VillagePostFilterRow(
      {super.key,
      required this.selectedFiltersNotifier,
      required this.isGridNotifier,
      required this.feedPaginationService});

  final ValueNotifier<ListFilter?> selectedFiltersNotifier;
  final PaginationService feedPaginationService;
  // final PaginationService hutPaginationService;
  final ValueNotifier<bool> isGridNotifier;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: Dimensions.TABBAR_HEIGHT,
      margin: EdgeInsets.only(top: Dimensions.NORMAL_MARGIN),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
              child: Row(
                children: ListFilter.values
                    .map<Widget>((filter) => ValueListenableBuilder(
                        valueListenable: selectedFiltersNotifier,
                        builder: (context, value, child) => FilterTag(
                            title: _getTitleByFilter(filter),
                            badge: _getBedgeWidgetByFilter(filter),
                            selected: _getSelectedByFilter(filter),
                            onTap: () => _filterOnTap(filter))))
                    .toList(),
              )),
          ValueListenableBuilder<bool>(
            valueListenable: isGridNotifier,
            builder: (context, value, child) => Padding(
                  padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
                  child: IconButton(
                      onPressed: () {
                        isGridNotifier.value = !isGridNotifier.value;
                      },
                      padding: EdgeInsets.zero,
                      icon: Icon((!value) ? Icons.grid_view_rounded : Icons.list,
                        size: (!value) ? null : Dimensions.MEDIUM_ICON_SIZE)),
                )),
        ],
      ),
    );
  }

  Widget _getBedgeWidgetByFilter(ListFilter filter) {
    bool isStar = _getSelectedByFilter(ListFilter.starred);
    switch (filter) {
      case ListFilter.starred:
        return Icon(Icons.star_rounded, color: isStar ? AppColors.secondaryAccent :AppColors.white);
      case ListFilter.hut:
        return Image.asset(Assets.hut, color: Colors.white, width: Dimensions.SMALL_ICON_SIZE,height: Dimensions.SMALL_ICON_SIZE);
    }
  }

  String _getTitleByFilter(ListFilter filter) {
    switch (filter) {
      case ListFilter.starred:
        return AppLanguage.starred;
      case ListFilter.hut:
        return AppLanguage.hut;
    }
  }

  bool _getSelectedByFilter(ListFilter filter) =>
      selectedFiltersNotifier.value == filter;

  void _filterOnTap(ListFilter filter) {
    if (_getSelectedByFilter(filter)) {
      selectedFiltersNotifier.value = null;
    } else {
      selectedFiltersNotifier.value = filter;
    }
    final initialQuery = feedPaginationService.query;
    switch (selectedFiltersNotifier.value) {
      case ListFilter.starred:
        feedPaginationService.didChangeDependencies(initialQuery.where(AppConstants.isStarred, isEqualTo: true));
        break;
      case ListFilter.hut:
        break;
      default:
        feedPaginationService.didChangeDependencies(null);
    }
  }
}