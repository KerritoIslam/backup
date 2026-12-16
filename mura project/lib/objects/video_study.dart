import 'package:mura/extensions/string.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/study_cite.dart';

// Shared properties for both videos and studys
class VideoStudy {
  VideoStudy({
    this.id,
    required this.title,
    this.datetime,
    this.author = "",
    this.folderIds,
    this.isPrivate = false,
    this.isPublic = false,
    this.helpfulVotes,
    this.unHelpfulVotes,
    this.bcasts,
    this.faves,
    this.reports,
    this.views = 0,
  }) {
    folderIds = folderIds ?? [];
    helpfulVotes = helpfulVotes ?? [];
    unHelpfulVotes = unHelpfulVotes ?? [];
    bcasts = bcasts ?? [];
    faves = faves ?? [];
    reports = reports ?? [];
  }

  String? id;
  String title;
  DateTime? datetime;
  String author;
  List<String>? folderIds;
  bool isPrivate;
  bool isPublic;
  List<String>? helpfulVotes;
  List<String>? unHelpfulVotes;
  List<String>? bcasts;
  List<String>? faves;
  List<String>? reports;
  int views;
}

class Video extends VideoStudy {
  Video({
    super.id,
    required super.title,
    super.datetime,
    super.author = "",
    super.folderIds,
    super.isPrivate = false,
    super.isPublic = false,
    super.helpfulVotes,
    super.unHelpfulVotes,
    super.bcasts,
    super.faves,
    super.reports,
    this.accessibleTo,
    super.views = 0,
    required this.sourceUrl,
    required this.aspectRatio,
    this.thumbnail = "",
    this.description = "",
  }) {
    folderIds = folderIds ?? [];
    helpfulVotes = helpfulVotes ?? [];
    unHelpfulVotes = unHelpfulVotes ?? [];
    bcasts = bcasts ?? [];
    faves = faves ?? [];
    accessibleTo = accessibleTo ?? [];
    reports = reports ?? [];
  }

  String sourceUrl;
  double aspectRatio;
  List<String>? accessibleTo;
  String thumbnail;
  String description;

  factory Video.fromMap(Map<String, dynamic> json) {
    dynamic dateTimeJson = json[AppConstants.utcDateTime];
    List folderIdsList = json[AppConstants.folderIds] ?? [];
    List helpfulVotesList = json[AppConstants.helpfulVotes] ?? [];
    List unHelpfulVotesList = json[AppConstants.unHelpfulVotes] ?? [];
    List bcastsList = json[AppConstants.bcasts] ?? [];
    List favesList = json[AppConstants.faves] ?? [];
    List accessibleTo = json[AppConstants.accessibleTo] ?? [];
    List reportsList = json[AppConstants.reports] ?? [];
    return Video(
      id: json[AppConstants.id] ?? "",
      title: json[AppConstants.title] ?? "",
      datetime: dateTimeJson.runtimeType == DateTime
          ? dateTimeJson
          : dateTimeJson?.toDate(),
      author: json[AppConstants.author] ?? "",
      folderIds: folderIdsList.map((e) => e.toString()).toList(),
      isPrivate: json[AppConstants.isPrivate] ?? false,
      isPublic: json[AppConstants.isPublic] ?? false,
      helpfulVotes: helpfulVotesList.map((e) => e.toString()).toList(),
      unHelpfulVotes: unHelpfulVotesList.map((e) => e.toString()).toList(),
      bcasts: bcastsList.map((e) => e.toString()).toList(),
      faves: favesList.map((e) => e.toString()).toList(),
      reports: reportsList.map((e) => e.toString()).toList(),
      sourceUrl: json[AppConstants.sourceUrl] ?? "",
      aspectRatio: json[AppConstants.aspectRatio] ?? 16 / 9,
      views: json[AppConstants.views] ?? 0,
      thumbnail: json[AppConstants.thumbnail] ?? "",
      description: json[AppConstants.description] ?? "",
      accessibleTo: accessibleTo.map((e) => e.toString()).toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.id: id,
      AppConstants.title: title,
      AppConstants.utcDateTime: datetime,
      AppConstants.author: author,
      AppConstants.folderIds: folderIds,
      AppConstants.isPrivate: isPrivate,
      AppConstants.isPublic: isPublic,
      AppConstants.helpfulVotes: helpfulVotes,
      AppConstants.unHelpfulVotes: unHelpfulVotes,
      AppConstants.bcasts: bcasts,
      AppConstants.faves: faves,
      AppConstants.reports: reports,
      AppConstants.sourceUrl: sourceUrl,
      AppConstants.aspectRatio: aspectRatio,
      AppConstants.views: views,
      AppConstants.thumbnail: thumbnail,
      AppConstants.description: description,
    };
  }
}

