import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/encryption_service.dart';
import '../../../../core/services/session_manager.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../model/account_model.dart';
import '../../../auth/vault_unlock.dart';
import '../../cubit/account_cubit/cubit.dart';
import '../../cubit/account_cubit/states.dart';
import '../../cubit/account_form/account_form_cubit.dart';
import '../../cubit/account_form/account_form_state.dart';
import '../../cubit/category_cubit/cubit.dart';
import '../../cubit/category_cubit/states.dart';
import 'dialogs/create_category_dialog.dart';
import 'dialogs/username_suggestion_dialog.dart';
import 'widgets/account_form_header.dart';
import 'widgets/category_and_service.dart';
import 'widgets/credential_fields.dart';
import 'widgets/custom_fields.dart';
import 'widgets/form_section.dart';
import 'widgets/optional_fields.dart';
import 'widgets/save_button.dart';

/// Add/edit account form, shown in a bottom sheet. Pops `true` after saving.
class AccountForm extends StatelessWidget {
  final Account? accountToEdit;
  const AccountForm({super.key, this.accountToEdit});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AccountFormCubit(),
      child: _AccountFormView(accountToEdit: accountToEdit),
    );
  }
}

class _AccountFormView extends StatefulWidget {
  final Account? accountToEdit;
  const _AccountFormView({this.accountToEdit});

  @override
  State<_AccountFormView> createState() => _AccountFormViewState();
}

class _AccountFormViewState extends State<_AccountFormView> {
  final _formKey = GlobalKey<FormState>();

  final _otherServiceController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _recoveryController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();

  final List<Map<String, TextEditingController>> _customFields = [];
  static const int _maxCustomFields = 5;
  bool _isLoading = true;

