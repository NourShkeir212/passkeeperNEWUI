import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secure_accounts/core/services/database_services.dart';
import 'package:secure_accounts/core/services/encryption_service.dart';
import 'package:secure_accounts/core/services/session_manager.dart';
import 'package:secure_accounts/core/services/settings_service.dart';
import 'package:secure_accounts/features/auth/cubit/auth_cubit/cubit.dart';
import 'package:secure_accounts/features/auth/cubit/auth_cubit/states.dart';
import 'package:secure_accounts/features/home/cubit/account_cubit/cubit.dart';
import 'package:secure_accounts/features/home/cubit/account_cubit/states.dart';
import 'package:secure_accounts/features/home/cubit/category_cubit/cubit.dart';
import 'package:secure_accounts/features/home/cubit/category_cubit/states.dart';
import 'package:secure_accounts/features/secret_vault/cubits/secret_vault_cubit.dart';
import 'package:secure_accounts/features/settings/cubit/cubit.dart';
import 'package:secure_accounts/features/settings/cubit/states.dart';
import 'package:secure_accounts/model/account_model.dart';

import '../helpers/test_env.dart';

const _realPassword = 'Real-Pass1!';
const _decoyPassword = 'Decoy-Pass2!';

final _db = DatabaseService();
final _crypto = EncryptionService();

/// Signs up and logs in a real user. Returns the user id.
Future<int> _signUpAndLogin(AuthCubit auth) async {
  await auth.signUp(username: 'nour', password: _realPassword);
  final state = auth.state as AuthSuccessSignUp;
  await auth.login(username: 'nour', password: _realPassword);
  expect(auth.state, isA<AuthSuccess>());
  return state.userId;
}

Future<Account> _addAccount(AccountCubit accounts, int categoryId, String service, String password) async {
  await accounts.addAccount(Account(
    userId: SessionManager.currentVaultUserId!,
    categoryId: categoryId,
    serviceName: service,
    username: '$service-user',
    password: _crypto.encryptText(password),
    profileTag: SessionManager.currentSessionProfileTag,
  ));
  return (accounts.state as AccountLoaded).accounts.lastWhere((a) => a.serviceName == service);
}