enum StudyPostSecondaryTabType { paragraph, list, table, checklist }

class StudyPost extends VideoStudy {
  StudyPost(
      {super.id,
      required super.title,
      super.datetime,
      super.author = "",
      super.folderIds,
      super.isPrivate = false,
      super.isPublic = false,
      super.helpfulVotes,
      super.unHelpfulVotes,
      super.bcasts,
      super.faves,
      super.reports,
      super.views = 0,
      this.mainTabName = "",
      this.mainTabContent = "",
      this.mainTabContentBolded,
      this.mainTabContentUnderlined,
      this.mainTabContentTitled,
      this.mainTabContentItaliced,
      this.mainTabContentColoredRed,
      this.mainTabContentColoredYellow,
      this.mainTabContentColoredBlue,
      this.mainTabContentColoredGreen,
      this.mainTabContentColoredOrange,
      this.mainTabContentStriked,
      this.mainTabContentCites,
      this.secondaryTabName = "",
      this.secondaryTabParagraphName = "",
      this.secondaryTabListName = "",
      this.secondaryTabTableName = "",
      this.secondaryTabChecklistName = "",
      this.checklistUsersEntries,
      this.secondaryTabsTypes = const [],
      this.secondaryTabParagraphContent = "",
      this.secondaryTabListEntries,
      this.secondaryTabChecklistEntries,
      this.secondaryTabTableEntries,
      this.secondaryTabParagraphCites,
      this.recommendedStudys,
      this.avatar,
      this.shortDescription = "",
      this.isDraft = false,
      this.isOpenChat,
      this.citedByOthers}) {
    folderIds = folderIds ?? [];
    recommendedStudys = recommendedStudys ?? [];
    secondaryTabListEntries = secondaryTabListEntries ?? [[null, ""]];
    secondaryTabChecklistEntries = secondaryTabChecklistEntries ??
        [
          [null, "", false]
        ];
    secondaryTabTableEntries = secondaryTabTableEntries ??
        [
          ["", ""],
          ["", ""]
        ];
    secondaryTabParagraphCites = secondaryTabParagraphCites ?? [];
    mainTabContentBolded = mainTabContentBolded ?? [];
    mainTabContentUnderlined = mainTabContentUnderlined ?? [];
    mainTabContentTitled = mainTabContentTitled ?? [];
    mainTabContentItaliced = mainTabContentItaliced ?? [];
    mainTabContentColoredRed = mainTabContentColoredRed ?? [];
    mainTabContentColoredYellow = mainTabContentColoredYellow ?? [];
    mainTabContentColoredBlue = mainTabContentColoredBlue ?? [];
    mainTabContentColoredGreen = mainTabContentColoredGreen ?? [];
    mainTabContentColoredOrange = mainTabContentColoredOrange ?? [];
    mainTabContentStriked = mainTabContentStriked ?? [];
    mainTabContentCites = mainTabContentCites ?? [];
    citedByOthers = citedByOthers ?? [];
    reports = reports ?? [];
    checklistUsersEntries = checklistUsersEntries ?? {};
  }

