import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';

class CustomTextSelectionToolbarListItem extends StatefulWidget {
  const CustomTextSelectionToolbarListItem(
      {super.key,
      required this.listItem,
      required this.onTap,
      this.isActive = false,
      this.isInactive = false,
      this.roundLeft = false,
      this.roundRight = false,
      required this.delegate,
      this.noActiveOnTap = false});

  final Widget listItem;
  final Function() onTap;
  final bool isActive;
  final bool isInactive;
  final bool roundLeft;
  final bool roundRight;
  final TextSelectionDelegate delegate;
  final bool noActiveOnTap;

  @override
  State<CustomTextSelectionToolbarListItem> createState() =>
      _CustomTextSelectionToolbarListItemState();
}

class _CustomTextSelectionToolbarListItemState extends State<CustomTextSelectionToolbarListItem> {
  bool _isActive = false;
  late int _lastStartPos;
  late int _lastEndPos;

  @override
  void initState() {
    _isActive = widget.isActive;
    _lastStartPos = widget.delegate.textEditingValue.selection.start;
    _lastEndPos = widget.delegate.textEditingValue.selection.end;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    _checkForSelectionChanges();
    return TappableContainer(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: widget.roundLeft ? Radius.circular(Dimensions.CARD_ROUNDING) : Radius.zero,
            bottomLeft: widget.roundLeft ? Radius.circular(Dimensions.CARD_ROUNDING) : Radius.zero,
            topRight: widget.roundRight ? Radius.circular(Dimensions.CARD_ROUNDING) : Radius.zero,
            bottomRight:
                widget.roundRight ? Radius.circular(Dimensions.CARD_ROUNDING) : Radius.zero,
          ),
          color: _color,
        ),
        height: double.infinity,
        child: Center(child: widget.listItem),
        onTap: () {
          if (!widget.noActiveOnTap) {
            setState(() => _isActive = !_isActive);
          }
          widget.onTap();
        });
  }

  void _checkForSelectionChanges() {
    int newStartPos = widget.delegate.textEditingValue.selection.start;
    int newEndPos = widget.delegate.textEditingValue.selection.end;
    if (newStartPos != _lastStartPos || newEndPos != _lastEndPos) {
      _isActive = widget.isActive;
      setState(() {
        _lastStartPos = newStartPos;
        _lastEndPos = newEndPos;
      });
    }
  }

  Color? get _color {
    if (_isActive) {
      return AppColors.mainAccent;
    } else if (widget.isInactive) {
      return AppColors.glassColor;
    }
    return null;
  }
}
