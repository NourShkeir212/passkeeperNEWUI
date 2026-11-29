import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/services/encryption_service.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_dialogs.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/form_screen_scaffold.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/service_avatar.dart';
import '../../l10n/app_localizations.dart';
import '../../model/user_model.dart';
import '../auth/auth_error_text.dart';
import '../auth/cubit/auth_cubit/cubit.dart';
import '../auth/cubit/auth_cubit/states.dart';
import '../settings/cubit/cubit.dart';

class CreateDecoyScreen extends StatefulWidget {
  final User realUser;
  const CreateDecoyScreen({super.key, required this.realUser});

  @override
  State<CreateDecoyScreen> createState() => _CreateDecoyScreenState();
}

class _CreateDecoyScreenState extends State<CreateDecoyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _decoyUsernameController = TextEditingController();
  final _decoyPasswordController = TextEditingController();

  bool _isPasswordVisible = false;

  int _gmailCount = 2;
  int _facebookCount = 1;
  int _instagramCount = 1;
  int _shoppingCount = 1;
  int _servicesCount = 2;

  @override
  void dispose() {
    _decoyUsernameController.dispose();
    _decoyPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) return;

    final decoyPassword = _decoyPasswordController.text;
    final hashedDecoyPassword = EncryptionService().hashPassword(decoyPassword);

    // At least one e-mail account is needed, since the other fake accounts
    // reuse those addresses.
    if (_gmailCount == 0) {
      AppSnackbar.error(context, l10n.validationGmailRequired);
      return;
    }
    if (hashedDecoyPassword == widget.realUser.password) {
      showAppInfoDialog(
        context,
        title: l10n.decoyPasswordMatchDialogTitle,
        message: l10n.decoyPasswordMatchDialogContent,
        icon: AppIcons.warning,
        warning: true,
      );
      return;
    }
    context.read<AuthCubit>().createMirrorAccount(
      realUserId: widget.realUser.id!,
      decoyUsername: _decoyUsernameController.text.trim(),
      decoyPassword: decoyPassword,
      customization: {
        'gmail': _gmailCount,
        'facebook': _facebookCount,
        'instagram': _instagramCount,
        'shopping': _shoppingCount,
        'services': _servicesCount,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthMirrorSuccess) {
          context.read<SettingsCubit>().loadSettings();
          AppSnackbar.success(context, l10n.mirrorAccountSuccess);
          Navigator.of(context).pop();
        } else if (state is AuthFailure) {
          AppSnackbar.error(context, localizeAuthError(l10n, state.error));
        }
      },
      child: FormScreenScaffold(
        appBarTitle: l10n.mirrorAccountTitle,
        icon: AppIcons.decoy,
        iconColor: context.colors.secondary,
        title: l10n.decoyCreateTitle,
        description: l10n.decoyCreateSubtitle,
        bottomAction: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) => AppButton(
            onPressed: _submit,
            label: l10n.decoyCreateButton,
            icon: AppIcons.shieldSecurity,
            isLoading: state is AuthLoading,
          ),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                controller: _decoyUsernameController,
                labelText: l10n.mirrorAccountDecoyUsernameHint,
                prefixIcon: AppIcons.userAdd,
                textInputAction: TextInputAction.next,
                validator: (value) =>
                    (value == null || value.isEmpty) ? l10n.validationEnterUsername : null,
              ),
              const SizedBox(height: AppSpacing.lg),
              CustomTextField(
                controller: _decoyPasswordController,
                labelText: l10n.mirrorAccountDecoyPasswordHint,
                prefixIcon: AppIcons.lock,
                isPassword: !_isPasswordVisible,
                textInputAction: TextInputAction.done,
                validator: (value) =>
                    (value == null || value.isEmpty) ? l10n.validationPasswordEmpty : null,
                suffixIcon: IconButton(
                  tooltip: _isPasswordVisible ? l10n.actionHidePassword : l10n.actionShowPassword,
                  icon: Icon(_isPasswordVisible ? AppIcons.eyeSlash : AppIcons.eye, size: 20),
                  onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(AppIcons.info, size: 16, color: context.palette.textTertiary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(l10n.decoyCreatePasswordHint, style: context.textStyles.bodySmall)),
                ],
              ),
              SectionHeader(title: l10n.decoyCreateGeneratedAccounts),
              Text(l10n.decoyCounterHint, style: context.textStyles.bodySmall),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _CounterTile(
                      title: l10n.decoyCreateGmail,
                      avatar: 'Gmail',
                      count: _gmailCount,
                      onChanged: (c) => setState(() => _gmailCount = c),
                    ),
                    const Divider(indent: 68),
                    _CounterTile(
                      title: l10n.decoyCreateFacebook,
                      avatar: 'Facebook',
                      count: _facebookCount,
                      onChanged: (c) => setState(() => _facebookCount = c),
                    ),
                    const Divider(indent: 68),
                    _CounterTile(
                      title: l10n.decoyCreateInstagram,
                      avatar: 'Instagram',
                      count: _instagramCount,
                      onChanged: (c) => setState(() => _instagramCount = c),
                    ),
                    const Divider(indent: 68),
                    _CounterTile(
                      title: l10n.decoyCreateShopping,
                      avatar: 'Amazon',
                      count: _shoppingCount,
                      onChanged: (c) => setState(() => _shoppingCount = c),
                    ),
                    const Divider(indent: 68),
                    _CounterTile(
                      title: l10n.decoyAccountServices,
                      avatar: 'Services',
                      count: _servicesCount,
                      onChanged: (c) => setState(() => _servicesCount = c),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CounterTile extends StatelessWidget {
  final String title;
  final String avatar;
  final int count;
  final ValueChanged<int> onChanged;

  const _CounterTile({
    required this.title,
    required this.avatar,
    required this.count,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.lg, AppSpacing.md, AppSpacing.sm, AppSpacing.md),
      child: Row(
        children: [
          ServiceAvatar(name: avatar, size: 38),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.textStyles.titleSmall),
          ),
          Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.remove_rounded, size: 18),
                  onPressed: count > 0 ? () => onChanged(count - 1) : null,
                ),
                SizedBox(
                  width: 24,
                  child: AnimatedSwitcher(
                    duration: AppDurations.fast,
                    transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                    child: Text(
                      '$count',
                      key: ValueKey(count),
                      textAlign: TextAlign.center,
                      style: context.textStyles.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  onPressed: () => onChanged(count + 1),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