  String mainTabName;
  String mainTabContent;
  List<int>? mainTabContentBolded;
  List<int>? mainTabContentUnderlined;
  List<int>? mainTabContentTitled;
  List<int>? mainTabContentItaliced;
  List<int>? mainTabContentColoredRed;
  List<int>? mainTabContentColoredYellow;
  List<int>? mainTabContentColoredBlue;
  List<int>? mainTabContentColoredGreen;
  List<int>? mainTabContentColoredOrange;
  List<int>? mainTabContentStriked;
  List<StudyCite>? mainTabContentCites;
  String secondaryTabName;
  String secondaryTabParagraphName;
  String secondaryTabListName;
  String secondaryTabTableName;
  String secondaryTabChecklistName;
  List<StudyPostSecondaryTabType> secondaryTabsTypes;
  String? secondaryTabParagraphContent;
  List<List<dynamic>>? secondaryTabListEntries;
  List<List<dynamic>>? secondaryTabChecklistEntries;
  Map<String, dynamic>? checklistUsersEntries;
  List<List<String>>? secondaryTabTableEntries;
  List<StudyCite>? secondaryTabParagraphCites;
  List<String>? recommendedStudys;
  String? avatar;
  String shortDescription;
  bool isDraft;
  bool? isOpenChat;
  List<String>? citedByOthers;

