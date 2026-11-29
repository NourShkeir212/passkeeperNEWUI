import 'package:flutter/material.dart';

import '../../../core/theme/app_palette.dart';

class AuthLinkText extends StatelessWidget {
  final String leadingText;
  final String linkText;
  final VoidCallback onPressed;

  const AuthLinkText({
    super.key,
    required this.leadingText,
    required this.linkText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(leadingText,
            style: context.textStyles.bodyMedium?.copyWith(color: context.palette.textSecondary)),
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            textStyle: context.textStyles.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          child: Text(linkText),
        ),
      ],
    );
  }
}
