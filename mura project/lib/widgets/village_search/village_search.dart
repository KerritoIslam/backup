import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/pagination.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/invite/widgets/search_text_field.dart';
import 'package:mura/widgets/pages.dart';
import 'package:mura/widgets/village_search/widgets/bottom_search_icons.dart';
import 'package:mura/widgets/village_search/widgets/village_search_list.dart';
import 'package:mura/extensions/string.dart';

enum SearchType {
  all,
  business,
  expert,
  family,
  individual,
  trainer
}

class VillageSearch extends StatefulWidget {
  const VillageSearch({super.key});

  @override
  State<VillageSearch> createState() => _VillageSearchState();
}

class _VillageSearchState extends State<VillageSearch> {
  String query = "";
  bool isFullScreen = true;
  SearchType currSearchType = SearchType.all;
  String hint = "Search ${AppLanguage.muraChatTitle}";
  late Database database;
  bool canExit = false;
  late final PaginationService _villageSearchPagination;

  @override
  void initState() {
    database = Database();
    _villageSearchPagination = PaginationService(
      query: database.searchUsers(name: query, accountType: _getUserSearchType),
      itemsPerPage: 30);
    super.initState();
  }

  @override
  void dispose() {
    _villageSearchPagination.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);

    return Listener(
      onPointerMove: (event) {
        if (event.delta.dy > 5) {
          if (canExit) {
            Navigator.pop(context);
          } else {
            canExit = true;
            Future.delayed(Duration(seconds: 5), () => canExit = false);
          }
        }
      },
      child: BasePage(
        hasAppBar: false,
        noBackground: true,
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                    width: 60,
                    height: 6,
                    color: AppColors.white),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: Dimensions.XLARGE_MARGIN, vertical: Dimensions.NORMAL_MARGIN).copyWith(top: Dimensions.SLIM_MARGIN),
                    child: SearchTextField(
                      hinttext: hint,
                      onSearch: _searchExpert,
                    ),
                  ),
                  Expanded(
                    flex: 6,
                    child: VillageSearchList(
                      villageSearchPagination: _villageSearchPagination,
                      currentUserInfoStream: database.getUserInfoStream(userId: userModel.userId),
                    )
                  ),
                ]
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: BottomSearchIcons(
                  currSearchType: currSearchType,
                  iconSize: Dimensions.NORMAL_ICON_SIZE,
                  onTapSearchType: onTapSearchType
                ),
              )
            ]
          ),
        )
      ),
    );
  }

  void _searchExpert(String query) {
    this.query = query;
    _villageSearchPagination.didChangeDependencies(database.searchUsers(name: query, accountType: _getUserSearchType));
  }

  void onTapSearchType(SearchType searchType) => setState(() {
      if (searchType == currSearchType) {
        currSearchType = SearchType.all;
      } else {
        currSearchType = searchType;
      }
      _searchExpert(query);
    });

  String get _getUserSearchType {
    hint = "Search ";
    switch(currSearchType) {
      case SearchType.all:
        hint += AppLanguage.muraChatTitle;
        return "";
      case SearchType.business:
        hint += AppLanguage.business.plural;
        return AppConstants.business;
      case SearchType.expert:
        hint += AppLanguage.expert.plural;
        return AppConstants.expert;
      case SearchType.family:
        hint += AppLanguage.family.plural;
        return AppConstants.family;
      case SearchType.individual:
        hint += AppLanguage.individual.plural;
        return AppConstants.individual;
      case SearchType.trainer:
        hint += AppLanguage.trainer.plural;
        return AppConstants.trainer;
    }
  }
}