  factory StudyPost.fromMap(Map<String, dynamic> json) {
    dynamic dateTimeJson = json[AppConstants.utcDateTime];
    List folderIdsList = json[AppConstants.folderIds] ?? [];
    List helpfulVotesList = json[AppConstants.helpfulVotes] ?? [];
    List unHelpfulVotesList = json[AppConstants.unHelpfulVotes] ?? [];
    List bcastsList = json[AppConstants.bcasts] ?? [];
    List favesList = json[AppConstants.faves] ?? [];
    // List accessibleTo = json[AppConstants.accessibleTo] ?? [];
    Map<String, dynamic> tableMap =
        json[AppConstants.studySecondaryTabTableEntries] ?? {};
    Map<String, dynamic> checklistMap = json[AppConstants.studySecondaryTabChecklistEntries] ?? {};
    Map<String, dynamic> listMap = {};
    if (json[AppConstants.studySecondaryTabListEntries] is Map<String, dynamic>) {
      listMap = json[AppConstants.studySecondaryTabListEntries] as Map<String, dynamic>;
    }
    StudySecondaryTabTable tableObject = StudySecondaryTabTable.fromMap(tableMap);
    StudySecondaryTabChecklist checklistObject = StudySecondaryTabChecklist.fromMap(checklistMap);
    StudySecondaryTabList listObject = StudySecondaryTabList.fromMap(listMap);
    List recommendedStudysIdsList = json[AppConstants.recommendedStudys] ?? [];
    List mainTabContentBoldedList =
        json[AppConstants.studyMainTabContentBolded] ?? [];
    List mainTabContentUnderlinedList =
        json[AppConstants.studyMainTabContentUnderlined] ?? [];
    List mainTabContentTitledList =
        json[AppConstants.studyMainTabContentTitled] ?? [];
    List mainTabContentItalicedList =
        json[AppConstants.studyMainTabContentItaliced] ?? [];
    List mainTabContentColoredRedList =
        json[AppConstants.studyMainTabContentColoredRed] ?? [];
    List mainTabContentColoredYellowList =
        json[AppConstants.studyMainTabContentColoredYellow] ?? [];
    List mainTabContentColoredBlueList =
        json[AppConstants.studyMainTabContentColoredBlue] ?? [];
    List mainTabContentColoredGreenList =
        json[AppConstants.studyMainTabContentColoredGreen] ?? [];
    List mainTabContentColoredOrangeList =
        json[AppConstants.studyMainTabContentColoredOrange] ?? [];
    List mainTabContentStrikedList =
        json[AppConstants.studyMainTabContentStriked] ?? [];
    List mainTabContentCitesList =
        json[AppConstants.studyMainTabContentCites] ?? [];
    List secondaryTabParagraphCitesList =
        json[AppConstants.studySecondaryTabParagraphCites] ?? [];
    List citedByOthersList = json[AppConstants.citedByOthers] ?? [];
    List reportsList = json[AppConstants.reports] ?? [];
    List secondaryTabsTypes = json[AppConstants.studySecondaryTabsTypes] ?? [];
    return StudyPost(
      id: json[AppConstants.id],
      title: json[AppConstants.title] ?? "",
      datetime: dateTimeJson.runtimeType == DateTime
          ? dateTimeJson
          : json[AppConstants.utcDateTime]?.toDate(),
      author: json[AppConstants.author] ?? "",
      folderIds: folderIdsList.map((e) => e.toString()).toList(),
      isPrivate: json[AppConstants.isPrivate] ?? false,
      isPublic: json[AppConstants.isPublic] ?? false,
      helpfulVotes: helpfulVotesList.map((e) => e.toString()).toList(),
      unHelpfulVotes: unHelpfulVotesList.map((e) => e.toString()).toList(),
      bcasts: bcastsList.map((e) => e.toString()).toList(),
      faves: favesList.map((e) => e.toString()).toList(),
      views: json[AppConstants.views] ?? 0,
      mainTabName: json[AppConstants.studyMainTabName] ?? "",
      mainTabContent: json[AppConstants.studyMainTabContent] ?? "",
      mainTabContentBolded:
          mainTabContentBoldedList.map((e) => e as int).toList(),
      mainTabContentUnderlined:
          mainTabContentUnderlinedList.map((e) => e as int).toList(),
      mainTabContentTitled:
          mainTabContentTitledList.map((e) => e as int).toList(),
      mainTabContentItaliced:
          mainTabContentItalicedList.map((e) => e as int).toList(),
      mainTabContentColoredRed:
          mainTabContentColoredRedList.map((e) => e as int).toList(),
      mainTabContentColoredYellow:
          mainTabContentColoredYellowList.map((e) => e as int).toList(),
      mainTabContentColoredBlue:
          mainTabContentColoredBlueList.map((e) => e as int).toList(),
      mainTabContentColoredGreen:
          mainTabContentColoredGreenList.map((e) => e as int).toList(),
      mainTabContentColoredOrange:
          mainTabContentColoredOrangeList.map((e) => e as int).toList(),
      mainTabContentStriked:
          mainTabContentStrikedList.map((e) => e as int).toList(),
      mainTabContentCites:
          mainTabContentCitesList.map((e) => StudyCite.fromMap(e)).toList(),
      secondaryTabName: json[AppConstants.studySecondaryTabName] ?? "",
      secondaryTabParagraphName: json[AppConstants.studySecondaryTabParagraphName] ?? "",
      secondaryTabListName: json[AppConstants.studySecondaryTabListName] ?? "",
      secondaryTabTableName: json[AppConstants.studySecondaryTabTableName] ?? "",
      secondaryTabChecklistName: json[AppConstants.studySecondaryTabChecklistName] ?? "",
      secondaryTabsTypes: secondaryTabsTypes.map((e) => secondaryTabTypeFromString(e)).toList(),
      secondaryTabParagraphContent: json[AppConstants.studySecondaryTabParagraphContent] ?? "",
      secondaryTabListEntries: listObject.toList(),
      secondaryTabChecklistEntries: checklistObject.toList(),
      secondaryTabTableEntries: tableObject.toStringsList(),
      secondaryTabParagraphCites: secondaryTabParagraphCitesList
          .map((e) => StudyCite.fromMap(e))
          .toList(),
      avatar: json[AppConstants.avatar] ?? "",
      shortDescription: json[AppConstants.shortDescription] ?? "",
      isDraft: json[AppConstants.isDraft] ?? false,
      isOpenChat: json[AppConstants.isOpenChat] ?? false,
      recommendedStudys:
          recommendedStudysIdsList.map((e) => e.toString()).toList(),
      citedByOthers: citedByOthersList.map((e) => e.toString()).toList(),
      reports: reportsList.map((e) => e.toString()).toList(),
    );
  }

