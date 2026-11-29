import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/services/encryption_service.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/master_password_dialog.dart';
import '../../l10n/app_localizations.dart';
import 'cubit/auth_cubit/cubit.dart';

/// Makes sure the encryption key is in memory before reading or writing
/// secrets.
///
/// When the vault is locked it asks for the master password, verifies it and
/// shows an error if it is wrong. Resolves to `true` once the vault is unlocked.
Future<bool> ensureVaultUnlocked(
  BuildContext context, {
  String? title,
  String? content,
}) async {
  if (EncryptionService().isInitialized) return true;

  final authCubit = context.read<AuthCubit>();
  final password = await showMasterPasswordDialog(context, title: title, content: content);
  if (password == null || password.isEmpty) return false;

  final success = await authCubit.verifyMasterPassword(password);
  if (!success && context.mounted) {
    AppSnackbar.error(context, AppLocalizations.of(context)!.errorIncorrectPassword);
  }
  return success;
}
