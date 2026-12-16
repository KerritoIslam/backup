import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/assets.dart';

class Eval {
  String author;
  List<EvalPost>? posts;
  Rating rating;
  String? id;

  Eval({required this.author, this.posts, required this.rating, this.id}) {
    id = id ?? "$author${AppConstants.databaseAddressDelimeter}${TimeStamp.now().forID}";
    posts = posts ?? [];
  }

  factory Eval.fromMap(Map<String, dynamic> json) {
    return Eval(
        author: json[AppConstants.author] ?? "",
        posts: ((json[AppConstants.posts] ?? []) as List).map((e) => EvalPost.fromMap(e)).toList(),
        rating: ratingFromString(json[AppConstants.rating] ?? ""),
        id: json[AppConstants.id]);
  }

  Map<String, dynamic> toMap() {
    final evalPost = posts?.map<Map<String, dynamic>>((e) => e.toMap()).toList() ?? [];
    return {
      AppConstants.author: author,
      AppConstants.posts: evalPost,
      AppConstants.rating: stringFromRating(rating),
      AppConstants.id: id,
    };
  }

  bool addRemoveHelpful(String? userId, String evalPostId, {bool isAdd = true}) {
    if (userId == null) return false;
    EvalPost? evalPost = posts?.firstWhere((e) => e.id == evalPostId);
    if (evalPost == null) return false;
    evalPost.helpful = evalPost.helpful ?? [];
    if (evalPost.helpful?.contains(userId) ?? false) {
      return evalPost.helpful?.remove(userId) ?? false;
    }
    evalPost.helpful?.add(userId);
    return true;
  }

  void addEvalPost({required String content, required String programId, required String programTitle}) {
    posts!.add(EvalPost(
        id: TimeStamp.now().forID,
        content: content,
        programId: programId,
        programTitle: programTitle,
        datetime: TimeStamp.now()));
  }

  
  bool updateEvalPost({required EvalPost evalPost}) {
    if (posts != null) {
      int postIndex = posts!.indexWhere((post) => post.id == evalPost.id);
      if (postIndex != -1) {
        posts?[postIndex] = evalPost;
        return true;
      }
    }
    return false;
  }

  String? get ratingImage {
    switch (rating) {
      case Rating.positive:
        return Assets.positive;
      case Rating.leanPositive:
        return Assets.lean_positive;
      case Rating.neutral:
        return Assets.neutral;
      case Rating.leanNegative:
        return Assets.lean_negative;
      case Rating.negative:
        return Assets.negative;
      case Rating.none:
        return null;
    }
  }

  static String stringFromRating(Rating? rating) {
    switch (rating) {
      case Rating.negative:
        return AppConstants.negative;
      case Rating.leanNegative:
        return AppConstants.leanNegative;
      case Rating.neutral:
        return AppConstants.neutral;
      case Rating.leanPositive:
        return AppConstants.leanPositive;
      case Rating.positive:
        return AppConstants.positive;
      default:
        return AppConstants.neutral;
    }
  }

  static Rating ratingFromString(String constant) {
    switch (constant) {
      case AppConstants.negative:
        return Rating.negative;
      case AppConstants.leanNegative:
        return Rating.leanNegative;
      case AppConstants.neutral:
        return Rating.neutral;
      case AppConstants.leanPositive:
        return Rating.leanPositive;
      case AppConstants.positive:
        return Rating.positive;
      default:
        return Rating.neutral;
    }
  }

  int? get ratingAsInt {
    switch (rating) {
      case Rating.negative:
        return 1;
      case Rating.leanNegative:
        return 2;
      case Rating.neutral:
        return 3;
      case Rating.leanPositive:
        return 4;
      case Rating.positive:
        return 5;
      case Rating.none:
        return null;
    }
  }
}

class EvalPost {
  EvalPost(
      {required this.content,
      required this.programId,
      required this.programTitle,
      required this.datetime,
      this.helpful,
      this.id});

  String content;
  String programId;
  String programTitle;
  DateTime datetime;
  List<String>? helpful;
  String? id;

  factory EvalPost.fromMap(Map<String, dynamic> json) {
    return EvalPost(
        content: json[AppConstants.content] ?? "",
        programId: json[AppConstants.programId] ?? "",
        datetime: json[AppConstants.utcDateTime].toDate(),
        helpful: ((json[AppConstants.helpful] ?? []) as List).map((e) => e as String).toList(),
        id: json[AppConstants.id],
        programTitle: json[AppConstants.title] ?? "");
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.content: content,
      AppConstants.programId: programId,
      AppConstants.title: programTitle,
      AppConstants.utcDateTime: datetime,
      AppConstants.helpful: helpful,
      AppConstants.id: id
    };
  }

  String get helpfulCount => helpful?.length.toString() ?? "0";
}

enum Rating { negative, leanNegative, neutral, leanPositive, positive, none }