  Map<String, dynamic> toMap() {
    List<StudySecondaryTabTableRow> tableRowList =
        secondaryTabTableEntries!.map((e) => StudySecondaryTabTableRow(values: e)).toList();
    StudySecondaryTabTable table = StudySecondaryTabTable(rows: tableRowList);

    List<StudySecondaryTabChecklistRow> checklistRowList =
        secondaryTabChecklistEntries!.map((e) => StudySecondaryTabChecklistRow(values: e)).toList();
    StudySecondaryTabChecklist checklist = StudySecondaryTabChecklist(rows: checklistRowList);

    List<StudySecondaryTabListRow> listRowList =
        secondaryTabListEntries!.map((e) => StudySecondaryTabListRow(values: e)).toList();
    StudySecondaryTabList list = StudySecondaryTabList(rows: listRowList);

    return {
      AppConstants.id: id,
      AppConstants.title: title,
      AppConstants.utcDateTime: datetime,
      AppConstants.author: author,
      AppConstants.folderIds: folderIds,
      AppConstants.isPrivate: isPrivate,
      AppConstants.isPublic: isPublic,
      AppConstants.helpfulVotes: helpfulVotes,
      AppConstants.unHelpfulVotes: unHelpfulVotes,
      AppConstants.bcasts: bcasts,
      AppConstants.faves: faves,
      AppConstants.reports: reports,
      AppConstants.views: views,
      AppConstants.studyMainTabName: mainTabName,
      AppConstants.studyMainTabContent: mainTabContent,
      AppConstants.studyMainTabContentBolded: mainTabContentBolded,
      AppConstants.studyMainTabContentUnderlined: mainTabContentUnderlined,
      AppConstants.studyMainTabContentTitled: mainTabContentTitled,
      AppConstants.studyMainTabContentItaliced: mainTabContentItaliced,
      AppConstants.studyMainTabContentColoredRed: mainTabContentColoredRed,
      AppConstants.studyMainTabContentColoredYellow: mainTabContentColoredYellow,
      AppConstants.studyMainTabContentColoredBlue: mainTabContentColoredBlue,
      AppConstants.studyMainTabContentColoredGreen: mainTabContentColoredGreen,
      AppConstants.studyMainTabContentColoredOrange: mainTabContentColoredOrange,
      AppConstants.studyMainTabContentStriked: mainTabContentStriked,
      AppConstants.studyMainTabContentCites:
          mainTabContentCites!.map((e) => e.toMap()).toList(),
      AppConstants.studySecondaryTabName: secondaryTabName,
      AppConstants.studySecondaryTabParagraphName: secondaryTabParagraphName,
      AppConstants.studySecondaryTabListName: secondaryTabListName,
      AppConstants.studySecondaryTabChecklistName: secondaryTabChecklistName,
      AppConstants.studySecondaryTabTableName: secondaryTabTableName,
      AppConstants.studySecondaryTabsTypes: secondaryTabsTypes.map((e) => e.name).toList(),
      AppConstants.studySecondaryTabParagraphContent: secondaryTabParagraphContent,
      AppConstants.studySecondaryTabListEntries: list.toMap(),
      AppConstants.studySecondaryTabChecklistEntries: checklist.toMap(),
      AppConstants.studySecondaryTabTableEntries: table.toMap(),
      AppConstants.studySecondaryTabParagraphCites:
          secondaryTabParagraphCites!.map((e) => e.toMap()).toList(),
      AppConstants.avatar: avatar,
      AppConstants.shortDescription: shortDescription,
      AppConstants.isDraft: isDraft,
      AppConstants.isOpenChat: isOpenChat,
      AppConstants.recommendedStudys: recommendedStudys,
      AppConstants.citedByOthers: citedByOthers,
      AppConstants.studyChecklistUsersEntries: checklistUsersEntries,
    };
  }

