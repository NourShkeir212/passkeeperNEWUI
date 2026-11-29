import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pinput/pinput.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../cubits/secret_vault_cubit.dart';
import '../cubits/secret_vault_states.dart';

class SecretVaultPinScreen extends StatefulWidget {
  final bool isSetup;

  /// When true (the "Update PIN" flow, pushed as its own route) the screen
  /// closes itself once the new PIN is saved.
  final bool popOnSuccess;

  const SecretVaultPinScreen({super.key, required this.isSetup, this.popOnSuccess = false});

  @override
  State<SecretVaultPinScreen> createState() => _SecretVaultPinScreenState();
}

class _SecretVaultPinScreenState extends State<SecretVaultPinScreen> {
  final _pinController = TextEditingController();
  final _focusNode = FocusNode();
  bool _hasError = false;
  int _shakeKey = 0;

  @override
  void dispose() {
    _pinController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = context.colors;
    final palette = context.palette;

    final defaultPinTheme = PinTheme(
      width: 60,
      height: 64,
      textStyle: context.textStyles.headlineSmall,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: scheme.outline),
      ),
    );

    return BlocListener<SecretVaultCubit, SecretVaultState>(
      listener: (context, state) {
        if (state is SecretVaultError) {
          HapticFeedback.heavyImpact();
          setState(() {
            _hasError = true;
            _shakeKey++;
          });
          _pinController.clear();
          _focusNode.requestFocus();
        } else if (widget.popOnSuccess &&
            (state is SecretVaultUnlocked || state is SecretVaultLoaded)) {
          Navigator.of(context).maybePop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.isSetup ? l10n.secretVaultPinScreenSetupTitle : l10n.secretVaultPinScreenEnterTitle),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppBreakpoints.formMaxWidth),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      gradient: palette.brandGradient,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: scheme.primary.withValues(alpha: 0.3),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Icon(AppIcons.shieldSecurity, size: 44, color: Colors.white),
                  ).animate().scale(begin: const Offset(0.8, 0.8), curve: Curves.easeOutBack, duration: 500.ms),
                  const SizedBox(height: AppSpacing.xxl),
                  Text(
                    widget.isSetup ? l10n.secretVaultPinScreenSetPinHeader : l10n.secretVaultPinScreenUnlockHeader,
                    style: context.textStyles.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.secretVaultPinScreenInstruction,
                    style: context.textStyles.bodyMedium?.copyWith(color: palette.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xxxl),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Pinput(
                      key: ValueKey(_shakeKey),
                      length: 4,
                      controller: _pinController,
                      focusNode: _focusNode,
                      obscureText: true,
                      obscuringCharacter: '●',
                      autofocus: true,
                      defaultPinTheme: defaultPinTheme,
                      focusedPinTheme: defaultPinTheme.copyWith(
                        decoration: defaultPinTheme.decoration!.copyWith(
                          border: Border.all(color: scheme.primary, width: 2),
                          boxShadow: [
                            BoxShadow(color: scheme.primary.withValues(alpha: 0.15), blurRadius: 12),
                          ],
                        ),
                      ),
                      submittedPinTheme: defaultPinTheme.copyWith(
                        decoration: defaultPinTheme.decoration!.copyWith(
                          color: scheme.primaryContainer.withValues(alpha: 0.5),
                          border: Border.all(color: scheme.primary.withValues(alpha: 0.4)),
                        ),
                      ),
                      forceErrorState: _hasError,
                      errorPinTheme: defaultPinTheme.copyWith(
                        decoration: defaultPinTheme.decoration!.copyWith(
                          color: palette.dangerContainer,
                          border: Border.all(color: palette.danger, width: 1.5),
                        ),
                      ),
                      errorBuilder: (errorText, pin) => Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.md),
                        child: Text(
                          l10n.errorIncorrectPin,
                          textAlign: TextAlign.center,
                          style: context.textStyles.bodyMedium?.copyWith(color: palette.danger),
                        ),
                      ),
                      onChanged: (_) {
                        if (_hasError) setState(() => _hasError = false);
                      },
                      onCompleted: (pin) {
                        final cubit = context.read<SecretVaultCubit>();
                        if (widget.isSetup) {
                          cubit.setupVault(pin);
                        } else {
                          cubit.unlockVault(pin);
                        }
                      },
                    ).animate(key: ValueKey('shake-$_shakeKey'), target: _shakeKey > 0 ? 1 : 0).shakeX(hz: 5, amount: 6),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  BlocBuilder<SecretVaultCubit, SecretVaultState>(
                    builder: (context, state) => AnimatedOpacity(
                      opacity: state is SecretVaultLoading ? 1 : 0,
                      duration: AppDurations.fast,
                      child: const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
