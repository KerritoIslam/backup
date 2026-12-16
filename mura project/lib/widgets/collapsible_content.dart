import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mura/widgets/loading_indicator.dart';
import '../miscellaneous/constants/dimensions.dart';

class CollapsibleContent extends StatefulWidget{
  const CollapsibleContent({
    super.key,
    this.padding = EdgeInsets.zero,
    required this.collabsible,
    required this.hookContent,
    required this.snapHeight,
    this.scrollItem,
    this.bottom,
    this.scrollCount = 0,
    this.rowCount = 1,
    this.onScrollChange,
    this.scrollItemPadding,
    this.showListLoading = false,
    this.scrollController
  });

  final Widget collabsible;
  final List<Widget> hookContent;
  final Function? scrollItem;
  final Widget Function(ScrollController scrollController)? bottom;
  final int rowCount;
  final int scrollCount;
  final double snapHeight;
  final EdgeInsets padding;
  final Function(double)? onScrollChange;
  final ScrollController? scrollController;
  final double? scrollItemPadding;
  final bool showListLoading;

  @override
  CollapsibleContentState createState() => CollapsibleContentState();
}

class CollapsibleContentState extends State<CollapsibleContent>{
  late final ScrollController _scrollController;
  double offset = 0;

  @override
  void initState() {
    _scrollController = widget.scrollController ?? ScrollController();
    _scrollController.addListener(() {
      if(_scrollController.offset <= widget.snapHeight) {
        setState(() {
          offset = _scrollController.offset;
        });
      }
      if(_scrollController.offset >= widget.snapHeight && offset < widget.snapHeight) {
        setState(() {
          offset = widget.snapHeight;
        });
      }
      if (widget.onScrollChange != null) widget.onScrollChange!(offset);
    });
    super.initState();
  }

  @override
  void dispose() {
    if(widget.scrollController == null) _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: widget.padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedContainer(
            height: widget.snapHeight - offset,
            duration: Duration(milliseconds: 1),
            curve: Curves.linear,
            child: SingleChildScrollView(
              physics: NeverScrollableScrollPhysics(),
              child: widget.collabsible
            )
          ),
          ...widget.hookContent,
          Expanded(
            child: widget.bottom?.call(_scrollController) ?? 
                (widget.rowCount == 1 ? _listView() : _gridView()))
        ],
      )
    );
  }

  _listView() {
    if (widget.showListLoading) return LoadingIndicator();
    return ListView.builder(
      shrinkWrap: true,
      itemCount: widget.scrollCount,
      controller: _scrollController,
      itemBuilder: (context, index)=> Padding(
          padding: EdgeInsets.symmetric(vertical: widget.scrollItemPadding ?? Dimensions.SLIM_MARGIN),
          child: widget.scrollItem!(index))
    );
  }

  _gridView() => GridView.builder(
      itemCount: widget.scrollCount,
      controller: _scrollController,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: widget.rowCount),
      itemBuilder: (_, index) => widget.scrollItem!(index),
    );

  scrollToTop(){
    offset = 0;
    _scrollController.jumpTo(0);
  }
}