import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';

class TextSearch extends StatefulWidget {
  const TextSearch(
      {super.key,
      this.onPressed,
      required this.searchController,
      this.searchHintIndex,
      required this.textFontSize,
      required this.hintFontSize,
      required this.searchIconSize,
      this.filterIconSize,
      required this.filterIconVisible,
      this.focusNode,
      required this.hintText,
      this.hintStyleHeight,
      this.onChanged});

  final TextEditingController searchController;
  final int? searchHintIndex;
  final VoidCallback? onPressed;
  final double textFontSize;
  final double hintFontSize;
  final double searchIconSize;
  final double? filterIconSize;
  final bool filterIconVisible;
  final FocusNode? focusNode;
  final String hintText;
  final double? hintStyleHeight;
  final void Function(String)? onChanged;

  @override
  State<TextSearch> createState() => _TextSearchState();
}

class _TextSearchState extends State<TextSearch> with WidgetsBindingObserver {
  bool _isKeyboardVisible = false;
  late FocusNode _focusNode;

  @override
  initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(() => setState(() {}));
  }

  @override
  void didChangeMetrics(){
    final value = View.of(context).viewInsets.bottom;
      if (value > 0) {
        if (!_isKeyboardVisible) {
          _isKeyboardVisible = true;
        //keyboard is shown
        }
      } else {
        if (_isKeyboardVisible) {
          _isKeyboardVisible = false;
          //keyboard is hidden
          _focusNode.unfocus();
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: TextFormField(
        focusNode: widget.focusNode,
        controller: widget.searchController,
        onChanged: widget.onChanged,
        style: TextStyle(fontSize: widget.textFontSize, color: FontColor.primary.color),
        decoration: InputDecoration(
          prefixIcon: Padding(
            padding: const EdgeInsets.only(right: 4, left: 5),
            child: Text(
              String.fromCharCode(Icons.search.codePoint),
              style: TextStyle(
                  color: _focusNode.hasFocus ? AppColors.blue : AppColors.textFieldHint,
                  fontWeight: FontWeight.bold,
                  fontSize: widget.searchIconSize*0.8,
                  fontFamily: Icons.search.fontFamily,
                  package: Icons.search.fontPackage),
            ),
          ),
          prefixIconConstraints: BoxConstraints(),
          contentPadding: EdgeInsets.all(0),
          suffixIcon: Visibility(
            visible: widget.filterIconVisible,
            child: Container(
              height: widget.searchIconSize,
              width: Dimensions.SMALL_ICON_SIZE,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _focusNode.hasFocus ? AppColors.transparent : AppColors.blue,
                borderRadius: BorderRadius.horizontal(right: Radius.circular(Dimensions.SMALL_CARD_ROUNDING))
              ),
              child: InkWell(
                onTap: widget.onPressed,
                child: Text(
                String.fromCharCode(Icons.filter_list_rounded.codePoint),
                style: TextStyle(
                    color: _focusNode.hasFocus ? AppColors.blue : AppColors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: widget.filterIconSize,
                    fontFamily: Icons.search.fontFamily,
                    package: Icons.search.fontPackage),),
              ),),
          ),
          suffixIconConstraints: BoxConstraints(),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
              borderSide: BorderSide.none),
          filled: true,
          fillColor: AppColors.textField,
          hintText: widget.hintText,
          hintStyle: TextStyle(fontSize: widget.hintFontSize, color: FontColor.hintText.color,
          height: widget.hintStyleHeight),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
            borderSide: BorderSide(color: AppColors.blue),
          ),
        ),
      ),
    );
  }
}
