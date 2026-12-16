import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

abstract class PaginationProvider {
  ValueNotifier<bool> get isLoadingNotifier;
  Stream<Iterable> get getStream;
  void dispose();

  void fetchFirstPage();
  void fetchNextPage();

  bool get hasNewDocuments;
  int get getMaxIndex;
}

class PaginationService extends PaginationProvider {
  final Query query;
  Query? filterQuery;
  final int itemsPerPage;

  PaginationService({required this.query, this.itemsPerPage = 10}) {
    _streamController = StreamController<Iterable<QueryDocumentSnapshot>>.broadcast();
    _streamController.sink.add(<QueryDocumentSnapshot>[]);
    _isLoading = ValueNotifier(false);
  }

  StreamSubscription? _subscription;
  int _itemCount = 0;
  Iterable<QueryDocumentSnapshot> _downloadedItems = [];
  bool _allDocsDownloaded = false;
  late StreamController<Iterable<QueryDocumentSnapshot>> _streamController;
  late ValueNotifier<bool> _isLoading;

  @override
  ValueNotifier<bool> get isLoadingNotifier => _isLoading;

  @override
  Stream<Iterable<QueryDocumentSnapshot>> get getStream => _streamController.stream;

  @override
  void dispose() {
    _streamController.close();
    _subscription?.cancel();
    _isLoading.dispose();
  }

  void fetchPage(int itemCount) {
    _isLoading.value = true;
    _subscription?.cancel();
    Query currentQuery = filterQuery ?? query;
    _subscription = currentQuery
        .limit(itemCount)
        .snapshots(includeMetadataChanges: true)
        .listen((event) {
          _itemCount = event.docs.length;
          _allDocsDownloaded = event.docs.length < itemCount;
          _downloadedItems = event.docs;
          _streamController.sink.add(event.docs);
          if (_isLoading.value) {
            _isLoading.value = false;
          }
        });
  }

  @override
  void fetchFirstPage() => fetchPage(itemsPerPage);

  @override
  Future<void> fetchNextPage() async {
    int pageNumber = _itemCount ~/ itemsPerPage;
    int itemCount = (pageNumber + 1) * itemsPerPage;
    fetchPage(itemCount);
  }

  void didChangeDependencies(Query? newQuery) {
    filterQuery = newQuery;
    _itemCount = 0;
    _streamController.sink.add([]);
    fetchFirstPage();
  }

  @override
  bool get hasNewDocuments => !_allDocsDownloaded;

  @override
  int get getMaxIndex => _itemCount;

  Iterable<QueryDocumentSnapshot> get downloadedItems => _downloadedItems;
}

class PaginationDataService extends PaginationProvider {
  List data;
  final int itemsPerPage;

  PaginationDataService({required this.data, this.itemsPerPage = 10}) {
    _streamController = StreamController<List>.broadcast();
    _isLoading = ValueNotifier(false);
  }

  List _documentList = [];
  late StreamController<List> _streamController;
  late ValueNotifier<bool> _isLoading;

  @override
  ValueNotifier<bool> get isLoadingNotifier => _isLoading;

  @override
  Stream<List> get getStream => _streamController.stream;

  @override
  void dispose() {
    _streamController.close();
    _isLoading.dispose();
  }

  void didChangeDependencies(List newData) {
    if (data.length >= itemsPerPage) {
      _isLoading.value = true;
    }
    try {
      data = newData;
      int docsLength = _documentList.length;
      int maxLength = newData.length;
      if (_documentList.isEmpty) {
        if (newData.isNotEmpty) {
          fetchFirstPage();
          return;
        } else {
          _documentList = [];
        }
      } else if (docsLength < maxLength) {
        if (docsLength < itemsPerPage) {
          fetchFirstPage();
          return;
        } else {
          _documentList = newData.sublist(0, docsLength);
        }
      } else {
        _documentList = newData;
      }
    } on Exception {
      _documentList = newData;
    } finally {
      Future.delayed(Duration(milliseconds: 100), () {
        _streamController.sink.add(_documentList);
        _isLoading.value = false;
      });
    }
  }

