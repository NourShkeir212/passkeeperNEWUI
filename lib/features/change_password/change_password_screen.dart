import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secure_accounts/l10n/app_localizations.dart';

import '../../core/theme/app_icons.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/form_screen_scaffold.dart';
import '../../core/widgets/password_validation_rules.dart';
import '../home/cubit/account_cubit/cubit.dart';
import '../settings/cubit/cubit.dart';
import '../settings/cubit/states.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ChangePasswordCubit(),
      child: const ChangePasswordView(),
    );
  }
}

class ChangePasswordView extends StatefulWidget {
  const ChangePasswordView({super.key});

  @override
  State<ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends State<ChangePasswordView> {
  // Owned by the State so typed text survives rebuilds.
  final _formKey = GlobalKey<FormState>();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validateNewPassword(String? value) {
    final l10n = AppLocalizations.of(context)!;
    if (value == null || value.isEmpty) return l10n.validationEnterPassword;
    if (value.length < 8) return l10n.signUpScreenPasswordRuleLength;
    if (!RegExp(r'[a-zA-Z]').hasMatch(value) ||
        !RegExp(r'[0-9]').hasMatch(value) ||
        !RegExp(r'[^a-zA-Z0-9]').hasMatch(value)) {
      return l10n.validationPasswordRules;
    }
    return null;
  }

  void _submitChange() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      context.read<SettingsCubit>().changeMasterPassword(
            context: context,
            oldPassword: _oldPasswordController.text,
            newPassword: _newPasswordController.text,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<SettingsCubit, SettingsState>(
      listener: (context, state) {
        if (state is ChangePasswordSuccess) {
          // Reload the list so it holds the re-encrypted data.
          context.read<AccountCubit>().loadAccounts(showLoading: false);
          AppSnackbar.success(context, l10n.feedbackPasswordChanged);
          Navigator.of(context).pop();
        } else if (state is ChangePasswordFailure) {
          AppSnackbar.error(context, state.error);
        }
      },
      child: FormScreenScaffold(
        icon: AppIcons.password,
        title: l10n.changePasswordTitle,
        description: l10n.changePasswordSubHeader,
        bottomAction: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, state) => AppButton(
            onPressed: _submitChange,
            label: l10n.changePasswordSaveButton,
            icon: AppIcons.check,
            isLoading: state is SettingsLoading,
          ),
        ),
        child: Form(
          key: _formKey,
          child: BlocBuilder<ChangePasswordCubit, ChangePasswordState>(
            builder: (context, state) {
              final cubit = context.read<ChangePasswordCubit>();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CustomTextField(
                    controller: _oldPasswordController,
                    labelText: l10n.changePasswordCurrent,
                    prefixIcon: AppIcons.lock,
                    isPassword: !state.isCurrentPasswordVisible,
                    textInputAction: TextInputAction.next,
                    validator: (v) => (v == null || v.isEmpty) ? l10n.validationPasswordEmpty : null,
                    suffixIcon: _VisibilityButton(
                      visible: state.isCurrentPasswordVisible,
                      onTap: cubit.toggleCurrentPasswordVisibility,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  CustomTextField(
                    controller: _newPasswordController,
                    labelText: l10n.changePasswordNew,
                    prefixIcon: AppIcons.key,
                    isPassword: !state.isNewPasswordVisible,
                    textInputAction: TextInputAction.next,
                    validator: _validateNewPassword,
                    onChanged: cubit.validatePasswordRealtime,
                    suffixIcon: _VisibilityButton(
                      visible: state.isNewPasswordVisible,
                      onTap: cubit.toggleNewPasswordVisibility,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PasswordValidationRules(
                    isChange: true,
                    hasMinLength: state.hasMinLength,
                    hasLetter: state.hasLetter,
                    hasDigit: state.hasDigit,
                    hasSpecialChar: state.hasSpecialChar,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomTextField(
                    controller: _confirmPasswordController,
                    labelText: l10n.changePasswordConfirm,
                    prefixIcon: AppIcons.key,
                    isPassword: !state.isConfirmPasswordVisible,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submitChange(),
                    validator: (value) => value != _newPasswordController.text
                        ? l10n.validationPasswordsNoMatch
                        : null,
                    suffixIcon: _VisibilityButton(
                      visible: state.isConfirmPasswordVisible,
                      onTap: cubit.toggleConfirmPasswordVisibility,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _VisibilityButton extends StatelessWidget {
  final bool visible;
  final VoidCallback onTap;
  const _VisibilityButton({required this.visible, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return IconButton(
      tooltip: visible ? l10n.actionHidePassword : l10n.actionShowPassword,
      icon: Icon(visible ? AppIcons.eyeClosed : AppIcons.eye, size: 20),
      onPressed: onTap,
    );
  }
}
