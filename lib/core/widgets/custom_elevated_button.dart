import 'package:flutter/material.dart';

import 'app_button.dart';

/// Kept for backwards compatibility. Delegates to [AppButton], the
/// design-system button.
class CustomElevatedButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String text;
  final bool isLoading;
  final Color? backgroundColor;
  final IconData? icon;

  const CustomElevatedButton({
    super.key,
    required this.onPressed,
    required this.text,
    this.isLoading = false,
    this.backgroundColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: text,
      onPressed: onPressed,
      isLoading: isLoading,
      icon: icon,
      color: backgroundColor,
    );
  }
}