  @override
  Future<void> fetchFirstPage() async {
    try {
      if (itemsPerPage > data.length) {
        _documentList = data;
      } else {
        _documentList = data.sublist(0, itemsPerPage);
      }
    } on Exception {
      _documentList = [];
    } finally {
      await Future.delayed(Duration(seconds: 1));
      _streamController.sink.add(_documentList);
    }
  }

  @override
  Future<void> fetchNextPage() async {
    if (data.length >= itemsPerPage) {
      _isLoading.value = true;
    }
    try {
      if (_documentList.isEmpty) {
        if (data.isNotEmpty) {
          fetchFirstPage();
        } else {
          _documentList = [];
        }
      } else {
        int docsLength = _documentList.length;
        int maxLength = data.length;
        if (docsLength < maxLength) {
          if (docsLength + itemsPerPage < maxLength) {
            _documentList = data.sublist(0, docsLength + itemsPerPage);
          } else {
            _documentList = data;
          }
        }
      }
    } on Exception {
      // Pass
    } finally {
      await Future.delayed(Duration(seconds: 1));
      _streamController.sink.add(_documentList);
      _isLoading.value = false;
    }
  }

  @override
  bool get hasNewDocuments => _documentList.length < data.length;

  @override
  int get getMaxIndex => _documentList.length;
}

class ItemScrollControllers {
  late final ItemScrollController itemScrollController;
  late final ScrollOffsetController scrollOffsetController;
  late final ItemPositionsListener itemPositionsListener;
  late final ScrollOffsetListener scrollOffsetListener;

  ItemScrollControllers() {
    itemScrollController = ItemScrollController();
    scrollOffsetController = ScrollOffsetController();
    itemPositionsListener = ItemPositionsListener.create();
    scrollOffsetListener = ScrollOffsetListener.create();
  }
}

class InfiniteScrollListView<T> extends StatefulWidget {
  final Widget Function(T data, int index, Iterable<T> dataList) itemBuilder;
  final PaginationProvider paginationService;
  final ScrollController? scrollController;
  final ItemScrollControllers? itemScrollControllers;
  final Iterable<T> Function(List<T> dataList)? sortFilterData;
  final Widget? emptyListWidget;
  final Axis direction;
  final bool isReversed;
  final Widget? loadingIndicator;
  final bool assignId;

  const InfiniteScrollListView({
    super.key,
    required this.paginationService,
    required this.itemBuilder,
    this.scrollController,
    this.itemScrollControllers,
    this.emptyListWidget,
    this.direction = Axis.vertical,
    this.assignId = false,
    this.loadingIndicator,
    this.isReversed = false,
    this.sortFilterData,
  });

  @override
  State<InfiniteScrollListView<T>> createState() => _InfiniteScrollListViewState<T>();
}

class _InfiniteScrollListViewState<T> extends State<InfiniteScrollListView<T>> {
  late final ScrollController _controller;

  @override
  void initState() {
    super.initState();
    widget.paginationService.fetchFirstPage();
    if (widget.itemScrollControllers == null) {
      _controller = widget.scrollController ?? ScrollController();
      _controller.addListener(_scrollListener); 
    } else {
      widget.itemScrollControllers?.itemPositionsListener.itemPositions.addListener(_scrollListener);
    }
  }

  @override
  void dispose() {
    if (widget.itemScrollControllers == null) {
      _controller.removeListener(_scrollListener);
      if (widget.scrollController == null) _controller.dispose();
    } else {
      widget.itemScrollControllers?.itemPositionsListener.itemPositions.addListener(_scrollListener);
    }
    super.dispose();
  }

