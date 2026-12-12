import 'package:flutter/material.dart';

class SearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hint;
  final EdgeInsetsGeometry padding;
  const SearchField(
      {super.key,
      required this.controller,
      required this.onChanged,
      this.hint = 'Search products',
      this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 16)});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pill = OutlineInputBorder(
        borderRadius: BorderRadius.circular(28), borderSide: BorderSide.none);
    return Padding(
        padding: padding,
        child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, child) => TextField(
                  controller: controller,
                  onChanged: onChanged,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => FocusScope.of(context).unfocus(),
                  autocorrect: false,
                  decoration: InputDecoration(
                      hintText: hint,
                      hintMaxLines: 1,
                      fillColor: scheme.surfaceContainerHigh,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 14),
                      border: pill,
                      enabledBorder: pill,
                      focusedBorder: pill.copyWith(
                          borderSide:
                              BorderSide(color: scheme.primary, width: 1.5)),
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: value.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                controller.clear();
                                onChanged('');
                              },
                              icon: const Icon(Icons.close))),
                )));
  }
}