  static const List<String> _services = [
    'Gmail', 'Outlook', 'Hotmail', 'MSN',
    'Instagram', 'Facebook', kOtherServiceValue,
  ];

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_onPasswordChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _initializeForm());
  }

  void _onPasswordChanged() {
    context.read<AccountFormCubit>().updatePasswordStrength(_passwordController.text);
  }

  void _setCustomFields(Map<String, String> fields) {
    for (final f in _customFields) {
      f['key']!.dispose();
      f['value']!.dispose();
    }
    _customFields
      ..clear()
      ..addAll(fields.entries.map((e) => {
            'key': TextEditingController(text: e.key),
            'value': TextEditingController(text: e.value),
          }));
  }

  Future<void> _initializeForm() async {
    if (widget.accountToEdit == null) {
      // Preselect the category filtered on the home screen, if any.
      final accountState = context.read<AccountCubit>().state;
      if (accountState is AccountLoaded && accountState.activeCategoryId != null) {
        context.read<AccountFormCubit>().selectCategory(accountState.activeCategoryId);
      }
      setState(() => _isLoading = false);
      return;
    }

    final unlocked = await ensureVaultUnlocked(context);
    if (!mounted) return;
    if (!unlocked) {
      Navigator.of(context).pop();
      return;
    }
    _populateFieldsForEdit();
  }

  void _populateFieldsForEdit() {
    final account = widget.accountToEdit!;
    final formCubit = context.read<AccountFormCubit>();

    formCubit.selectCategory(account.categoryId);
    final service = _services.contains(account.serviceName) ? account.serviceName : kOtherServiceValue;
    formCubit.selectService(service);

    _otherServiceController.text = service == kOtherServiceValue ? account.serviceName : '';
    _usernameController.text = account.username;
    _passwordController.text = EncryptionService().decryptText(account.password);
    _recoveryController.text = account.recoveryAccount ?? '';
    _phoneController.text = account.phoneNumbers ?? '';
    _notesController.text = account.notes ?? '';
    _setCustomFields(account.customFields);

    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _passwordController.removeListener(_onPasswordChanged);
    for (final c in [
      _otherServiceController,
      _usernameController,
      _passwordController,
      _recoveryController,
      _phoneController,
      _notesController,
      ..._customFields.expand((f) => [f['key']!, f['value']!]),
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _createCategory() async {
    final formCubit = context.read<AccountFormCubit>();
    final id = await showCreateCategoryDialog(context);
    if (id != null) formCubit.selectCategory(id);
  }

  Future<void> _onSave(AccountFormState formState) async {
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) return;

    final formCubit = context.read<AccountFormCubit>();
    final accountCubit = context.read<AccountCubit>();
    final navigator = Navigator.of(context);

    final unlocked = await ensureVaultUnlocked(context);
    if (!unlocked || !mounted) return;

    // Save into the vault that is open, so accounts added during a decoy
    // session stay in the decoy profile.
    final userId = SessionManager.currentVaultUserId ?? await SessionManager.getUserId();
    if (userId == null) return;

    formCubit.setSaving(true);
    try {
      final customFieldsMap = {
        for (final f in _customFields)
          if (f['key']!.text.trim().isNotEmpty) f['key']!.text.trim(): f['value']!.text,
      };
      final encryptedPassword = EncryptionService().encryptText(_passwordController.text);
      final service = formState.selectedService!;
      final serviceName =
          service == kOtherServiceValue ? _otherServiceController.text.trim() : service;

      if (widget.accountToEdit != null) {
        await accountCubit.updateAccount(
          widget.accountToEdit!.copyWith(
            customFields: customFieldsMap,
            categoryId: formState.selectedCategoryId,
            serviceName: serviceName,
            username: _usernameController.text,
            password: encryptedPassword,
            recoveryAccount: _recoveryController.text,
            phoneNumbers: _phoneController.text,
            notes: _notesController.text,
          ),
        );
      } else {
        await accountCubit.addAccount(Account(
          customFields: customFieldsMap,
          profileTag: SessionManager.currentSessionProfileTag,
          userId: userId,
          categoryId: formState.selectedCategoryId!,
          serviceName: serviceName,
          username: _usernameController.text,
          password: encryptedPassword,
          recoveryAccount: _recoveryController.text,
          phoneNumbers: _phoneController.text,
          notes: _notesController.text,
        ));
      }
      navigator.pop(true);
    } catch (e) {
      formCubit.setSaving(false);
      if (mounted) AppSnackbar.error(context, l10n.errorGeneric);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final media = MediaQuery.of(context);
    final maxHeight = media.size.height * 0.94;

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: _isLoading
            ? const SizedBox(height: 280, child: AppLoadingView())
            : BlocBuilder<AccountFormCubit, AccountFormState>(
                builder: (context, formState) {
                  return BlocBuilder<CategoryCubit, CategoryState>(
                    builder: (context, categoryState) {
                      final hasRecoveryData = _recoveryController.text.isNotEmpty ||
                          _phoneController.text.isNotEmpty;
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AccountFormHeader(isEdit: widget.accountToEdit != null),
                          Flexible(
                            child: Form(
                              key: _formKey,
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.fromLTRB(
                                    AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.lg),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    FormSection(
                                      title: l10n.sectionService,
                                      icon: AppIcons.service,
                                      child: CategoryAndServiceFields(
                                        formState: formState,
                                        categoryState: categoryState,
                                        otherServiceController: _otherServiceController,
                                        services: _services,
                                        onCreateCategory: _createCategory,
                                      ),
                                    ),
                                    FormSection(
                                      title: l10n.sectionCredentials,
                                      icon: AppIcons.key,
                                      child: CredentialFields(
                                        formState: formState,
                                        usernameController: _usernameController,
                                        passwordController: _passwordController,
                                        categoryState: categoryState,
                                        onSuggestUsername: () async {
                                          final selected = await showUsernameSuggestionDialog(context);
                                          if (selected != null && selected.isNotEmpty) {
                                            _usernameController.text = selected;
                                          }
                                        },
                                      ),
                                    ),
                                    FormSection(
                                      title: l10n.sectionRecovery,
                                      icon: AppIcons.email,
                                      trailingLabel: '· ${l10n.sectionOptional}',
                                      collapsible: true,
                                      initiallyExpanded: hasRecoveryData,
                                      child: OptionalFields(
                                        recoveryController: _recoveryController,
                                        phoneController: _phoneController,
                                      ),
                                    ),
                                    FormSection(
                                      title: l10n.notes,
                                      icon: AppIcons.note,
                                      trailingLabel: '· ${l10n.sectionOptional}',
                                      child: NotesField(controller: _notesController),
                                    ),
                                    FormSection(
                                      title: l10n.customFieldsTitle,
                                      icon: AppIcons.customField,
                                      trailingLabel: _customFields.length < _maxCustomFields
                                          ? '· ${l10n.customFieldsLeft(_maxCustomFields - _customFields.length)}'
                                          : null,
                                      child: CustomFieldsSection(
                                        customFields: _customFields,
                                        maxCustomFields: _maxCustomFields,
                                        onChanged: () => setState(() {}),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SafeArea(
                            top: false,
                            child: SaveButton(
                              isLoading: formState.isSaving,
                              onPressed: () => _onSave(formState),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
      ),
    );
  }
}
