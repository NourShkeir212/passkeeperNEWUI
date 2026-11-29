import 'package:flutter/material.dart';

import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';
import 'app_bottom_sheet.dart';

class PickerOption<T> {
  final T value;
  final String label;
  final String? subtitle;
  final IconData? icon;

  const PickerOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.icon,
  });
}

/// A bottom-sheet selection menu. It replaces small dropdowns, has larger
/// touch targets and clearly marks the selected option.
Future<T?> showOptionPicker<T>(
  BuildContext context, {
  required String title,
  String? subtitle,
  required List<PickerOption<T>> options,
  T? selected,
}) {
  return showAppBottomSheet<T>(
    context,
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHandle(),
          SheetHeader(title: title, subtitle: subtitle),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              itemCount: options.length,
              separatorBuilder: (_, __) => const SizedBox(height: 4),
              itemBuilder: (context, index) {
                final option = options[index];
                final isSelected = option.value == selected;
                final scheme = context.colors;
                return Material(
                  color: isSelected ? scheme.primaryContainer.withValues(alpha: 0.6) : Colors.transparent,
                  borderRadius: AppRadius.mdAll,
                  child: ListTile(
                    leading: option.icon != null
                        ? Icon(option.icon,
                            color: isSelected ? scheme.primary : context.palette.textSecondary)
                        : null,
                    title: Text(
                      option.label,
                      style: context.textStyles.titleSmall?.copyWith(
                        color: isSelected ? scheme.primary : null,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    subtitle: option.subtitle != null ? Text(option.subtitle!) : null,
                    trailing: AnimatedOpacity(
                      opacity: isSelected ? 1 : 0,
                      duration: AppDurations.fast,
                      child: Icon(AppIcons.check, color: scheme.primary),
                    ),
                    onTap: () => Navigator.of(sheetContext).pop(option.value),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
