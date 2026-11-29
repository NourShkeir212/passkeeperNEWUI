import 'package:flutter/material.dart';

import '../../../core/services/password_generator_service.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/password_strength.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/widgets/account_form/widgets/password_strength.dart';

/// Generator controls: a live preview, a strength meter, a length slider and
/// character-class switches. Reports each new password through [onChanged].
class PasswordGeneratorPanel extends StatefulWidget {
  final ValueChanged<String> onChanged;

  /// Widgets shown under the preview (for example Copy or Use buttons).
  final Widget Function(BuildContext context, String password, VoidCallback regenerate)?
      actionsBuilder;

  const PasswordGeneratorPanel({super.key, required this.onChanged, this.actionsBuilder});

  @override
  State<PasswordGeneratorPanel> createState() => _PasswordGeneratorPanelState();
}

class _PasswordGeneratorPanelState extends State<PasswordGeneratorPanel> {
  double _length = 16;
  bool _includeUppercase = true;
  bool _includeNumbers = true;
  bool _includeSymbols = true;
  String _password = '';

  @override
  void initState() {
    super.initState();
    _generate(notify: false);
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.onChanged(_password));
  }

  void _generate({bool notify = true}) {
    final next = PasswordGeneratorService.generatePassword(
      length: _length.toInt(),
      includeUppercase: _includeUppercase,
      includeNumbers: _includeNumbers,
      includeSymbols: _includeSymbols,
    );
    setState(() => _password = next);
    if (notify) widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnimatedSwitcher(
                duration: AppDurations.medium,
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0, 0.15), end: Offset.zero).animate(anim),
                    child: child,
                  ),
                ),
                child: SelectableText(
                  _password,
                  key: ValueKey(_password),
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.ltr,
                  style: AppTextStyles.mono.copyWith(
                    fontSize: _length > 24 ? 17 : 21,
                    fontWeight: FontWeight.w600,
                    color: palette.textPrimary,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              PasswordStrengthIndicator(strength: PasswordStrength.score(_password), showWhenEmpty: true),
              if (widget.actionsBuilder != null) ...[
                const SizedBox(height: AppSpacing.lg),
                widget.actionsBuilder!(context, _password, _generate),
              ],
            ],
          ),
        ),
        SectionHeader(title: l10n.generatorOptions),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
                child: Row(
                  children: [
                    Text(l10n.passwordGeneratorLength, style: context.textStyles.titleSmall),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: context.colors.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        '${_length.toInt()}',
                        style: context.textStyles.labelLarge
                            ?.copyWith(color: context.colors.onPrimaryContainer),
                      ),
                    ),
                  ],
                ),
              ),
              Slider(
                value: _length,
                min: 8,
                max: 32,
                divisions: 24,
                label: _length.toInt().toString(),
                onChanged: (value) {
                  setState(() => _length = value);
                  _generate();
                },
              ),
              const Divider(indent: AppSpacing.lg, endIndent: AppSpacing.lg),
              _OptionSwitch(
                title: l10n.passwordGeneratorUppercase,
                sample: 'ABC',
                value: _includeUppercase,
                onChanged: (v) {
                  setState(() => _includeUppercase = v);
                  _generate();
                },
              ),
              _OptionSwitch(
                title: l10n.passwordGeneratorNumbers,
                sample: '123',
                value: _includeNumbers,
                onChanged: (v) {
                  setState(() => _includeNumbers = v);
                  _generate();
                },
              ),
              _OptionSwitch(
                title: l10n.passwordGeneratorSymbols,
                sample: '#\$&',
                value: _includeSymbols,
                onChanged: (v) {
                  setState(() => _includeSymbols = v);
                  _generate();
                },
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.sm),
                child: Row(
                  children: [
                    Icon(AppIcons.info, size: 16, color: palette.textTertiary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(l10n.generatorLowercaseNote, style: context.textStyles.bodySmall),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OptionSwitch extends StatelessWidget {
  final String title;
  final String sample;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _OptionSwitch({
    required this.title,
    required this.sample,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      title: Text(title, style: context.textStyles.titleSmall),
      secondary: Container(
        width: 44,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.colors.surfaceContainer,
          borderRadius: AppRadius.smAll,
        ),
        child: Text(
          sample,
          textDirection: TextDirection.ltr,
          style: AppTextStyles.mono.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: context.palette.textSecondary,
          ),
        ),
      ),
    );
  }
}
