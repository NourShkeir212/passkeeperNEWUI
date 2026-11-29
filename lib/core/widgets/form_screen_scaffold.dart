import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';
import 'service_avatar.dart';

/// Layout for single-purpose form screens (change password, delete account,
/// decoy setup): app bar, hero icon, title, description, content and an
/// optional sticky bottom action.
class FormScreenScaffold extends StatelessWidget {
  final String? appBarTitle;
  final IconData icon;
  final Color? iconColor;
  final String title;
  final String description;
  final Widget child;
  final Widget? bottomAction;

  const FormScreenScaffold({
    super.key,
    this.appBarTitle,
    required this.icon,
    this.iconColor,
    required this.title,
    required this.description,
    required this.child,
    this.bottomAction,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: appBarTitle != null ? Text(appBarTitle!) : null),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, AppSpacing.xxl),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: AppBreakpoints.formMaxWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: IconBadge(icon: icon, color: iconColor, size: 56),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(title, style: context.textStyles.headlineSmall),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          description,
                          style: context.textStyles.bodyMedium?.copyWith(color: context.palette.textSecondary),
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        child,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (bottomAction != null)
              Container(
                padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, AppSpacing.md),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: context.colors.outlineVariant)),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: AppBreakpoints.formMaxWidth),
                    child: bottomAction,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
