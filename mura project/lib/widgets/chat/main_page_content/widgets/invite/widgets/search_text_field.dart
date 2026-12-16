import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';

class SearchTextField extends StatefulWidget {
   const SearchTextField({
    super.key,
    required this.hinttext,
    required this.onSearch,
    this.focusNode,
    this.controller});

  final String hinttext;
  final Function(String) onSearch;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  
  @override
  State<SearchTextField> createState() => _SearchTextFieldState();
}

class _SearchTextFieldState extends State<SearchTextField> with WidgetsBindingObserver {
  final double searchIconSize = 30.0;
  bool _isKeyboardVisible = false;
  late FocusNode _focusNode;

  @override
  initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(() {
      setState(() {});
    });
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeMetrics() {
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
    return TextFormField(
      focusNode: _focusNode,
      controller: widget.controller,
      textInputAction: TextInputAction.search,
      style: TextStyle(
        color: FontColor.deepBlue.color,
        fontWeight: FontWeight.bold
      ),
      decoration: InputDecoration(
        prefixIcon: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 5,
          ),
          child: Text(
            String.fromCharCode(Icons.search.codePoint),
            style: TextStyle(
                color: _focusNode.hasFocus ? AppColors.blue : AppColors.white,
                fontWeight: FontWeight.bold,
                fontSize: FontSize.huge.fontSize,
                fontFamily: Icons.search.fontFamily,
                package: Icons.search.fontPackage),
          ),
        ),
        prefixIconConstraints: BoxConstraints(),
        hintText: widget.hinttext,
        contentPadding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN,),
        hintStyle: TextStyle(
          color: AppColors.white,
          fontSize: FontSize.xlarge.fontSize,
          fontWeight: FontWeight.normal
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: Colors.white,
            width: AppConstants.thickWhiteBorderWidth,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            width: AppConstants.thickWhiteBorderWidth,
            color: Colors.white,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            width: AppConstants.thickWhiteBorderWidth,
            color: Colors.white,
          ),
        ),
      ),
      onChanged: (value) => widget.onSearch(value),
    );
  }
}