import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/pagination.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/village/filter_list_enum.dart';
import 'package:mura/screens/village/widgets/village_post_filter_row.dart';
import 'package:mura/screens/village/widgets/village_post_input/village_post_input.dart';
import 'package:mura/screens/village/widgets/search_icon/widgets/search_icon_drag_target.dart';
import 'package:mura/screens/village/widgets/search_icon/widgets/search_icon_draggable.dart';
import 'package:mura/screens/village/widgets/village_post_list_view.dart';
import 'package:mura/widgets/pages.dart';
import 'package:mura/widgets/popups/info_series_popup.dart';

class Village extends StatefulWidget {
  const Village({super.key, required this.userId, this.initialIndex});
  final String userId;
  final int? initialIndex;

  @override
  State<Village> createState() => _VillageState();
}

class _VillageState extends State<Village> with SingleTickerProviderStateMixin {
  final Completer<void> _viewBuiltCompleter = Completer<void>();

  late Database database;
  late UserInfo currentUserInfo;
  bool viewHasLoaded = false;
  bool villagePopUp = false;
  bool villageCheck = false;
  bool databaseDownloadCheck = false;
  late final ScrollController scrollController;
  Alignment searchAlignment = Alignment.bottomLeft;

  late final ValueNotifier<ListFilter?> _selectedFiltersNotifier;
  late final ValueNotifier<bool> _isGridNotifier;
  late final PaginationService _hutPaginationService;
  late final PaginationService _feedPaginationService;

  _loadPage() {
    database = Database(userId: widget.userId);
    scrollController = ScrollController();
    _selectedFiltersNotifier = ValueNotifier<ListFilter?>(null);
    _isGridNotifier = ValueNotifier<bool>(false);
    _hutPaginationService = PaginationService(
      query: database.getVillageHut(queryFilter: (collection) => collection.orderBy(AppConstants.utcDateTime, descending: true)),
      itemsPerPage: 20);
    _feedPaginationService = PaginationService(
      query: database.getVillageFeed(queryFilter: (collection) => collection.orderBy(AppConstants.utcDateTime, descending: true)),
      itemsPerPage: 20);
    currentUserInfo = UserInfo();
  }

  @override
  void initState() {
    _loadPage();
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _viewBuiltCompleter.complete());
  }

  @override
  void dispose() {
    scrollController.dispose();
    _hutPaginationService.dispose();
    _feedPaginationService.dispose();
    _isGridNotifier.dispose();
    _selectedFiltersNotifier.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    _viewBuiltCompleter.future.then((_) async {
      if (!viewHasLoaded) {
        viewHasLoaded = true;
        await Future.delayed(AppConstants.reverseAction);

        if (!databaseDownloadCheck) {
          currentUserInfo = UserInfo();

          databaseDownloadCheck = true;
          final snapshot =
              await database.downloadUserInfo(userId: widget.userId);
          currentUserInfo = UserInfo.fromSnapshot(snapshot);
          Future.delayed(Duration(seconds: 0), () {
            villageCheck = currentUserInfo.infoSeries?.village ?? false;
            if (!villageCheck && !villagePopUp) {
              villagePopUp = true;
              InfoSeriesPopup.showVillagePopUp(
                  context, currentUserInfo, database);
            }
          });
        }
      }
    });
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    return Stack(
      children: [
        BasePage(
          title: AppLanguage.village,
          leftAction: LeftAction.back,
          rightAction: RightAction.notifications,
          onAppbarTap: () => scrollController.animateTo(0,
              duration:  AppConstants.animationDuration, curve: Curves.easeIn),
        child: Column(
            children: [
              if (currentUserInfo.checklist != null)
                VillagePostInput(
                  controller: scrollController,
                  userId: widget.userId,
                  checklist: currentUserInfo.checklist!,
                ),
              VillagePostFilterRow(
                  isGridNotifier: _isGridNotifier,
                  feedPaginationService: _feedPaginationService,
                  selectedFiltersNotifier: _selectedFiltersNotifier),
              Expanded(
                child: VillagePostListView(
                  hutPaginationService: _hutPaginationService,
                  feedPaginationService: _feedPaginationService,
                  isGridNotifier: _isGridNotifier,
                  scrollController: scrollController,
                  database: database,
                  currentUserId: userModel.userId,
                  selectedFiltersNotifier: _selectedFiltersNotifier,
                ))
            ],
          ),
        ),
        _searchIconDropTarget(Alignment.bottomLeft),
        _searchIconDropTarget(Alignment.bottomCenter),
        _searchIconDropTarget(Alignment.bottomRight),
        SearchIconDraggable(alignment: searchAlignment),
      ],
    );
  }

  Widget _searchIconDropTarget(Alignment alignment) => SearchIconDragTarget(
      alignment: alignment,
      onDrop: (Alignment alignment) => setState(() => searchAlignment = alignment));
}
