import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/database_services.dart';
import '../../../core/services/encryption_service.dart';
import '../../../core/services/secure_storage_service.dart';
import '../../../core/services/session_manager.dart';
import '../../../model/secret_item_model.dart';
import 'secret_vault_states.dart';

class SecretVaultCubit extends Cubit<SecretVaultState> {
  SecretVaultCubit() : super(SecretVaultInitial());

  Future<void> checkVaultStatus() async {
    final pin = await SecureStorageService.getSecretVaultPin();
    emit(SecretVaultLocked(isSetup: pin != null));
  }

  Future<void> setupVault(String pin) async {
    await SecureStorageService.saveSecretVaultPin(pin);
    emit(SecretVaultUnlocked());
  }

  Future<void> unlockVault(String pin) async {
    // Keep the locked state to return to on failure.
    final lockedState = state;
    emit(SecretVaultLoading());

    // A short delay so the loading animation is visible.
    await Future.delayed(const Duration(milliseconds: 300));

    final storedPin = await SecureStorageService.getSecretVaultPin();
    if (pin == storedPin) {
      emit(SecretVaultUnlocked());
    } else {
      // The UI localizes this key.
      emit(const SecretVaultError("errorIncorrectPin"));
      if (lockedState is SecretVaultLocked) {
        emit(lockedState);
      }
    }
  }

  /// Loads the items. With `showLoading: false` the current list stays on
  /// screen while it refreshes, so there is no flicker.
  Future<void> loadSecretItems({bool showLoading = true}) async {
    if (showLoading || state is! SecretVaultLoaded) emit(SecretVaultLoading());
    try {
      final userId = await SessionManager.getRealUserId();
      if (userId == null) throw Exception("User not logged in.");
      final items = await DatabaseService().getSecretItems(userId);
      emit(SecretVaultLoaded(items: items));
    } catch (e) {
      emit(SecretVaultError(e.toString()));
    }
  }

  Future<void> addSecretItem({required String title, required String content}) async {
    final userId = await SessionManager.getRealUserId();
    if (userId == null) return;

    final encryptedContent = EncryptionService().encryptText(content);
    final newItem = SecretItem(userId: userId, title: title, content: encryptedContent);
    await DatabaseService().addSecretItem(newItem);
    await loadSecretItems(showLoading: false);
  }

  Future<void> updateSecretItem(SecretItem item) async {
    final encryptedContent = EncryptionService().encryptText(item.content);
    await DatabaseService().updateSecretItem(item.copyWith(content: encryptedContent));
    await loadSecretItems(showLoading: false);
  }

  Future<void> deleteSecretItem(int id) async {
    await DatabaseService().deleteSecretItem(id);
    await loadSecretItems(showLoading: false);
  }

  Future<void> deleteVault() async {
    emit(SecretVaultLoading());
    try {
      final userId = await SessionManager.getRealUserId();
      if (userId == null) throw Exception("User not logged in.");

      await DatabaseService().deleteAllSecretItemsForUser(userId);
      await SecureStorageService.deleteSecretVaultPin();

      // Back to the locked state, which now shows the PIN setup screen.
      emit(const SecretVaultLocked(isSetup: false));
    } catch (e) {
      emit(SecretVaultError(e.toString()));
    }
  }
}
