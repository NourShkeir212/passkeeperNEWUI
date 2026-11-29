import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/widgets/state_views.dart';
import '../cubits/secret_vault_cubit.dart';
import '../cubits/secret_vault_states.dart';
import 'secret_vault_pin_screen.dart';
import 'secret_vault_screen.dart';

/// Switches between the PIN screen and the vault contents.
class SecretVaultWrapper extends StatefulWidget {
  const SecretVaultWrapper({super.key});

  @override
  State<SecretVaultWrapper> createState() => _SecretVaultWrapperState();
}

class _SecretVaultWrapperState extends State<SecretVaultWrapper> {
  @override
  void initState() {
    super.initState();
    context.read<SecretVaultCubit>().checkVaultStatus();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SecretVaultCubit, SecretVaultState>(
      // Load the items once the vault is unlocked. This side effect lives in
      // the listener, not in build.
      listenWhen: (_, state) => state is SecretVaultUnlocked,
      listener: (context, _) => context.read<SecretVaultCubit>().loadSecretItems(),
      buildWhen: (previous, current) =>
          // Errors are shown by the PIN screen. Keep the current screen.
          current is! SecretVaultError &&
          // Keep the PIN screen (it shows its own progress and error) and the
          // item list (silent reloads) on screen while loading.
          !(current is SecretVaultLoading &&
              (previous is SecretVaultLoaded || previous is SecretVaultLocked)),
      builder: (context, state) {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: switch (state) {
            SecretVaultLocked(:final isSetup) =>
              SecretVaultPinScreen(key: ValueKey('pin-$isSetup'), isSetup: !isSetup),
            SecretVaultLoaded() => const SecretVaultScreen(key: ValueKey('vault')),
            _ => const Scaffold(key: ValueKey('loading'), body: AppLoadingView()),
          },
        );
      },
    );
  }
}