  void _scrollListener() {
    if (widget.itemScrollControllers == null) {
      if (_controller.offset >= _controller.position.maxScrollExtent &&
          !_controller.position.outOfRange) {
        widget.paginationService.fetchNextPage();
      }
    } else {
      int? maxIndex = widget.itemScrollControllers?.itemPositionsListener.itemPositions.value.reduce((value, element) => value.index > element.index ? value : element).index;
      if (maxIndex == widget.paginationService.getMaxIndex - 1 && widget.paginationService.hasNewDocuments) {
        widget.paginationService.fetchNextPage();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Iterable>(
      stream: widget.paginationService.getStream,
      builder: (context, snapshot) {
        if (snapshot.data != null) {
          Iterable dataList = snapshot.data!;
          // empty list Builder
          if (dataList.isEmpty) return widget.emptyListWidget ?? SizedBox.shrink();
          // data cleanup or transform
          if (widget.paginationService.runtimeType == PaginationService) {
            dataList = dataList.map<Map<String, dynamic>>((docSnapshot) {
              Map<String, dynamic> json = DatabaseCleaningMethods.purifyDatabaseSnapshot(docSnapshot);
              if (widget.assignId) json[AppConstants.id] = docSnapshot.id;
              return json;
            }).toList();
          }
          if (widget.sortFilterData != null) {
            dataList = widget.sortFilterData!(dataList.toList() as List<T>);
          }
          return Stack(
            children: [
              // list View Builder or ItemBuilder
              if (widget.itemScrollControllers != null)
                ScrollablePositionedList.builder(
                  itemCount: dataList.length,
                  itemScrollController: widget.itemScrollControllers?.itemScrollController,
                  scrollOffsetController: widget.itemScrollControllers?.scrollOffsetController,
                  scrollOffsetListener: widget.itemScrollControllers?.scrollOffsetListener,
                  itemPositionsListener: widget.itemScrollControllers?.itemPositionsListener,
                  reverse: widget.isReversed,
                  scrollDirection: widget.direction,
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemBuilder: (context, index) => widget.itemBuilder(dataList.elementAt(index), index, dataList as Iterable<T>))
              else 
                ListView.builder(
                  controller: _controller,
                  reverse: widget.isReversed,
                  scrollDirection: widget.direction,
                  itemCount: dataList.length,
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemBuilder: (context, index) => widget.itemBuilder(dataList.elementAt(index), index, dataList as Iterable<T>)),
              // Loading Indecater when downloading data from database
              ValueListenableBuilder<bool>(
                  valueListenable: widget.paginationService.isLoadingNotifier,
                  builder: (context, value, _) => !value
                      ? SizedBox.shrink()
                      : Positioned(
                          bottom: widget.direction == Axis.vertical
                                ? widget.isReversed ? null : Dimensions.XXXLARGE_SPACE : 0,
                          top: widget.direction == Axis.vertical ? widget.isReversed ? Dimensions.XXXLARGE_SPACE : null : 0,
                          left: widget.direction == Axis.vertical ? 0 : widget.isReversed ? Dimensions.NORMAL_MARGIN : null,
                          right: widget.direction == Axis.vertical
                                ? 0 : widget.isReversed ? null : Dimensions.NORMAL_MARGIN,
                          child: Container(
                              padding:
                                  EdgeInsets.all(Dimensions.SLIM_NORMAL_MARGIN),
                              margin: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
                              decoration: BoxDecoration(
                                  color: AppColors.offWhite,
                                  shape: BoxShape.circle),
                              child: LoadingIndicator()),
                        ))
            ],
          );
        } else {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: Dimensions.LARGE_MARGIN),
            child: widget.loadingIndicator ?? LoadingIndicator());
        }
      },
    );
  }
}

class InfiniteScrollGridView<T> extends StatefulWidget {
  final Widget Function(T data, int index, Iterable<T> dataList) itemBuilder;
  final PaginationProvider paginationService;
  final ScrollController? scrollController;
  final int gridCrossAxisCount;
  final Widget? emptyListWidget;
  final Widget? loadingIndicator;
  final Axis direction;
  final bool assignId;

