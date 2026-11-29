import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secure_accounts/core/services/encryption_service.dart';
import 'package:secure_accounts/core/widgets/app_button.dart';
import 'package:secure_accounts/core/widgets/app_dialogs.dart';
import 'package:secure_accounts/core/widgets/service_avatar.dart';
import 'package:secure_accounts/features/auth/cubit/auth_cubit/cubit.dart';
import 'package:secure_accounts/features/auth/screens/sign_in/sign_in_screen.dart';
import 'package:secure_accounts/features/auth/screens/sign_up/sign_up_screen.dart';
import 'package:secure_accounts/core/services/database_services.dart';
import 'package:secure_accounts/features/generator/generator_screen.dart';
import 'package:secure_accounts/features/home/cubit/account_cubit/states.dart';
import 'package:secure_accounts/features/home/home_screen.dart';
import 'package:secure_accounts/features/home/vault_view.dart';

import '../helpers/sample_data.dart';
import '../helpers/test_env.dart';

Future<void> _setPhoneSize(WidgetTester tester, {Size size = const Size(390, 844)}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Widget _withAuth(Widget child) => BlocProvider(create: (_) => AuthCubit(DatabaseService()), child: child);

void main() {
  setUpTestEnvironment();
  tearDown(() => EncryptionService().clear());

  group('Design-system components', () {
    testWidgets('AppButton disables itself and shows progress while loading', (tester) async {
      var taps = 0;
      await tester.pumpWidget(testApp(Scaffold(
        body: AppButton(label: 'Save', isLoading: true, onPressed: () => taps++),
      )));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(AppButton));
      expect(taps, 0);
    });

    testWidgets('showAppConfirmDialog resolves true on confirm and false on cancel', (tester) async {
      final results = <bool>[];
      await tester.pumpWidget(testApp(Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => results.add(await showAppConfirmDialog(
              context,
              title: 'Delete?',
              message: 'Gone forever',
              confirmLabel: 'Delete',
              destructive: true,
            )),
            child: const Text('open'),
          ),
        ),
      )));

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(results, [true, false]);
    });

    test('ServiceAvatar initials and colours are stable', () {
      expect(ServiceAvatar.initialsFor('Gmail'), 'GM');
      expect(ServiceAvatar.initialsFor('Adobe Creative Cloud'), 'AC');
      expect(ServiceAvatar.initialsFor('stack.overflow'), 'SO');
      expect(ServiceAvatar.initialsFor(''), '?');
      expect(ServiceAvatar.colorFor('Gmail'), ServiceAvatar.colorFor(' gmail '));
    });
  });

  group('Vault view', () {
    Future<void> pumpVault(WidgetTester tester, {bool unlocked = true, Size? size}) async {
      await _setPhoneSize(tester, size: size ?? const Size(390, 844));
      final accounts = SeededAccountCubit(sampleAccountState(unlocked: unlocked));
      if (!unlocked) EncryptionService().clear();
      final categories = SeededCategoryCubit(sampleCategoryState);
      await tester.pumpWidget(_withAuth(testApp(withHomeCubits(const VaultView(), accounts, categories))));
      await tester.pumpAndSettle();
    }

    testWidgets('shows the health dashboard, chips and grouped accounts', (tester) async {
      await pumpVault(tester);
      expect(find.text('Vault health'), findsOneWidget);
      expect(find.text('Email'), findsWidgets);
      expect(find.text('Outlook'), findsOneWidget);
      // Gmail has two accounts, so it is a collapsible group.
      expect(find.text('2 accounts'), findsOneWidget);
    });

    testWidgets('search narrows the list and shows an empty state', (tester) async {
      await pumpVault(tester);
      await tester.enterText(find.byType(TextField).first, 'github');
      await tester.pumpAndSettle();
      expect(find.text('GitHub'), findsOneWidget);
      expect(find.text('Outlook'), findsNothing);

      await tester.enterText(find.byType(TextField).first, 'zzzz');
      await tester.pumpAndSettle();
      expect(find.text('No matching accounts'), findsOneWidget);

      // Let staggered entrance-animation delays finish.
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('tapping "Weak" filters to weak passwords', (tester) async {
      await pumpVault(tester);
      await tester.tap(find.text('Weak'));
      await tester.pumpAndSettle();
      expect(find.text('Showing weak passwords'), findsOneWidget);
      expect(find.text('GitHub'), findsNothing);
      expect(find.text('Figma'), findsOneWidget);
    });

    testWidgets('locked vault invites the user to unlock for insights', (tester) async {
      await pumpVault(tester, unlocked: false);
      expect(find.text('Unlock to analyze your passwords'), findsOneWidget);
    });

    testWidgets('renders without overflow on a small phone', (tester) async {
      await pumpVault(tester, size: const Size(320, 600));
      expect(tester.takeException(), isNull);
    });
  });

  group('Screens render in every theme and language', () {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
        testWidgets('auth screens · ${locale.languageCode} · ${mode.name}', (tester) async {
          await _setPhoneSize(tester, size: const Size(360, 740));
          await tester.pumpWidget(_withAuth(testApp(const SignInScreen(), themeMode: mode, locale: locale)));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          await tester.pumpWidget(_withAuth(testApp(const SignUpScreen(), themeMode: mode, locale: locale)));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });

        testWidgets('generator · ${locale.languageCode} · ${mode.name}', (tester) async {
          await _setPhoneSize(tester, size: const Size(360, 740));
          await tester.pumpWidget(testApp(const GeneratorScreen(), themeMode: mode, locale: locale));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.byType(Slider), findsOneWidget);
        });
      }
    }
  });

  testWidgets('home shell switches tabs and uses a rail on wide screens', (tester) async {
    final accounts = SeededAccountCubit(sampleAccountState());
    final categories = SeededCategoryCubit(sampleCategoryState);

    await _setPhoneSize(tester);
    await tester.pumpWidget(_withAuth(testApp(withHomeCubits(const HomeShell(), accounts, categories))));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Generator'));
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsOneWidget);

    await _setPhoneSize(tester, size: const Size(1100, 800));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('sample data health summary is meaningful', () {
    final state = sampleAccountState();
    expect(state.insights!.weakIds, isNotEmpty);
    expect(state.insights!.reusedIds, hasLength(2));
    expect(state.securityFilter, SecurityFilter.none);
  });
}