  static StudyPostSecondaryTabType secondaryTabTypeFromString(String? type) {
    if (type == StudyPostSecondaryTabType.paragraph.name) {
      return StudyPostSecondaryTabType.paragraph;
    } else if (type == StudyPostSecondaryTabType.list.name) {
      return StudyPostSecondaryTabType.list;
    } else if (type == StudyPostSecondaryTabType.table.name) {
      return StudyPostSecondaryTabType.table;
    } else {
      return StudyPostSecondaryTabType.checklist;
    }
  }

  String? validate(List<String> selectedProgramIds) {
    if (title.isBlank) {
      return AppLanguage.noStudyTitleError;
    }

    if (avatar == null || avatar!.isEmpty) {
      return AppLanguage.noStudyCoverPhotoError;
    }
    if (mainTabName.isBlank) {
      return AppLanguage.noStudyRecipeTitleError;
    }
    if (mainTabContent.isBlank) {
      return AppLanguage.noStudyRecipeContentError;
    }
    if (secondaryTabsTypes.contains(StudyPostSecondaryTabType.list)) {
      if (secondaryTabListName.trim().isEmpty) {
        return AppLanguage.noStudyListTitleError;
      }
      if (secondaryTabListEntries!.isEmpty || secondaryTabListEntries![0][1].trim().isEmpty) {
        return AppLanguage.noStudyListContentError;
      }
    }

    if (secondaryTabsTypes.contains(StudyPostSecondaryTabType.checklist)) {
      if (secondaryTabChecklistName.trim().isEmpty) {
        return AppLanguage.noStudyChecklistTitleError;
      }
      if (secondaryTabChecklistEntries!.isEmpty || secondaryTabChecklistEntries![0][1].isEmpty) {
        return AppLanguage.noStudyChecklistContentError;
      }
    }
    if (secondaryTabsTypes.contains(StudyPostSecondaryTabType.paragraph)) {
      if (secondaryTabParagraphName.trim().isEmpty) {
        return AppLanguage.noStudyParagraphTitleError;
      }
      if (secondaryTabParagraphContent!.isEmpty) {
        return AppLanguage.noStudyParagraphContentError;
      }
    }
    if (secondaryTabsTypes.contains(StudyPostSecondaryTabType.table)) {
      if (secondaryTabTableName.trim().isEmpty) {
        return AppLanguage.noStudyTableTitleError;
      }
      if (secondaryTabTableEntries!.isEmpty ||
          secondaryTabTableEntries!
              .every((element) => element.every((element) => element.isBlank))) {
        return AppLanguage.noStudyTableContentError;
      }
    }
    if (isOpenChat == null) {
      return AppLanguage.noResponseTypeError;
    }
    if (!isPrivate && !isPublic && selectedProgramIds.isEmpty) {
      return AppLanguage.readableByError;
    }
    return null;
  }

  bool get hasReferences =>
      (mainTabContentCites! + secondaryTabParagraphCites!).isNotEmpty;
}

class StudySecondaryTabTable {
  StudySecondaryTabTable({
    this.rows,
  }) {
    rows = rows ?? [StudySecondaryTabTableRow(), StudySecondaryTabTableRow()];
  }
  List<StudySecondaryTabTableRow>? rows;

  factory StudySecondaryTabTable.fromMap(Map<String, dynamic> json) {
    List rowsList = json[AppConstants.rows] ?? [];
    while (rowsList.length < 2) {
      rowsList.add(StudySecondaryTabTableRow().toMap());
    }
    return StudySecondaryTabTable(
        rows:
            rowsList.map((e) => StudySecondaryTabTableRow.fromMap(e)).toList());
  }