  const InfiniteScrollGridView({
    super.key,
    required this.paginationService,
    required this.itemBuilder,
    this.scrollController,
    this.emptyListWidget,
    this.direction = Axis.vertical,
    this.gridCrossAxisCount = 2,
    this.assignId = false,
    this.loadingIndicator,
  });

  @override
  State<InfiniteScrollGridView<T>> createState() => _InfiniteScrollGridViewState<T>();
}

class _InfiniteScrollGridViewState<T> extends State<InfiniteScrollGridView<T>> {
  late final ScrollController _controller;

  @override
  void initState() {
    super.initState();
    widget.paginationService.fetchFirstPage();
    _controller = widget.scrollController ?? ScrollController();
    _controller.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _controller.removeListener(_scrollListener);
    if (widget.scrollController == null) _controller.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_controller.offset >= _controller.position.maxScrollExtent &&
        !_controller.position.outOfRange) {
      widget.paginationService.fetchNextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Iterable>(
      stream: widget.paginationService.getStream,
      builder: (context, snapshot) {
        if (snapshot.data != null) {
          Iterable dataList = snapshot.data!;
          // empty list Builder
          if (dataList.isEmpty) return widget.emptyListWidget ?? SizedBox.shrink();
          // data cleanup or transform
          if (widget.paginationService.runtimeType == PaginationService) {
            dataList = dataList.map((docSnapshot) {
              Map<String, dynamic> json = DatabaseCleaningMethods.purifyDatabaseSnapshot(docSnapshot);
              if (widget.assignId) json[AppConstants.id] = docSnapshot.id;
              return json;
            }).toList();
          }
          return Stack(
            children: [
              // list View Builder or ItemBuilder
              GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: widget.gridCrossAxisCount),
                controller: _controller,
                scrollDirection: widget.direction,
                itemCount: dataList.length,
                physics: const AlwaysScrollableScrollPhysics(),
                itemBuilder: (context, index) => widget.itemBuilder(dataList.elementAt(index), index, dataList as Iterable<T>)),
            // Loading Indecater when downloading data from database
            ValueListenableBuilder<bool>(
                valueListenable: widget.paginationService.isLoadingNotifier,
                builder: (context, value, _) => !value
                    ? SizedBox.shrink()
                    : Positioned(
                        bottom: widget.direction == Axis.vertical
                              ? Dimensions.XXXLARGE_SPACE : 0,
                        top: widget.direction == Axis.vertical ? null : 0,
                        left: widget.direction == Axis.vertical ? 0 : null,
                        right: widget.direction == Axis.vertical
                              ? 0 : Dimensions.NORMAL_MARGIN,
                        child: Container(
                            padding:
                                EdgeInsets.all(Dimensions.SLIM_NORMAL_MARGIN),
                            margin: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
                            decoration: BoxDecoration(
                                color: AppColors.offWhite,
                                shape: BoxShape.circle),
                            child: LoadingIndicator()),
                      ))
            ],
          );
        } else {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: Dimensions.LARGE_MARGIN),
            child: widget.loadingIndicator ?? LoadingIndicator());
        }
      },
    );
  }
}

class PaginatianDataBuilder extends StatefulWidget {
  final PaginationProvider paginationService;
  final ScrollController? scrollController;
  final Widget? emptyListWidget;
  final bool assignId;
  final Widget? loadingIndicator;
  final Widget Function(List data, ScrollController scrollController)
      dataWidgetBuilder;

  const PaginatianDataBuilder(
      {super.key,
      required this.paginationService,
      this.scrollController,
      required this.dataWidgetBuilder,
      this.emptyListWidget,
      this.assignId = false,
      this.loadingIndicator});

  @override
  State<PaginatianDataBuilder> createState() => _PaginatianDataBuilderState();
}

class _PaginatianDataBuilderState extends State<PaginatianDataBuilder> {
  late final ScrollController _controller;

