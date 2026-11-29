import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secure_accounts/l10n/app_localizations.dart';

import '../../../../core/services/navigation_service.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../home/home_screen.dart';
import '../../auth_error_text.dart';
import '../../cubit/auth_cubit/cubit.dart';
import '../../cubit/auth_cubit/states.dart';
import '../../widgets/auth_link_text.dart';
import '../../widgets/auth_scaffold.dart';
import '../sign_up/sign_up_screen.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginCubit(),
      child: const LoginView(),
    );
  }
}

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  void _login() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().login(
            username: _usernameController.text.trim(),
            password: _passwordController.text,
          );
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const HomeScreen()),
            (route) => false,
          );
        } else if (state is AuthFailure) {
          AppSnackbar.error(context, localizeAuthError(l10n, state.error));
        }
      },
      child: AuthScaffold(
        title: l10n.loginScreenWelcome,
        subtitle: l10n.signInSubtitle,
        footer: AuthLinkText(
          leadingText: l10n.loginScreenNoAccount,
          linkText: l10n.loginScreenSignUpLink,
          onPressed: () => NavigationService.push(const SignUpScreen()),
        ),
        child: AutofillGroup(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomTextField(
                  controller: _usernameController,
                  labelText: l10n.loginScreenUsernameHint,
                  prefixIcon: AppIcons.user,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.username],
                  validator: (value) =>
                      (value == null || value.isEmpty) ? l10n.validationEnterUsername : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                BlocBuilder<LoginCubit, LoginState>(
                  builder: (context, state) {
                    return CustomTextField(
                      controller: _passwordController,
                      labelText: l10n.loginScreenPasswordHint,
                      prefixIcon: AppIcons.lock,
                      isPassword: !state.isPasswordVisible,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      onFieldSubmitted: (_) => _login(),
                      validator: (value) =>
                          (value == null || value.isEmpty) ? l10n.validationEnterPassword : null,
                      suffixIcon: IconButton(
                        tooltip: state.isPasswordVisible
                            ? l10n.actionHidePassword
                            : l10n.actionShowPassword,
                        icon: Icon(state.isPasswordVisible ? AppIcons.eyeSlash : AppIcons.eye, size: 20),
                        onPressed: () => context.read<LoginCubit>().togglePasswordVisibility(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.xxl),
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    return AppButton(
                      onPressed: _login,
                      label: l10n.loginScreenLoginButton,
                      icon: AppIcons.unlock,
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
