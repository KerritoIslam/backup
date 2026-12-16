import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';

class AutocompleteTextField<T> extends StatefulWidget {
  final bool enabled;
  final AutovalidateMode? autovalidateMode;
  final TextStyle style;
  final InputDecoration decoration;
  final Function(String) onChanged;
  final VoidCallback onTap;
  final String? Function(String?)? validator;
  final Future<List<T>> Function(String) suggestionsCallback;
  final Widget Function(BuildContext, T) itemBuilder;
  final void Function(T) onSelected;
  final EdgeInsets contentPadding;
  // Added attributes for TextFormField
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final bool obscureText;
  final bool autocorrect;
  final int? maxLines;
  final int? minLines;
  final bool expands;
  final bool readOnly;
  final bool? showCursor;
  final VerticalDirection? direction;
  final int? maxLength;
  final bool maxLengthEnforced;
  final ValueChanged<String>? onFieldSubmitted;
  final FormFieldSetter<String>? onSaved;
  final List<TextInputFormatter>? inputFormatters;
  final Widget Function(BuildContext)? emptyBuilder;

  const AutocompleteTextField( 
      {super.key,
      required this.enabled,
      required this.style,
      required this.decoration,
      required this.onChanged,
      required this.onTap,
      this.autovalidateMode,
      required this.suggestionsCallback,
      required this.itemBuilder,
      required this.onSelected,
      this.validator,
      this.contentPadding = const EdgeInsets.only(left: 16.0),
      // Initializers for added attributes
      this.controller,
      this.focusNode,
      this.textInputAction,
      this.keyboardType,
      this.textCapitalization = TextCapitalization.none,
      this.obscureText = false,
      this.autocorrect = true,
      this.maxLines = 1,
      this.minLines,
      this.expands = false,
      this.readOnly = false,
      this.showCursor,
      this.maxLength,
      this.maxLengthEnforced = true,
      this.onFieldSubmitted,
      this.onSaved,
      this.inputFormatters,
      this.emptyBuilder,
      this.direction});

  @override
  State<AutocompleteTextField<T>> createState() =>
      _AutocompleteTextFieldState<T>();
}

class _AutocompleteTextFieldState<T> extends State<AutocompleteTextField<T>> {
  final TextEditingController _typeAheadController = TextEditingController();
  final SuggestionsController<T> _suggestionsController = SuggestionsController<T>();

  @override
  Widget build(BuildContext context) {
    return TypeAheadField<T>(
      direction: widget.direction ?? VerticalDirection.down,
      controller: widget.controller ?? _typeAheadController,
      focusNode: widget.focusNode ?? FocusNode(),
      showOnFocus: true,
      suggestionsController: _suggestionsController,
      builder: (context, controller, focusNode) {
        return TextFormField(
          enabled: widget.enabled,
          style: widget.style,
          controller: widget.controller ?? _typeAheadController,
          decoration: widget.decoration,
          focusNode: focusNode,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          textCapitalization: widget.textCapitalization,
          obscureText: widget.obscureText,
          autocorrect: widget.autocorrect,
          maxLines: widget.maxLines,
          minLines: widget.minLines,
          expands: widget.expands,
          readOnly: widget.readOnly,
          showCursor: widget.showCursor,
          maxLength: widget.maxLength,
          maxLengthEnforcement: widget.maxLengthEnforced
              ? MaxLengthEnforcement.enforced
              : MaxLengthEnforcement.none,
          onChanged: (text) => widget.onChanged(text),
          onTap: () {
            _suggestionsController.refresh();
            widget.onTap();
          },
          onFieldSubmitted: widget.onFieldSubmitted,
          onSaved: widget.onSaved,
          inputFormatters: widget.inputFormatters,
          validator: widget.validator,
        );
      },
      emptyBuilder: widget.emptyBuilder,
      onSelected: (suggestion) {
        widget.onSelected(suggestion);
        if (widget.controller != null) {
          widget.controller!.text = suggestion.toString();
        } else {
          this._typeAheadController.text = suggestion.toString();
        }
        widget.onChanged(suggestion.toString());
      },
      suggestionsCallback: widget.suggestionsCallback,
      itemBuilder: widget.itemBuilder,
    );
  }
}
