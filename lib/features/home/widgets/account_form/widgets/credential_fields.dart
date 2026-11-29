import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/widgets/custom_text_field.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../cubit/account_form/account_form_cubit.dart';
import '../../../cubit/account_form/account_form_state.dart';
import '../../../cubit/category_cubit/states.dart';
import '../../password_generator_dialog.dart';
import 'password_strength.dart';

class CredentialFields extends StatelessWidget {
  final AccountFormState formState;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final CategoryState categoryState;
  final VoidCallback onSuggestUsername;

  const CredentialFields({
    super.key,
    required this.formState,
    required this.usernameController,
    required this.passwordController,
    required this.categoryState,
    required this.onSuggestUsername,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final showSuggestBtn =
        categoryState is CategoryLoaded && (categoryState as CategoryLoaded).categories.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomTextField(
          controller: usernameController,
          labelText: l10n.accountFormUsernameHint,
          prefixIcon: AppIcons.user,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.username, AutofillHints.email],
          validator: (v) => (v == null || v.isEmpty) ? l10n.validationEnterUsername : null,
          suffixIcon: showSuggestBtn
              ? IconButton(
                  tooltip: l10n.accountFormSuggestUsername,
                  icon: const Icon(AppIcons.magic, size: 20),
                  onPressed: onSuggestUsername,
                )
              : null,
        ),
        const SizedBox(height: AppSpacing.md),
        CustomTextField(
          controller: passwordController,
          labelText: l10n.accountDetailsPassword,
          prefixIcon: AppIcons.lock,
          isPassword: !formState.isPasswordVisible,
          style: formState.isPasswordVisible
              ? AppTextStyles.mono.copyWith(fontSize: 16, color: Theme.of(context).colorScheme.onSurface)
              : null,
          validator: (v) => (v == null || v.isEmpty) ? l10n.validationEnterPassword : null,
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: formState.isPasswordVisible
                    ? l10n.actionHidePassword
                    : l10n.actionShowPassword,
                icon: Icon(formState.isPasswordVisible ? AppIcons.eyeSlash : AppIcons.eye, size: 20),
                onPressed: () => context.read<AccountFormCubit>().togglePasswordVisibility(),
              ),
              IconButton(
                tooltip: l10n.passwordGeneratorTooltip,
                icon: const Icon(AppIcons.generator, size: 20),
                onPressed: () async {
                  final newPassword = await showPasswordGeneratorSheet(context);
                  if (newPassword != null && newPassword.isNotEmpty) {
                    passwordController.text = newPassword;
                  }
                },
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        PasswordStrengthIndicator(strength: formState.passwordStrength),
      ],
    );
  }
}