  @override
  void initState() {
    super.initState();
    widget.paginationService.fetchFirstPage();
    _controller = widget.scrollController ?? ScrollController();
    _controller.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _controller.removeListener(_scrollListener);
    if (widget.scrollController == null) _controller.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_controller.offset >= _controller.position.maxScrollExtent &&
        !_controller.position.outOfRange) {
      widget.paginationService.fetchNextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Iterable>(
      stream: widget.paginationService.getStream,
      builder: (context, snapshot) {
        if (snapshot.data == null) return widget.loadingIndicator ?? LoadingIndicator();
        final dataList = snapshot.data!;
        // empty list Builder
        if (dataList.isEmpty) return widget.emptyListWidget ?? SizedBox.shrink();
        if (widget.paginationService.runtimeType == PaginationService) {
          Iterable<Map<String, dynamic>> listMap = dataList.map((docSnapshot) {
                  final json = DatabaseCleaningMethods.purifyDatabaseSnapshot(docSnapshot);
                  if (widget.assignId) json[AppConstants.id] = docSnapshot.id;
                  return json;
                });
          return widget.dataWidgetBuilder(listMap.toList(), _controller);
        }
        return widget.dataWidgetBuilder(dataList.toList(), _controller);
      });
  }
}

class ShowMoreExtendedListView<T> extends StatefulWidget {
  final Widget Function(T data, int index) itemBuilder;
  final PaginationProvider paginationService;
  final ScrollController? scrollController;
  final Widget? emptyListWidget;
  final Axis direction;
  final bool isReversed;
  final Widget? loadingIndicator;
  final bool assignId;
  final String showMoreText;

  const ShowMoreExtendedListView({
    super.key,
    required this.paginationService,
    required this.itemBuilder,
    this.scrollController,
    this.emptyListWidget,
    this.direction = Axis.vertical,
    this.assignId = false,
    this.loadingIndicator,
    this.isReversed = false,
    required this.showMoreText
  });

  @override
  State<ShowMoreExtendedListView<T>> createState() => _ShowMoreExtendedListViewState<T>();
}

class _ShowMoreExtendedListViewState<T> extends State<ShowMoreExtendedListView<T>> {
  late final ScrollController _controller;

  @override
  void initState() {
    super.initState();
    widget.paginationService.fetchFirstPage();
    _controller = widget.scrollController ?? ScrollController();
  }

