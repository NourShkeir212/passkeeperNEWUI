import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/navigation_service.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/password_validation_rules.dart';
import '../../../../l10n/app_localizations.dart';
import '../../auth_error_text.dart';
import '../../cubit/auth_cubit/cubit.dart';
import '../../cubit/auth_cubit/states.dart';
import '../../widgets/auth_link_text.dart';
import '../../widgets/auth_scaffold.dart';
import '../sign_in/sign_in_screen.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SignUpCubit(),
      child: const SignUpView(),
    );
  }
}

class SignUpView extends StatefulWidget {
  const SignUpView({super.key});

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? validatePassword(String? value) {
    final l10n = AppLocalizations.of(context)!;
    if (value == null || value.isEmpty) return l10n.validationEnterPassword;
    if (value.length < 8) return l10n.signUpScreenPasswordRuleLength;
    final hasLetter = RegExp(r'[a-zA-Z]').hasMatch(value);
    final hasDigit = RegExp(r'[0-9]').hasMatch(value);
    final hasSpecialChar = RegExp(r'[^a-zA-Z0-9]').hasMatch(value);
    if (!hasLetter || !hasDigit || !hasSpecialChar) return l10n.validationPasswordRules;
    return null;
  }

  void createAccount() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().signUp(
            username: _usernameController.text.trim(),
            password: _passwordController.text,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccessSignUp) {
          AppSnackbar.success(context, l10n.feedbackAccountCreated);
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const SignInScreen()),
          );
        } else if (state is AuthFailure) {
          AppSnackbar.error(context, localizeAuthError(l10n, state.error));
        }
      },
      child: AuthScaffold(
        title: l10n.signUpScreenTitle,
        subtitle: l10n.signUpSubtitle,
        footer: AuthLinkText(
          leadingText: l10n.signUpScreenHaveAccount,
          linkText: l10n.signUpScreenLoginLink,
          onPressed: () => NavigationService.push(const SignInScreen()),
        ),
        child: AutofillGroup(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomTextField(
                  controller: _usernameController,
                  labelText: l10n.signUpScreenUsernameHint,
                  prefixIcon: AppIcons.user,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newUsername],
                  validator: (value) =>
                      (value == null || value.isEmpty) ? l10n.validationEnterUsername : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                BlocBuilder<SignUpCubit, SignUpState>(
                  buildWhen: (p, c) => p.isPasswordVisible != c.isPasswordVisible,
                  builder: (context, state) {
                    return CustomTextField(
                      controller: _passwordController,
                      labelText: l10n.signUpScreenPasswordHint,
                      prefixIcon: AppIcons.lock,
                      isPassword: !state.isPasswordVisible,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.newPassword],
                      onChanged: (password) =>
                          context.read<SignUpCubit>().validatePasswordRealtime(password),
                      onFieldSubmitted: (_) => createAccount(),
                      suffixIcon: IconButton(
                        tooltip: state.isPasswordVisible
                            ? l10n.actionHidePassword
                            : l10n.actionShowPassword,
                        icon: Icon(state.isPasswordVisible ? AppIcons.eyeSlash : AppIcons.eye, size: 20),
                        onPressed: () => context.read<SignUpCubit>().togglePasswordVisibility(),
                      ),
                      validator: validatePassword,
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                BlocBuilder<SignUpCubit, SignUpState>(
                  buildWhen: (p, c) =>
                      p.hasMinLength != c.hasMinLength ||
                      p.hasLetter != c.hasLetter ||
                      p.hasDigit != c.hasDigit ||
                      p.hasSpecialChar != c.hasSpecialChar,
                  builder: (context, state) {
                    return PasswordValidationRules(
                      hasMinLength: state.hasMinLength,
                      hasLetter: state.hasLetter,
                      hasDigit: state.hasDigit,
                      hasSpecialChar: state.hasSpecialChar,
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.xxl),
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    return AppButton(
                      onPressed: createAccount,
                      label: l10n.signUpScreenCreateButton,
                      icon: AppIcons.userAdd,
                      isLoading: state is AuthLoading,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
