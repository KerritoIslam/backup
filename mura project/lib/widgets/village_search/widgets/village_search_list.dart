import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mura/controllers/firebase/pagination.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/village_search/widgets/search_user_card.dart';

class VillageSearchList extends StatelessWidget {
  const VillageSearchList({
    super.key,
    required this.currentUserInfoStream,
    required this.villageSearchPagination,
  });

  final PaginationService villageSearchPagination;
  final Stream<DocumentSnapshot> currentUserInfoStream;

  @override
  Widget build(BuildContext context) {
    return DatabaseWidget(
      databaseCall: currentUserInfoStream,
      pageGenerator: (rawData) {
        UserInfo currentUsersInfo = rawData.isNotEmpty ? UserInfo.fromMap(rawData) : UserInfo();
        return InfiniteScrollListView<Map<String, dynamic>>(
          paginationService: villageSearchPagination,
          emptyListWidget: _noResultFound,
          assignId: true,
          itemBuilder: (data, index, dataList) {
            // ========================================================================
            // Temperart to be removed in production after cleaning the database
            // ========================================================================
            List<String> userUids = [
              'CQzClqT6DqXdpFsXo6cls6CPRJ43',
              'gJW7ZJzxoAan9Ktc1CwQOwsTlRA3',
              'nXRKOqSItNX8MceuZS78JdtZ5UU2',
              'qV3g2wXfEEhskYScppfzdxa9rLd2',
              '2U4oXzq64Mhxbv9eFOG8zzFyV3D3',
              '9wQ25jxn9DTQJx72czAOfncI1R52',
              'OGnnZgRs1cM31dOW6bOtWyHAKRQ2',
              'QicuSm6yQUdYsUqrQFbIEpZL9n72',
              'l833v5xPKLZ2DHRSw57jM63npuH2',
              '6b1KWuewIUSRYgrVIxfsBfZ6S8p2',
              'yPoZVvMZmccRUT62u49t1GbpYFG3',
              '7Wk66VJHnoWuk7FbYEuyLLNvcyK2',
              'k1opzD1RE5ejbjaFKUbgVOZw3qq2',
            ];
            if (!userUids.contains(data[AppConstants.id])) {
              return const SizedBox.shrink();
            }
            // ========================================================================
            // Temperart to be removed in production after cleaning the database
            // ========================================================================
            return SearchUserCard(
              cardUserInfo: UserInfo.fromMap(data, userId: data[AppConstants.id]),
              iconSize: Dimensions.NORMAL_ICON_SIZE,
              currentUsersInfo: currentUsersInfo);
          });
      },
      downloadMethod: DownloadMethod.stream);
  }

  Widget get _noResultFound {
    return Column(
      children: const [
        Space(spacing: Spacing.xxxlarge,),
        Space(spacing: Spacing.xxxlarge,),
        Space(spacing: Spacing.xxxlarge,),
        TextDisplay(
          text: AppLanguage.noResultFound,
          fontColor: FontColor.deepBlue,
          fontSize: FontSize.large,
          fontWeight: FontWeight.bold,
        ),
        Spacer()
      ],
    );
  }
}