import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_icons.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_dialogs.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/form_screen_scaffold.dart';
import '../../l10n/app_localizations.dart';
import '../auth/cubit/auth_cubit/cubit.dart';
import '../settings/cubit/cubit.dart';
import '../settings/cubit/states.dart';
import 'cubit/delete_account_cubit.dart';

class DeleteAccountScreen extends StatelessWidget {
  const DeleteAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DeleteAccountCubit(),
      child: const DeleteAccountView(),
    );
  }
}

class DeleteAccountView extends StatefulWidget {
  const DeleteAccountView({super.key});

  @override
  State<DeleteAccountView> createState() => _DeleteAccountViewState();
}

class _DeleteAccountViewState extends State<DeleteAccountView> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _confirmAndDelete() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;
    final settingsCubit = context.read<SettingsCubit>();

    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.dialogConfirmDeleteAllDataTitle,
      message: l10n.dialogConfirmDeleteAllDataContent,
      confirmLabel: l10n.dialogDeleteForever,
      destructive: true,
      icon: AppIcons.deleteProfile,
    );
    if (confirmed && mounted) {
      settingsCubit.deleteUserAccount(_passwordController.text, context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;

    return BlocListener<SettingsCubit, SettingsState>(
      listener: (context, state) {
        if (state is DeleteUserSuccess) {
          context.read<AuthCubit>().logout();
        } else if (state is DeleteUserFailure) {
          AppSnackbar.error(context, state.error);
        }
      },
      child: FormScreenScaffold(
        appBarTitle: l10n.deleteAccountScreenTitle,
        icon: AppIcons.warning,
        iconColor: palette.danger,
        title: l10n.deleteAccountWarningTitle,
        description: l10n.deleteAccountWarningBody,
        bottomAction: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, state) => AppButton.danger(
            onPressed: _confirmAndDelete,
            label: l10n.settingsDeleteAllData,
            icon: AppIcons.delete,
            isLoading: state is SettingsLoading,
          ),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: palette.dangerContainer,
                  borderRadius: AppRadius.mdAll,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(AppIcons.info, color: palette.danger, size: 20),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        l10n.deleteAccountConfirmationPrompt,
                        style: context.textStyles.bodyMedium?.copyWith(
                          color: palette.danger,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              BlocBuilder<DeleteAccountCubit, DeleteAccountState>(
                builder: (context, state) {
                  return CustomTextField(
                    controller: _passwordController,
                    labelText: l10n.changePasswordCurrent,
                    prefixIcon: AppIcons.password,
                    isPassword: !state.isPasswordVisible,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _confirmAndDelete(),
                    validator: (value) =>
                        (value == null || value.isEmpty) ? l10n.validationPasswordEmpty : null,
                    suffixIcon: IconButton(
                      tooltip: state.isPasswordVisible ? l10n.actionHidePassword : l10n.actionShowPassword,
                      icon: Icon(state.isPasswordVisible ? AppIcons.eyeClosed : AppIcons.eye, size: 20),
                      onPressed: () => context.read<DeleteAccountCubit>().togglePasswordVisibility(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