  Map<String, dynamic> toMap() {
    return {AppConstants.rows: rows!.map((e) => e.toMap()).toList()};
  }

  List<List<String>> toStringsList() => rows!
      .map((row) => row.values!.map((value) => value.toString()).toList())
      .toList();
}

class StudySecondaryTabTableRow {
  StudySecondaryTabTableRow({this.values}) {
    values = values ?? ["", ""];
  }
  List<String>? values;

  factory StudySecondaryTabTableRow.fromMap(Map<String, dynamic> json) {
    List valuesList = json[AppConstants.values] ?? [];
    while (valuesList.length < 2) {
      valuesList.add("");
    }
    return StudySecondaryTabTableRow(values: valuesList.map((e) => e.toString()).toList());
  }

  Map<String, dynamic> toMap() {
    return {AppConstants.values: values};
  }
}

class StudySecondaryTabChecklist {
  StudySecondaryTabChecklist({
    this.rows,
  }) {
    rows = rows ?? [StudySecondaryTabChecklistRow()];
  }
  List<StudySecondaryTabChecklistRow>? rows;

  factory StudySecondaryTabChecklist.fromMap(Map<String, dynamic> json) {
    List rowsList = json[AppConstants.rows] ?? [];
    while (rowsList.isEmpty) {
      rowsList.add(StudySecondaryTabChecklistRow().toMap());
    }
    return StudySecondaryTabChecklist(
        rows: rowsList.map((e) => StudySecondaryTabChecklistRow.fromMap(e)).toList());
  }

  Map<String, dynamic> toMap() {
    return {AppConstants.rows: rows!.map((e) => e.toMap()).toList()};
  }

  List<List<dynamic>> toList() => rows!.map((row) => row.values!.toList()).toList();
}

class StudySecondaryTabChecklistRow {
  StudySecondaryTabChecklistRow({this.values}) {
    values = values ?? [null, "", false]; // [image, text, isChecked]
  }
  List<dynamic>? values;

  factory StudySecondaryTabChecklistRow.fromMap(Map<String, dynamic> json) {
    List valuesList = json[AppConstants.values] ?? [];
    while (valuesList.isEmpty) {
      valuesList.add(null);
      valuesList.add("");
      valuesList.add(false);
    }
    return StudySecondaryTabChecklistRow(values: valuesList.toList());
  }

  Map<String, dynamic> toMap() {
    return {AppConstants.values: values};
  }
}

class StudySecondaryTabList {
  StudySecondaryTabList({
    this.rows,
  }) {
    rows = rows ?? [StudySecondaryTabListRow()]; 
  }
  List<StudySecondaryTabListRow>? rows;

  factory StudySecondaryTabList.fromMap(Map<String, dynamic> json) {
    List rowsList = json[AppConstants.rows] ?? [];
    while (rowsList.isEmpty) {
      rowsList.add(StudySecondaryTabListRow().toMap());
    }
    return StudySecondaryTabList(
        rows: rowsList.map((e) => StudySecondaryTabListRow.fromMap(e)).toList());
  }

  Map<String, dynamic> toMap() {
    return {AppConstants.rows: rows!.map((e) => e.toMap()).toList()};
  }

  List<List<dynamic>> toList() => rows!.map((row) => row.values!.toList()).toList();
}

class StudySecondaryTabListRow {
  StudySecondaryTabListRow({this.values}) {
    values = values ?? [null, "", false]; // [image, text, isChecked]
  }
  List<dynamic>? values;

  factory StudySecondaryTabListRow.fromMap(Map<String, dynamic> json) {
    List valuesList = json[AppConstants.values] ?? [];
    while (valuesList.isEmpty) {
      valuesList.add(null);
      valuesList.add("");
    }
    return StudySecondaryTabListRow(values: valuesList.toList());
  }

  Map<String, dynamic> toMap() {
    return {AppConstants.values: values};
  }
}
