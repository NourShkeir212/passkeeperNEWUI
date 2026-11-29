import 'package:flutter/material.dart';

import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';

/// Rounded search input with a clear button that only shows while there is
/// text to clear.
class AppSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final FocusNode? focusNode;

  const AppSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final palette = context.palette;
    final border = OutlineInputBorder(
      borderRadius: AppRadius.lgAll,
      borderSide: BorderSide(color: palette.cardBorder),
    );
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: context.textStyles.bodyLarge,
      decoration: InputDecoration(
        hintText: hintText,
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        prefixIcon: const Icon(AppIcons.search, size: 20),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            return AnimatedSwitcher(
              duration: AppDurations.fast,
              child: value.text.isEmpty
                  ? const SizedBox.shrink()
                  : IconButton(
                      key: const ValueKey('clear'),
                      icon: const Icon(AppIcons.close, size: 20),
                      tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                      onPressed: () {
                        controller.clear();
                        onChanged('');
                      },
                    ),
            );
          },
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: scheme.primary, width: 1.4),
        ),
      ),
    );
  }
}
