import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/village_search/village_search.dart';

class SearchIcon extends StatelessWidget {
  const SearchIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
        height: MediaQuery.of(context).size.width * .1,
        child: FloatingActionButton(
            backgroundColor: AppColors.mainAccent,
            child: Icon(Icons.search, size: 25, color: AppColors.white),
            onPressed: () =>
                AppDialog.glassDialog(context, fullScreen: true, useSafeArea: false, roundBottom: false, content: VillageSearch())));
  }
}
