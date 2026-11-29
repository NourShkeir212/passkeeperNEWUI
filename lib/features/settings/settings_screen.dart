import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/localization/locale_cubit.dart';
import '../../core/services/database_services.dart';
import '../../core/services/session_manager.dart';
import '../../core/services/settings_service.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/theme_cubit.dart';
import '../../core/widgets/app_dialogs.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/option_picker_sheet.dart';
import '../../core/widgets/responsive_center.dart';
import '../../core/widgets/service_avatar.dart';
import '../../core/widgets/state_views.dart';
import '../../l10n/app_localizations.dart';
import '../about_screen/about_screen.dart';
import '../auth/cubit/auth_cubit/cubit.dart';
import '../auth/vault_unlock.dart';
import '../change_password/change_password_screen.dart';
import '../create_decoy/create_decoy_screen.dart';
import '../delete_account/delete_account_screen.dart';
import '../home/cubit/account_cubit/cubit.dart';
import '../home/cubit/category_cubit/cubit.dart';
import '../manage_categories/manage_categories_screen.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';
import 'widgets/settings_tiles.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SettingsCubit(SettingsService(), DatabaseService())..loadSettings(),
      child: const SettingsView(),
    );
  }
}

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Sign-out and lock navigation is handled by the home shell.
    return BlocListener<SettingsCubit, SettingsState>(
      listener: (context, state) {
        if (state is SettingsExporting || state is SettingsImporting) {
          showAppProgressDialog(
            context,
            message: state is SettingsExporting ? l10n.feedbackExporting : l10n.feedbackImporting,
          );
        } else if (state is SettingsExportSuccess) {
          Navigator.of(context).pop();
          if (state.message != null) AppSnackbar.success(context, state.message!);
        } else if (state is SettingsImportSuccess) {
          Navigator.of(context).pop();
          AppSnackbar.success(context, state.message);
        } else if (state is SettingsExportFailure) {
          Navigator.of(context).pop();
          AppSnackbar.error(context, l10n.errorExportFailed(state.error));
        } else if (state is SettingsImportFailure) {
          Navigator.of(context).pop();
          AppSnackbar.error(context, l10n.errorImportFailed(state.error));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 64,
          titleSpacing: AppSpacing.screen,
          automaticallyImplyLeading: false,
          title: Text(l10n.settingsScreenTitle, style: context.textStyles.headlineSmall),
        ),
        body: BlocBuilder<SettingsCubit, SettingsState>(
          buildWhen: (_, current) => current is SettingsInitial || current is SettingsLoading,
          builder: (context, settingsState) {
            if (settingsState is! SettingsInitial) return const AppLoadingView();
            final isRealProfile = SessionManager.currentSessionProfileTag == 'real';
            final sections = <Widget>[
              if (settingsState.currentUser != null)
                _ProfileCard(username: settingsState.currentUser!.username),
              _appearanceGroup(context, l10n),
              _securityGroup(context, l10n, settingsState),
              _organizationGroup(context, l10n),
              _dataGroup(context, l10n),
              if (isRealProfile) _decoyGroup(context, l10n, settingsState),
              _aboutGroup(context, l10n),
              _dangerGroup(context, l10n),
            ];
            return ResponsiveCenter(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.huge),
                itemCount: sections.length,
                itemBuilder: (context, i) => sections[i]
                    .animate()
                    .fadeIn(duration: AppDurations.medium, delay: (25 * i).ms)
                    .slideY(begin: 0.04, curve: AppDurations.curve),
              ),
            );
          },
        ),
      ),
    );
  }

  // --- APPEARANCE ---
  Widget _appearanceGroup(BuildContext context, AppLocalizations l10n) {
    return SettingsGroup(
      title: l10n.settingsAppearance,
      children: [
        SettingsControlTile(
          icon: AppIcons.palette,
          title: l10n.settingsThemeTitle,
          control: BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, themeState) => SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: ThemeMode.light, icon: const Icon(AppIcons.sun, size: 18), label: Text(l10n.settingsThemeLight)),
                ButtonSegment(value: ThemeMode.dark, icon: const Icon(AppIcons.moon, size: 18), label: Text(l10n.settingsThemeDark)),
                ButtonSegment(value: ThemeMode.system, icon: const Icon(AppIcons.auto, size: 18), label: Text(l10n.settingsThemeSystem)),
              ],
              selected: {themeState.themeMode},
              onSelectionChanged: (s) => context.read<ThemeCubit>().setTheme(s.first),
            ),
          ),
        ),
        SettingsControlTile(
          icon: AppIcons.language,
          title: l10n.settingsLanguage,
          control: BlocBuilder<LocaleCubit, LocaleState>(
            builder: (context, localeState) => SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: 'en', label: Text(l10n.settingsLangEnglish)),
                ButtonSegment(value: 'ar', label: Text(l10n.settingsLangArabic)),
                ButtonSegment(value: 'system', label: Text(l10n.settingsLangAuto)),
              ],
              selected: {localeState.locale?.languageCode ?? 'system'},
              onSelectionChanged: (s) {
                final selection = s.first;
                if (selection == 'system') {
                  context.read<LocaleCubit>().clearLocale();
                } else {
                  context.read<LocaleCubit>().setLocale(Locale(selection));
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  // --- SECURITY ---
  Widget _securityGroup(BuildContext context, AppLocalizations l10n, SettingsInitial settingsState) {
    final settingsCubit = context.read<SettingsCubit>();

    String reminderLabel(int value) => value == 0
        ? l10n.settingsPasswordReminderNever
        : l10n.settingsPasswordReminderUnlocks(value);

    return SettingsGroup(
      title: l10n.settingsSecurity,
      children: [
        // Only offer biometrics when the device hardware supports it.
        if (settingsState.canCheckBiometrics)
          SettingsTile(
            icon: AppIcons.fingerprint,
            title: l10n.settingsBiometricTitle,
            subtitle: l10n.settingsBiometricSubtitle,
            onTap: () => _onBiometricChanged(context, l10n, settingsState, !settingsState.isBiometricEnabled),
            trailing: Switch(
              value: settingsState.isBiometricEnabled,
              onChanged: (v) => _onBiometricChanged(context, l10n, settingsState, v),
            ),
          ),
        SettingsTile(
          icon: AppIcons.password,
          title: l10n.changePasswordTitle,
          subtitle: l10n.settingsChangePasswordSubtitle,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MultiBlocProvider(
                providers: [
                  BlocProvider.value(value: settingsCubit),
                  BlocProvider.value(value: context.read<AccountCubit>()),
                ],
                child: const ChangePasswordScreen(),
              ),
            ),
          ),
        ),
        SettingsTile(
          icon: AppIcons.timer,
          title: l10n.settingsAutoLockTitle,
          value: l10n.settingsAutoLockMinutes(settingsState.autoLockMinutes),
          onTap: () async {
            final value = await showOptionPicker<int>(
              context,
              title: l10n.settingsAutoLockTitle,
              selected: settingsState.autoLockMinutes,
              options: [
                for (final m in const [1, 5, 15, 30])
                  PickerOption(value: m, label: l10n.settingsAutoLockMinutes(m), icon: AppIcons.timer),
              ],
            );
            if (value != null) settingsCubit.changeAutoLockTime(value);
          },
        ),
        SettingsTile(
          icon: AppIcons.reminder,
          title: l10n.settingsPasswordReminderTitle,
          subtitle: l10n.settingsPasswordReminderSubtitle,
          value: reminderLabel(settingsState.passwordReminderFrequency),
          onTap: () async {
            final value = await showOptionPicker<int>(
              context,
              title: l10n.settingsPasswordReminderTitle,
              subtitle: l10n.settingsPasswordReminderSubtitle,
              selected: settingsState.passwordReminderFrequency,
              options: [
                for (final v in const [0, 5, 10, 20]) PickerOption(value: v, label: reminderLabel(v)),
              ],
            );
            if (value != null) settingsCubit.changePasswordReminderFrequency(value);
          },
        ),
      ],
    );
  }

  Future<void> _onBiometricChanged(
    BuildContext context,
    AppLocalizations l10n,
    SettingsInitial settingsState,
    bool newValue,
  ) async {
    final settingsCubit = context.read<SettingsCubit>();

    // Biometrics must be enrolled on the device first.
    if (!settingsState.hasBiometricsEnrolled) {
      await showAppInfoDialog(
        context,
        title: l10n.biometricNotSetUpTitle,
        message: l10n.biometricNotSetUpContent,
        icon: AppIcons.fingerprint,
        warning: true,
      );
      return;
    }

    if (newValue) {
      settingsCubit.toggleBiometrics(true);
      return;
    }

    // Turning biometrics off while a decoy exists needs a warning.
    if (settingsState.decoyUser != null) {
      final confirmed = await showAppConfirmDialog(
        context,
        title: l10n.dialogDisableBiometricsTitle,
        message: l10n.dialogDisableBiometricsContent,
        confirmLabel: l10n.dialogDisableButton,
        destructive: true,
        icon: AppIcons.fingerprint,
      );
      if (confirmed) settingsCubit.toggleBiometrics(false);
    } else {
      settingsCubit.toggleBiometrics(false);
    }
  }

  // --- ORGANIZATION ---
  Widget _organizationGroup(BuildContext context, AppLocalizations l10n) {
    return SettingsGroup(
      title: l10n.settingsOrganization,
      children: [
        SettingsTile(
          icon: AppIcons.category,
          title: l10n.manageCategoriesTitle,
          subtitle: l10n.settingsManageCategoriesSubtitle,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MultiBlocProvider(
                providers: [
                  BlocProvider.value(value: context.read<CategoryCubit>()),
                  BlocProvider.value(value: context.read<AccountCubit>()),
                ],
                child: const ManageCategoriesScreen(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // --- DATA ---
  Widget _dataGroup(BuildContext context, AppLocalizations l10n) {
    return SettingsGroup(
      title: l10n.settingsDataManagement,
      children: [
        SettingsTile(
          icon: AppIcons.import,
          iconColor: context.palette.info,
          title: l10n.settingsImportTitle,
          subtitle: l10n.settingsImportSubtitle,
          onTap: () async {
            final settingsCubit = context.read<SettingsCubit>();
            final accountCubit = context.read<AccountCubit>();
            final categoryCubit = context.read<CategoryCubit>();
            final unlocked = await ensureVaultUnlocked(
              context,
              title: l10n.dialogUnlockToImportTitle,
              content: l10n.dialogUnlockToImportContent,
            );
            if (!unlocked || !context.mounted) return;
            settingsCubit.importData(
              accountCubit: accountCubit,
              categoryCubit: categoryCubit,
              context: context,
            );
          },
        ),
        SettingsTile(
          icon: AppIcons.export,
          iconColor: context.palette.info,
          title: l10n.settingsExportTitle,
          subtitle: l10n.settingsExportSubtitle,
          onTap: () => context.read<SettingsCubit>().exportData(),
        ),
      ],
    );
  }

  // --- DECOY VAULT (real profile only) ---
  Widget _decoyGroup(BuildContext context, AppLocalizations l10n, SettingsInitial settingsState) {
    final palette = context.palette;
    final decoy = settingsState.decoyUser;

    return SettingsGroup(
      title: l10n.decoyVaultTitle,
      children: decoy != null
          ? [
              SettingsTile(
                icon: AppIcons.decoy,
                iconColor: palette.success,
                title: l10n.decoyVaultActive,
                subtitle: '${l10n.decoyAccountUserName}: ${decoy.username}',
                trailing: Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                  decoration: BoxDecoration(color: palette.success, shape: BoxShape.circle),
                ),
              ),
              SettingsTile(
                icon: AppIcons.refresh,
                title: l10n.decoyVaultReset,
                destructive: true,
                onTap: () async {
                  final settingsCubit = context.read<SettingsCubit>();
                  final confirmed = await showAppConfirmDialog(
                    context,
                    title: l10n.decoyResetConfirmTitle,
                    message: l10n.decoyResetConfirmContent,
                    confirmLabel: l10n.decoyResetButton,
                    destructive: true,
                  );
                  if (confirmed) settingsCubit.resetDecoyVault();
                },
              ),
            ]
          : [
              SettingsTile(
                icon: AppIcons.decoy,
                iconColor: context.colors.secondary,
                title: l10n.decoyVaultCreate,
                subtitle: l10n.decoyVaultSubtitle,
                onTap: () {
                  if (settingsState.realUser == null) {
                    AppSnackbar.error(context, l10n.errorLoadUserData);
                    return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MultiBlocProvider(
                        providers: [
                          BlocProvider.value(value: context.read<AuthCubit>()),
                          BlocProvider.value(value: context.read<SettingsCubit>()),
                        ],
                        child: CreateDecoyScreen(realUser: settingsState.realUser!),
                      ),
                    ),
                  );
                },
              ),
            ],
    );
  }

  // --- ABOUT ---
  Widget _aboutGroup(BuildContext context, AppLocalizations l10n) {
    return SettingsGroup(
      title: l10n.aboutTitle,
      children: [
        SettingsTile(
          icon: AppIcons.about,
          title: l10n.aboutScreenTitle,
          value: l10n.aboutScreenVersion,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen())),
        ),
      ],
    );
  }

  // --- ACCOUNT / DANGER ZONE ---
  Widget _dangerGroup(BuildContext context, AppLocalizations l10n) {
    return SettingsGroup(
      title: l10n.settingsDangerZone,
      titleColor: context.palette.danger,
      children: [
        SettingsTile(
          icon: AppIcons.logout,
          title: l10n.settingsLogout,
          subtitle: l10n.settingsLogoutSubtitle,
          destructive: true,
          onTap: () async {
            final authCubit = context.read<AuthCubit>();
            final confirmed = await showAppConfirmDialog(
              context,
              title: l10n.dialogConfirmLogoutTitle,
              message: l10n.dialogConfirmLogoutContent,
              confirmLabel: l10n.dialogLogoutButton,
              destructive: true,
              icon: AppIcons.logout,
            );
            if (confirmed) authCubit.logout();
          },
        ),
        SettingsTile(
          icon: AppIcons.deleteProfile,
          title: l10n.settingsDeleteAllData,
          subtitle: l10n.settingsDeleteAllDataSubtitle,
          destructive: true,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MultiBlocProvider(
                providers: [
                  BlocProvider.value(value: context.read<SettingsCubit>()),
                  BlocProvider.value(value: context.read<AuthCubit>()),
                ],
                child: const DeleteAccountScreen(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final String username;
  const _ProfileCard({required this.username});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = username;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          gradient: context.palette.brandGradient,
          borderRadius: AppRadius.xlAll,
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
              ),
              child: Text(
                name.isEmpty ? '?' : ServiceAvatar.initialsFor(name),
                style: context.textStyles.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.settingsSignedInAs,
                    style: context.textStyles.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.75)),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.titleLarge?.copyWith(color: Colors.white),
                  ),
                ],
              ),
            ),
            Icon(AppIcons.shieldBold, color: Colors.white.withValues(alpha: 0.85), size: 28),
          ],
        ),
      ),
    );
  }
}