void main() {
  setUpTestEnvironment();
  setUp(resetState);

  test('sign up, login, add and load accounts with health insights', () async {
    final auth = AuthCubit(_db);
    await _signUpAndLogin(auth);

    final categories = CategoryCubit(_db);
    final accounts = AccountCubit(_db);
    final categoryId = (await categories.addCategory('Email'))!;
    await accounts.loadAccounts();
    await _addAccount(accounts, categoryId, 'Gmail', 'weakpass');
    await _addAccount(accounts, categoryId, 'Outlook', 'Str0ng!Pass');
    await _addAccount(accounts, categoryId, 'Yahoo', 'Str0ng!Pass');

    final state = accounts.state as AccountLoaded;
    expect(state.accounts, hasLength(3));
    expect(state.insights, isNotNull);
    expect(state.insights!.weakIds, hasLength(1));
    expect(state.insights!.reusedIds, hasLength(2));
  });

  test('search keeps the active category filter', () async {
    final auth = AuthCubit(_db);
    await _signUpAndLogin(auth);
    final categories = CategoryCubit(_db);
    final accounts = AccountCubit(_db);
    final email = (await categories.addCategory('Email'))!;
    final social = (await categories.addCategory('Social'))!;
    await accounts.loadAccounts();
    await _addAccount(accounts, email, 'Gmail', 'Str0ng!Pass');
    await _addAccount(accounts, social, 'Gitter', 'Str0ng!Pass2');

    // Both usernames match "user"; only the category filter narrows it down.
    accounts.filterByCategory(email);
    accounts.searchAccounts('user');
    final state = accounts.state as AccountLoaded;
    expect(state.activeCategoryId, email);
    expect(state.visibleAccounts.map((a) => a.serviceName), ['Gmail']);
  });

  test('deleting the last account of a category also removes the category', () async {
    final auth = AuthCubit(_db);
    await _signUpAndLogin(auth);
    final categories = CategoryCubit(_db);
    final accounts = AccountCubit(_db);
    final categoryId = (await categories.addCategory('Temp'))!;
    await accounts.loadAccounts();
    final account = await _addAccount(accounts, categoryId, 'Netflix', 'Str0ng!Pass');

    await accounts.deleteAccount(account.id!);
    await categories.loadCategories();

    expect((accounts.state as AccountLoaded).accounts, isEmpty);
    expect((categories.state as CategoryLoaded).categories, isEmpty);
  });

  test('creating a decoy keeps the real session unlocked and isolates the decoy data', () async {
    final auth = AuthCubit(_db);
    final realId = await _signUpAndLogin(auth);

    await auth.createMirrorAccount(
      realUserId: realId,
      decoyUsername: 'nour2',
      decoyPassword: _decoyPassword,
      customization: const {'gmail': 2, 'facebook': 1, 'instagram': 0, 'shopping': 1, 'services': 1},
    );
    expect(auth.state, isA<AuthMirrorSuccess>());

    // Regression: seeding used to wipe the real session's key.
    expect(_crypto.isInitialized, isTrue);

    // The real vault does not see the decoy accounts.
    final realAccounts = AccountCubit(_db);
    await realAccounts.loadAccounts();
    expect((realAccounts.state as AccountLoaded).accounts, isEmpty);

    // Lock, then unlock with the decoy password: the decoy vault opens.
    auth.lock();
    expect(auth.state, isA<AuthLocked>());
    expect(_crypto.isInitialized, isFalse);
    await auth.unlockWithPassword(_decoyPassword);
    expect(auth.state, isA<AuthSuccess>());
    expect(SessionManager.currentSessionProfileTag, 'decoy');
    final decoyId = SessionManager.currentVaultUserId!;
    expect(decoyId, isNot(realId));

    final decoyAccounts = AccountCubit(_db);
    await decoyAccounts.loadAccounts();
    final seeded = (decoyAccounts.state as AccountLoaded).accounts;
    expect(seeded, hasLength(5));
    // Seeded passwords decrypt with the decoy key.
    expect(seeded.every((a) => _crypto.tryDecryptText(a.password) != null), isTrue);

    // Regression: categories created in a decoy session belong to the decoy.
    final decoyCategories = CategoryCubit(_db);
    final newCategoryId = (await decoyCategories.addCategory('Work'))!;
    final stored = await _db.getCategories(decoyId, 'decoy');
    expect(stored.any((c) => c.id == newCategoryId), isTrue);
    expect(await _db.getCategories(realId, 'real'), isEmpty);
  });

  test('unlockWithStoredPassword reopens the real vault after a lock', () async {
    final auth = AuthCubit(_db);
    final realId = await _signUpAndLogin(auth);
    auth.lock();
    expect(SessionManager.currentVaultUserId, isNull);

    final ok = await auth.unlockWithStoredPassword();
    expect(ok, isTrue);
    expect(auth.state, isA<AuthSuccess>());
    expect(SessionManager.currentVaultUserId, realId);
    expect(_crypto.isInitialized, isTrue);
  });

  testWidgets('changing the master password re-encrypts accounts AND secret items', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(testApp(Builder(builder: (c) {
      context = c;
      return const SizedBox();
    })));

    await tester.runAsync(() async {
      final auth = AuthCubit(_db);
      final realId = await _signUpAndLogin(auth);
      final categories = CategoryCubit(_db);
      final accounts = AccountCubit(_db);
      final categoryId = (await categories.addCategory('Email'))!;
      await accounts.loadAccounts();
      await _addAccount(accounts, categoryId, 'Gmail', 'Gm@il-Pass1');

      final vault = SecretVaultCubit();
      await vault.addSecretItem(title: 'Seed phrase', content: 'apple banana cherry');

      final settings = SettingsCubit(SettingsService(), _db);
      await settings.loadSettings();
      // ignore: use_build_context_synchronously
      await settings.changeMasterPassword(oldPassword: _realPassword, newPassword: 'New-Pass3!', context: context);

      // Old key can no longer read, new key can.
      final storedAccount = (await _db.getAccounts(realId, 'real')).single;
      final storedItem = (await _db.getSecretItems(realId)).single;
      _crypto.init(_realPassword);
      expect(_crypto.tryDecryptText(storedAccount.password), isNull);
      _crypto.init('New-Pass3!');
      expect(_crypto.decryptText(storedAccount.password), 'Gm@il-Pass1');
      expect(_crypto.decryptText(storedItem.content), 'apple banana cherry');

      // The new password logs in, the old one does not.
      final freshAuth = AuthCubit(_db);
      await freshAuth.login(username: 'nour', password: _realPassword);
      expect(freshAuth.state, isA<AuthFailure>());
      await freshAuth.login(username: 'nour', password: 'New-Pass3!');
      expect(freshAuth.state, isA<AuthSuccess>());
      expect(settings.state, isA<SettingsInitial>());
    });
  });

  test('wrong credentials surface a localizable error code', () async {
    final auth = AuthCubit(_db);
    await auth.login(username: 'ghost', password: 'nope');
    expect((auth.state as AuthFailure).error, AuthErrors.invalidCredentials);

    await auth.signUp(username: 'dup', password: _realPassword);
    await auth.signUp(username: 'dup', password: _realPassword);
    expect((auth.state as AuthFailure).error, AuthErrors.usernameExists);
  });
}
