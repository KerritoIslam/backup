import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/eval.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/filter_tag.dart';
import 'package:mura/widgets/text_display.dart';

class EvalFilterHead extends StatelessWidget {
  const EvalFilterHead(
      {super.key,
      this.onSelectFilter,
      this.selectedFilter,
      required this.evals,
      required this.userInfo});

  final Function(String selectedFilter, Map<String, dynamic> rawData)? onSelectFilter;
  final UserInfo userInfo;
  final String? selectedFilter;
  final List<Eval> evals;

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);
    return DatabaseWidget(
      databaseCall: database.getUserVisitedDocument(userInfo.userId),
      showLoading: false ,
      pageGenerator: (rawdata) => SizedBox(
      width: MediaQuery.of(context).size.width,
      height: Dimensions.TABBAR_HEIGHT,
      child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
          child: Row(
            children: [
              AppLanguage.stack,
              AppLanguage.helpful,
              AppLanguage.leanRating,
              AppLanguage.comments,
            ]
                .map((filter) => FilterTag(
                    title: filter,
                    badge: _getBedgeWidgetByFilter(filter, rawdata),
                    selected: selectedFilter == filter,
                    hasNewContent: _hasNewContent(filter, rawdata),
                    onTap: () => onSelectFilter?.call(filter, rawdata)))
                .toList(),
          )),
      ),
      downloadMethod: DownloadMethod.stream);
  }

  Widget _getBedgeWidgetByFilter(String filter, Map<String, dynamic> rawData) {
    List<Eval> eval = userInfo.evals ?? [];
    int number = 0;
    switch (filter) {
      case AppLanguage.stack:
        List visitedStack = rawData[AppLanguage.stack] ?? [];
        final newList = eval.where((eval) {
          int index = visitedStack.indexWhere((element) => element[AppConstants.id] == eval.id);
          if (index != -1) {
            final visitedCount = visitedStack[index][AppConstants.post];
            final currentCount = eval.posts?.length ?? 0;
            if (visitedCount == 0 && currentCount > 0) {
              return true;
            }
          }
          return false;
        });
        if (newList.isEmpty) {
          number = evals.length;
        } else {
          number = newList.length;
        }
        break;
      case AppLanguage.leanRating:
        List visitedRating = rawData[AppLanguage.leanRating] ?? [];
        final newList = eval.where((element) => !visitedRating.contains(element.id));
        if (newList.isEmpty) {
          number = evals.length;
        } else {
          number = newList.length;
        }
        break;
      case AppLanguage.helpful:
        List visitedHelpful = rawData[AppLanguage.helpful] ?? [];
        final helpfulPosts = <String>[];
        for (var eval in eval) {
          final evalhelpful = eval.posts
                ?.where((post) => post.helpful?.isNotEmpty ?? false)
                .map((e) => "${e.id}") ?? [];
          if (evalhelpful.isNotEmpty) {
            helpfulPosts.addAll(evalhelpful);
          }
        }
        final newList = helpfulPosts.where((element) => !visitedHelpful.contains(element));
        if (newList.isEmpty) {
          number = helpfulPosts.length;
        } else {
          number = newList.length;
        }
        break;
      case AppLanguage.comments:
        List visitedComments = rawData[AppLanguage.comments] ?? [];
        final commentsPost = <String>[];
        for (var eval in eval) {
          final evalComments = eval.posts?.sublist(1).map((e) => "${e.id}") ?? [];
          if (evalComments.isNotEmpty) {
            commentsPost.addAll(evalComments);
          }
        }
        final newList = commentsPost.where((element) => !visitedComments.contains(element));
        if (newList.isEmpty) {
          number = commentsPost.length;
        } else {
          number = newList.length;
        }
        break;
    }
    return TextDisplay(
      text: "$number",
      fontColor: FontColor.white,
      fontSize: FontSize.mainTabTitle,
      fontWeight: FontWeight.bold,
    );
  }
  
  bool _hasNewContent(String filter, Map<String, dynamic> rawData) {
    List<Eval> eval = userInfo.evals ?? [];
    switch (filter) {
      case AppLanguage.stack:
        List visitedStack = rawData[AppLanguage.stack] ?? [];
        final newList = eval.where((eval) {
          int index = visitedStack.indexWhere((element) => element[AppConstants.id] == eval.id);
          if (index != -1) {
            final visitedCount = visitedStack[index][AppConstants.post];
            final currentCount = eval.posts?.length ?? 0;
            if (visitedCount == 0 && currentCount > 0) {
              return true;
            }
          }
          return false;
        });
        return newList.isNotEmpty;
      case AppLanguage.leanRating:
        List visitedRating = rawData[AppLanguage.leanRating] ?? [];
        final newList = eval.where((element) => !visitedRating.contains(element.id));
        return newList.isNotEmpty;
      case AppLanguage.helpful:
        List visitedHelpful = rawData[AppLanguage.helpful] ?? [];
        final helpfulPosts = <String>[];
        for (var eval in eval) {
          final evalhelpful = eval.posts
                ?.where((post) => post.helpful?.isNotEmpty ?? false)
                .map((e) => "${e.id}") ?? [];
          if (evalhelpful.isNotEmpty) {
            helpfulPosts.addAll(evalhelpful);
          }
        }
        final newList = helpfulPosts.where((element) => !visitedHelpful.contains(element));
        return newList.isNotEmpty;
      case AppLanguage.comments:
        List visitedComments = rawData[AppLanguage.comments] ?? [];
        final commentsPost = <String>[];
        for (var eval in eval) {
          final evalComments = eval.posts?.sublist(1).map((e) => "${e.id}") ?? [];
          if (evalComments.isNotEmpty) {
            commentsPost.addAll(evalComments);
          }
        }
        final newList = commentsPost.where((element) => !visitedComments.contains(element));
        return newList.isNotEmpty;
    }
    return false;
  }
}
