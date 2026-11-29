import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secure_accounts/core/services/database_services.dart';
import 'package:secure_accounts/core/services/encryption_service.dart';
import 'package:secure_accounts/core/services/session_manager.dart';
import 'package:secure_accounts/core/theme/app_themes.dart';
import 'package:secure_accounts/features/home/cubit/account_cubit/cubit.dart';
import 'package:secure_accounts/features/home/cubit/account_cubit/states.dart';
import 'package:secure_accounts/features/home/cubit/category_cubit/cubit.dart';
import 'package:secure_accounts/features/home/cubit/category_cubit/states.dart';
import 'package:secure_accounts/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// In-memory stand-in for flutter_secure_storage's platform channel.
final Map<String, String> fakeSecureStorage = {};

/// Prepares SQLite (FFI), SharedPreferences and secure storage for tests
/// that exercise the real services.
void setUpTestEnvironment() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
    (call) async {
      final args = (call.arguments as Map?)?.cast<String, dynamic>() ?? {};
      final key = args['key'] as String?;
      switch (call.method) {
        case 'write':
          fakeSecureStorage[key!] = args['value'] as String;
          return null;
        case 'read':
          return fakeSecureStorage[key];
        case 'delete':
          fakeSecureStorage.remove(key);
          return null;
        case 'containsKey':
          return fakeSecureStorage.containsKey(key);
        case 'readAll':
          return Map<String, String>.from(fakeSecureStorage);
        case 'deleteAll':
          fakeSecureStorage.clear();
          return null;
      }
      return null;
    },
  );

  // No biometric hardware in tests.
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/local_auth'),
    (call) async => switch (call.method) {
      'getAvailableBiometrics' || 'getEnrolledBiometrics' => <String>[],
      _ => false,
    },
  );
}

/// Gives every test a fresh database, session and key.
Future<void> resetState() async {
  SharedPreferences.setMockInitialValues({});
  fakeSecureStorage.clear();
  await DatabaseService().deleteDatabaseFile();
  EncryptionService().clear();
  SessionManager.currentVaultUserId = null;
  SessionManager.currentSessionProfileTag = 'real';
}

/// Wraps [child] in a MaterialApp with the app's themes and localizations.
Widget testApp(
  Widget child, {
  ThemeMode themeMode = ThemeMode.light,
  Locale locale = const Locale('en'),
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.lightTheme,
    darkTheme: AppTheme.darkTheme,
    themeMode: themeMode,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

/// An [AccountCubit] that starts in a given state and never touches the DB.
class SeededAccountCubit extends AccountCubit {
  SeededAccountCubit(AccountState seeded) : super(DatabaseService()) {
    emit(seeded);
  }

  @override
  Future<void> loadAccounts({bool showLoading = true}) async {}
}

/// A [CategoryCubit] that starts in a given state and never touches the DB.
class SeededCategoryCubit extends CategoryCubit {
  SeededCategoryCubit(CategoryState seeded) : super(DatabaseService()) {
    emit(seeded);
  }

  @override
  Future<void> loadCategories({bool showLoading = true}) async {}
}

Widget withHomeCubits(Widget child, AccountCubit accounts, CategoryCubit categories) {
  return MultiBlocProvider(
    providers: [
      BlocProvider<AccountCubit>.value(value: accounts),
      BlocProvider<CategoryCubit>.value(value: categories),
    ],
    child: child,
  );
}
