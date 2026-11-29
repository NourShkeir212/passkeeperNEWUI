import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secure_accounts/l10n/app_localizations.dart';

import '../../../../core/services/biometric_service.dart';
import '../../../../core/services/navigation_service.dart';
import '../../../../core/services/settings_service.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../home/home_screen.dart';
import '../../auth_error_text.dart';
import '../../cubit/auth_cubit/cubit.dart';
import '../../cubit/auth_cubit/states.dart';
import '../../widgets/auth_scaffold.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = true;
  bool _canUseBiometrics = false;
  bool _forcePasswordUnlock = false;

  @override
  void initState() {
    super.initState();
    _initializeScreen();
  }

  /// Checks biometric availability and the password-reminder counter.
  Future<void> _initializeScreen() async {
    final settingsService = SettingsService();
    final results = await Future.wait([
      BiometricService.canCheckBiometrics(),
      settingsService.loadBiometricPreference(),
      settingsService.loadPasswordReminderFrequency(),
      settingsService.loadBiometricUnlockCount(),
    ]);

    final canUseBiometrics = results[0] as bool;
    final biometricsEnabled = results[1] as bool;
    final reminderFrequency = results[2] as int;
    final unlockCount = results[3] as int;

    // Every N biometric unlocks, ask for the master password so the user
    // keeps remembering it.
    final forcePassword = reminderFrequency > 0 && unlockCount >= reminderFrequency;

    if (!mounted) return;
    setState(() {
      _canUseBiometrics = canUseBiometrics && biometricsEnabled;
      _forcePasswordUnlock = forcePassword;
      _isLoading = false;
    });

    if (_canUseBiometrics && !_forcePasswordUnlock) {
      _unlockWithBiometrics();
    }
  }

  /// Unlocks with biometrics and opens the REAL vault.
  Future<void> _unlockWithBiometrics() async {
    final l10n = AppLocalizations.of(context)!;
    final authCubit = context.read<AuthCubit>();
    final isAuthenticated = await BiometricService.authenticate(l10n.biometricPromptReason);
    if (!isAuthenticated || !mounted) return;

    await SettingsService().incrementBiometricUnlockCount();
    final unlocked = await authCubit.unlockWithStoredPassword();
    if (!unlocked && mounted) {
      // No stored password (for example after a reset): fall back to the password.
      setState(() => _forcePasswordUnlock = true);
    }
  }

  /// Unlocks with the typed password, which can be the real or the decoy one.
  void _unlockWithPassword() {
    FocusScope.of(context).unfocus();
    if (_passwordController.text.isEmpty) return;
    SettingsService().resetBiometricUnlockCount();
    context.read<AuthCubit>().unlockWithPassword(_passwordController.text);
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          NavigationService.pushAndRemoveUntil(const HomeScreen());
        } else if (state is AuthFailure) {
          _passwordController.clear();
          AppSnackbar.error(context, localizeAuthError(l10n, state.error));
        }
      },
      child: _isLoading
          ? const Scaffold(body: AppLoadingView())
          : AuthScaffold(
              title: l10n.lockScreenHeadline,
              subtitle: _canUseBiometrics && !_forcePasswordUnlock
                  ? l10n.lockScreenSubtitle
                  : l10n.lockScreenHint,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_canUseBiometrics && !_forcePasswordUnlock) ...[
                    _BiometricButton(label: l10n.unlockButton, onTap: _unlockWithBiometrics),
                    const SizedBox(height: AppSpacing.xl),
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                          child: Text(l10n.lockScreenOr, style: context.textStyles.labelMedium),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                  CustomTextField(
                    controller: _passwordController,
                    labelText: l10n.lockScreenPasswordUnlock,
                    prefixIcon: AppIcons.lock,
                    isPassword: !_isPasswordVisible,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _unlockWithPassword(),
                    suffixIcon: IconButton(
                      tooltip: _isPasswordVisible ? l10n.actionHidePassword : l10n.actionShowPassword,
                      icon: Icon(_isPasswordVisible ? AppIcons.eyeSlash : AppIcons.eye, size: 20),
                      onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  BlocBuilder<AuthCubit, AuthState>(
                    builder: (context, state) => AppButton(
                      onPressed: _unlockWithPassword,
                      label: l10n.lockScreenUnlockButton,
                      icon: AppIcons.unlock,
                      isLoading: state is AuthLoading,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(AppIcons.shield, size: 16, color: palette.textTertiary),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(l10n.authTagline,
                            style: context.textStyles.bodySmall?.copyWith(color: palette.textTertiary)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

class _BiometricButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _BiometricButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Material(
      color: scheme.primaryContainer.withValues(alpha: context.isDark ? 0.5 : 0.7),
      borderRadius: AppRadius.lgAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.lgAll,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: scheme.surface,
                  shape: BoxShape.circle,
                ),
                child: Icon(AppIcons.fingerprint, size: 32, color: scheme.primary),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(label,
                  style: context.textStyles.titleSmall?.copyWith(color: scheme.onPrimaryContainer)),
            ],
          ),
        ),
      ),
    );
  }
}
