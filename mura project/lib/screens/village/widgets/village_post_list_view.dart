import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/pagination.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/screens/village/filter_list_enum.dart';
import 'package:mura/screens/village/widgets/village_card/village_card.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/text_display.dart';

class VillagePostListView extends StatelessWidget {
  const VillagePostListView(
      {super.key,
      required this.selectedFiltersNotifier,
      required this.database,
      required this.scrollController,
      required this.isGridNotifier,
      required this.hutPaginationService,
      required this.feedPaginationService,
      required this.currentUserId});

  final PaginationService feedPaginationService;
  final PaginationService hutPaginationService;
  final ValueNotifier<ListFilter?> selectedFiltersNotifier;
  final ValueNotifier<bool> isGridNotifier;
  final ScrollController scrollController;
  final Database database;
  final String currentUserId;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: selectedFiltersNotifier,
      builder: (context, selectedFilter, _) => Stack(
          children: [
            Visibility(
              visible: selectedFilter == ListFilter.hut,
               child: InfiniteScrollListGridToggelView<Map<String, dynamic>>(
                paginationService: hutPaginationService,
                isGridNotifier: isGridNotifier,
                scrollController: scrollController,
                assignId: true,
                emptyListWidget: _noPostListMessage(context),
                itemBuilder: (postData, index, _) => VillagePostCard(
                    post: VillagePost.fromMap(postData),
                    currentUserId: currentUserId,
                    isStarredTab: selectedFiltersNotifier.value == ListFilter.starred,
                    filterByDate: (dateTime) => _setDateFilter(context, dateTime),
                    filterByUserId: (userId, name) {},
                    database: database,
                    isGrid: isGridNotifier.value)),
             ),
            Visibility(
              visible: selectedFilter != ListFilter.hut,
              child: InfiniteScrollListGridToggelView<Map<String, dynamic>>(
                paginationService: feedPaginationService,
                isGridNotifier: isGridNotifier,
                assignId: true,
                scrollController: scrollController,
                emptyListWidget: _noPostListMessage(context),
                itemBuilder: (postInfo, index, _) => _villageCard(context,
                    feed: VillageFeed.fromMap(postInfo), isGrid: isGridNotifier.value)),
            )
          ],
         ),
    );
  }

  Widget _noPostListMessage(BuildContext context) => Column(
        children: [
          SizedBox(height: MediaQuery.sizeOf(context).height * 0.13),
          TextDisplay(
              text: _getEmptyTextMessage,
              fontSize: FontSize.xlarge,
              textAlign: TextAlign.center,
              fontWeight: FontWeight.bold),
          if (selectedFiltersNotifier.value == null)
            TextDisplay(
              text: AppLanguage.believeOtherVillagersToSeeTheirPosts,
              fontSize: FontSize.large,
              textAlign: TextAlign.center,
              fontWeight: FontWeight.w600),
        ],
      );

  Widget _villageCard(BuildContext context, {required VillageFeed feed, bool isGrid = false}) => DatabaseWidget(
        databaseCall: database.getVillagePostStream(postId: "${feed.author}${AppConstants.databaseAddressDelimeter}${feed.id}"),
        downloadMethod: DownloadMethod.stream,
        pageGenerator: (Map<String, dynamic> postData) {
          if (postData.isEmpty) return SizedBox.shrink();
          VillagePost post = VillagePost.fromMap(postData);
          post.id = feed.id;
          post.isStarred = feed.isStarred;
          if (!post.isUploaded || post.hasError) {
            return SizedBox.shrink();
          }
          return VillagePostCard(
            post: post,
            currentUserId: currentUserId,
            isStarredTab: selectedFiltersNotifier.value == ListFilter.starred,
            filterByDate: (dateTime) => _setDateFilter(context, dateTime),
            filterByUserId: (userId, name) => _setUserFilter(context, userId, name),
            database: database,
            isGrid: isGrid);
        });
  String get _getEmptyTextMessage {
    switch (selectedFiltersNotifier.value) {
      case ListFilter.hut:
        return AppLanguage.haventWrittenFirstPost;
      case ListFilter.starred:
        return AppLanguage.yourStarredPostsAppearHere;
      default:
        return AppLanguage.noPostYet;
    }
  }

  void _setUserFilter(BuildContext context, String userId, String name) {
    if (userId == currentUserId) {
      selectedFiltersNotifier.value = ListFilter.hut;
      return;
    }
    selectedFiltersNotifier.value = null;
    AppMethods.showToast(context, message: "Filtered for $name");
    final initialQuery = feedPaginationService.query;
    feedPaginationService.didChangeDependencies(initialQuery.where(AppConstants.author, isEqualTo: userId));
  }

  void _setDateFilter(BuildContext context, DateTime dateTime) {
    selectedFiltersNotifier.value = null;
    AppMethods.showToast(context,
        message: "Filtered for ${dateTime.chatFormattedWithoutTime}");
    final initialQuery = feedPaginationService.query;
    feedPaginationService.didChangeDependencies(initialQuery
        .where(AppConstants.utcDateTime,
            isGreaterThanOrEqualTo:
                DateTime(dateTime.year, dateTime.month, dateTime.day))
        .where(AppConstants.utcDateTime,
            isLessThan:
                DateTime(dateTime.year, dateTime.month, dateTime.day + 1)));
  }
}