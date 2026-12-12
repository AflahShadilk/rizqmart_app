import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/context_theme.dart';

class TextFormFLogin extends StatefulWidget {
  final String? hint;
  final IconData? iconn;
  final Color? iconnColor;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final bool? obscureText;
  final Function(String)? onChanged;
  final int? maxLength;
  final bool enabled;
  final String? label;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final TextCapitalization textCapitalization;

  const TextFormFLogin({
    super.key,
    this.hint,
    this.iconn,
    this.iconnColor,
    this.controller,
    this.validator,
    this.keyboardType,
    this.obscureText,
    this.onChanged,
    this.maxLength,
    this.enabled = true,
    this.label,
    this.autofillHints,
    this.textInputAction,
    this.onFieldSubmitted,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  State<TextFormFLogin> createState() => _TextFormFLoginState();
}

class _TextFormFLoginState extends State<TextFormFLogin> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscureText ?? false;
  }

  @override
  void didUpdateWidget(covariant TextFormFLogin oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.obscureText != widget.obscureText) {
      _obscureText = widget.obscureText ?? false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      enabled: widget.enabled,
      autofillHints: widget.autofillHints,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onFieldSubmitted,
      textCapitalization: widget.textCapitalization,
      autocorrect: widget.obscureText != true &&
          widget.keyboardType != TextInputType.emailAddress,
      enableSuggestions: widget.obscureText != true,
      controller: widget.controller,
      validator: widget.validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      keyboardType: widget.keyboardType ?? TextInputType.text,
      obscureText: _obscureText,
      maxLength: widget.maxLength,
      onChanged: widget.onChanged,
      decoration: InputDecoration(
        labelText: widget.label,
        errorMaxLines: 4,
        hintText: widget.hint,
        prefixIcon: widget.iconn == null ? null : Icon(widget.iconn),
        prefixIconColor: widget.enabled ? widget.iconnColor : null,
        suffixIcon: widget.obscureText == true
            ? IconButton(
                tooltip: _obscureText ? 'Show password' : 'Hide password',
                icon: Icon(
                  _obscureText
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
                onPressed: widget.enabled
                    ? () => setState(() => _obscureText = !_obscureText)
                    : null,
              )
            : null,
      ),
      style: context.ts.bodyLarge,
    );
  }
}
