import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/services/database_services.dart';
import '../../core/services/navigation_service.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/app_dialogs.dart';
import '../../l10n/app_localizations.dart';
import '../auth/cubit/auth_cubit/cubit.dart';
import '../auth/cubit/auth_cubit/states.dart';
import '../auth/screens/lock_screen/lock_screen.dart';
import '../auth/screens/sign_in/sign_in_screen.dart';
import '../generator/generator_screen.dart';
import '../settings/settings_screen.dart';
import 'cubit/account_cubit/cubit.dart';
import 'cubit/category_cubit/cubit.dart';
import 'vault_view.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AccountCubit(DatabaseService())..loadAccounts()),
        BlocProvider(create: (_) => CategoryCubit(DatabaseService())..loadCategories()),
      ],
      child: const HomeShell(),
    );
  }
}

/// The signed-in shell: Vault, Generator and Settings tabs.
///
/// Phones get a bottom navigation bar and wide screens a navigation rail.
/// Tabs are built on first visit and then kept alive.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  final _visited = <int>{0};

  void _select(int index) {
    if (index == _index) return;
    HapticFeedback.selectionClick();
    setState(() {
      _index = index;
      _visited.add(index);
    });
  }

  Future<void> _onBack() async {
    if (_index != 0) {
      _select(0);
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final exit = await showAppConfirmDialog(
      context,
      title: l10n.dialogConfirmExitTitle,
      message: l10n.dialogConfirmExitContent,
      confirmLabel: l10n.dialogExitButton,
      icon: AppIcons.logout,
    );
    if (exit) SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final destinations = [
      (AppIcons.vault, AppIcons.vaultBold, l10n.navVault),
      (AppIcons.generator, AppIcons.generator, l10n.navGenerator),
      (AppIcons.settings, AppIcons.settingsBold, l10n.navSettings),
    ];

    final pages = [
      const VaultView(),
      const GeneratorScreen(),
      const SettingsScreen(),
    ];

    final body = IndexedStack(
      index: _index,
      children: [
        for (var i = 0; i < pages.length; i++)
          _visited.contains(i)
              ? TickerMode(enabled: i == _index, child: pages[i])
              : const SizedBox.shrink(),
      ],
    );

    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (_, state) => state is AuthLoggedOut || state is AuthLocked,
      listener: (context, state) {
        if (state is AuthLoggedOut) {
          NavigationService.pushAndRemoveUntil(const SignInScreen());
        } else if (state is AuthLocked) {
          NavigationService.pushAndRemoveUntil(const LockScreen());
        }
      },
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _onBack();
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= AppBreakpoints.expanded;
            if (wide) {
              return Scaffold(
                body: Row(
                  children: [
                    SafeArea(
                      child: NavigationRail(
                        selectedIndex: _index,
                        onDestinationSelected: _select,
                        groupAlignment: -0.85,
                        leading: Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.xl, top: AppSpacing.sm),
                          child: Icon(AppIcons.shieldBold, color: context.colors.primary, size: 30),
                        ),
                        destinations: [
                          for (final d in destinations)
                            NavigationRailDestination(
                              icon: Icon(d.$1),
                              selectedIcon: Icon(d.$2),
                              label: Text(d.$3),
                            ),
                        ],
                      ),
                    ),
                    VerticalDivider(width: 1, color: context.colors.outlineVariant),
                    Expanded(child: body),
                  ],
                ),
              );
            }
            return Scaffold(
              body: body,
              bottomNavigationBar: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: context.colors.outlineVariant)),
                ),
                child: NavigationBar(
                  selectedIndex: _index,
                  onDestinationSelected: _select,
                  destinations: [
                    for (final d in destinations)
                      NavigationDestination(
                        icon: Icon(d.$1),
                        selectedIcon: Icon(d.$2),
                        label: d.$3,
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