  @override
  void dispose() {
    if (widget.scrollController == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Iterable>(
      stream: widget.paginationService.getStream,
      builder: (context, snapshot) {
        if (snapshot.data != null) {
          final dataList = snapshot.data!;
          // empty list Builder
          if (dataList.isEmpty) return widget.emptyListWidget ?? SizedBox.shrink();
          return Stack(
            children: [
              // list View Builder or ItemBuilder
              ListView.builder(
                  padding: EdgeInsets.zero,
                  controller: _controller,
                  reverse: widget.isReversed,
                  scrollDirection: widget.direction,
                  itemCount: dataList.length,
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final docSnapshot = dataList.elementAt(index);
                    if (widget.paginationService.runtimeType == PaginationService) {
                      if (docSnapshot is DocumentSnapshot && docSnapshot.exists) {
                        dynamic json = DatabaseCleaningMethods.purifyDatabaseSnapshot(docSnapshot);
                        if (widget.assignId) json[AppConstants.id] = docSnapshot.id;
                        if (index == dataList.length - 1) {
                          return Column(
                            children: [
                              widget.itemBuilder(json, index),
                              if (widget.paginationService.hasNewDocuments && dataList.isNotEmpty)
                                Center(
                                  child: TappableText(
                                    text: widget.showMoreText,
                                    fontWeight: FontWeight.bold,
                                    onTap: () {
                                      if (widget.paginationService.hasNewDocuments) {
                                        widget.paginationService.fetchNextPage();
                                      }
                                    },
                                  ),
                                )
                              else SizedBox.shrink()
                            ],
                          );
                        }
                        return widget.itemBuilder(json, index);
                      }
                      return SizedBox.shrink();
                    } else {
                      if (index == dataList.length - 1) {
                        return Column(
                          children: [
                            widget.itemBuilder(docSnapshot, index),
                            if (widget.paginationService.hasNewDocuments && dataList.isNotEmpty)
                              Center(
                                child: TappableText(
                                  text: widget.showMoreText,
                                  fontWeight: FontWeight.bold,
                                  onTap: () {
                                    if (widget.paginationService.hasNewDocuments) {
                                      widget.paginationService.fetchNextPage();
                                    }
                                  },
                                ),
                              )
                            else SizedBox.shrink()
                          ],
                        );
                      }
                      return widget.itemBuilder(docSnapshot, index);
                    }
                  }),
              // Loading Indecater when downloading data from database
              ValueListenableBuilder<bool>(
                  valueListenable: widget.paginationService.isLoadingNotifier,
                  builder: (context, value, _) => !value
                      ? SizedBox.shrink()
                      : Positioned(
                          bottom: widget.direction == Axis.vertical
                                ? widget.isReversed ? null : Dimensions.XXXLARGE_SPACE : 0,
                          top: widget.direction == Axis.vertical ? widget.isReversed ? Dimensions.XXXLARGE_SPACE : null : 0,
                          left: widget.direction == Axis.vertical ? 0 : widget.isReversed ? Dimensions.NORMAL_MARGIN : null,
                          right: widget.direction == Axis.vertical
                                ? 0 : widget.isReversed ? null : Dimensions.NORMAL_MARGIN,
                          child: Container(
                              padding:
                                  EdgeInsets.all(Dimensions.SLIM_NORMAL_MARGIN),
                              margin: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
                              decoration: BoxDecoration(
                                  color: AppColors.offWhite,
                                  shape: BoxShape.circle),
                              child: LoadingIndicator()),
                        ))
            ],
          );
        } else {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: Dimensions.LARGE_MARGIN),
            child: widget.loadingIndicator ?? LoadingIndicator());
        }
      },
    );
  }
}

class InfiniteScrollListGridToggelView<T> extends StatelessWidget {
  final Widget Function(T data, int index, Iterable<T> dataList) itemBuilder;
  final PaginationProvider paginationService;
  final ScrollController? scrollController;
  final ValueNotifier isGridNotifier;
  final bool Function(dynamic value)? isGridvalueModifier;
  final Widget? emptyListWidget;
  final Widget? loadingIndicator;
  final int gridCrossAxisCount;
  final Axis direction;
  final bool assignId;

  const InfiniteScrollListGridToggelView({
    super.key,
    required this.paginationService,
    required this.isGridNotifier,
    required this.itemBuilder,
    this.scrollController,
    this.emptyListWidget,
    this.direction = Axis.vertical,
    this.gridCrossAxisCount = 2,
    this.assignId = false,
    this.loadingIndicator,
    this.isGridvalueModifier,
  });
  
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<dynamic>(
      valueListenable: isGridNotifier,
      builder: (context, value, _) {
        if (isGridvalueModifier?.call(value) ?? value) {
          return InfiniteScrollGridView<T>(
            paginationService: paginationService,
            direction: direction,
            assignId: assignId,
            loadingIndicator: loadingIndicator,
            emptyListWidget: emptyListWidget,
            gridCrossAxisCount: gridCrossAxisCount,
            scrollController: scrollController,
            itemBuilder: itemBuilder);
        } else {
          return InfiniteScrollListView<T>(
            paginationService: paginationService,
            direction: direction,
            assignId: assignId,
            loadingIndicator: loadingIndicator,
            emptyListWidget: emptyListWidget,
            scrollController: scrollController,
            itemBuilder: itemBuilder);
        }
      });
  }
}
