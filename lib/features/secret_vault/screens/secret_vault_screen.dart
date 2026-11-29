import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_dialogs.dart';
import '../../../core/widgets/empty_screen.dart';
import '../../../core/widgets/responsive_center.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../../model/secret_item_model.dart';
import '../cubits/secret_vault_cubit.dart';
import '../cubits/secret_vault_states.dart';
import '../widgets/add_secret_item_dialog.dart';
import '../widgets/secret_item_card.dart';
import 'secret_vault_pin_screen.dart';

enum _VaultMenu { updatePin, deleteVault }

class SecretVaultScreen extends StatelessWidget {
  const SecretVaultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.secretVaultTitle),
        actions: [
          PopupMenuButton<_VaultMenu>(
            icon: const Icon(AppIcons.more),
            onSelected: (value) {
              switch (value) {
                case _VaultMenu.updatePin:
                  // Open the PIN screen in setup mode to choose a new PIN.
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context.read<SecretVaultCubit>(),
                        child: const SecretVaultPinScreen(isSetup: true, popOnSuccess: true),
                      ),
                    ),
                  );
                case _VaultMenu.deleteVault:
                  _confirmDeleteVault(context);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: _VaultMenu.updatePin,
                child: Row(children: [
                  Icon(AppIcons.password, size: 20, color: palette.textSecondary),
                  const SizedBox(width: AppSpacing.md),
                  Text(l10n.secretVaultUpdatePin),
                ]),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: _VaultMenu.deleteVault,
                child: Row(children: [
                  Icon(AppIcons.delete, size: 20, color: palette.danger),
                  const SizedBox(width: AppSpacing.md),
                  Text(l10n.secretVaultDeleteVault, style: TextStyle(color: palette.danger)),
                ]),
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: BlocBuilder<SecretVaultCubit, SecretVaultState>(
        buildWhen: (_, current) => current is SecretVaultLoaded,
        builder: (context, state) {
          if (state is! SecretVaultLoaded) return const AppLoadingView();
          if (state.items.isEmpty) {
            return BuildEmptyWidget(
              title: l10n.secretVaultEmptyTitle,
              subTitle: l10n.secretVaultEmptySubtitle,
              actionLabel: l10n.secretVaultAddItemTitle,
              actionIcon: AppIcons.add,
              onAction: () => _showAddEditSheet(context),
            );
          }
          return ResponsiveCenter(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.md),
                    child: Text(l10n.secretVaultItemsCount(state.items.length),
                        style: context.textStyles.labelMedium),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, 120),
                  sliver: SliverList.builder(
                    itemCount: state.items.length,
                    itemBuilder: (context, index) {
                      final item = state.items[index];
                      return SecretItemCard(
                        key: ValueKey(item.id),
                        item: item,
                        onEdit: () => _showAddEditSheet(context, itemToEdit: item),
                        onDelete: () => _confirmDelete(context, item.id!),
                      ).animate().fadeIn(delay: (30 * index.clamp(0, 10)).ms).slideY(begin: 0.05);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-secret',
        onPressed: () => _showAddEditSheet(context),
        icon: const Icon(AppIcons.add),
        label: Text(l10n.secretVaultAddItemTitle),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, int itemId) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<SecretVaultCubit>();
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.dialogConfirmDeleteTitle,
      message: l10n.secretVaultConfirmDelete,
      confirmLabel: l10n.dialogDelete,
      destructive: true,
      icon: AppIcons.delete,
    );
    if (confirmed) cubit.deleteSecretItem(itemId);
  }

  Future<void> _showAddEditSheet(BuildContext context, {SecretItem? itemToEdit}) {
    final cubit = context.read<SecretVaultCubit>();
    // The cubit reloads the list after saving.
    return showAppBottomSheet<bool>(
      context,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: AddSecretItemDialog(itemToEdit: itemToEdit),
      ),
    );
  }

  Future<void> _confirmDeleteVault(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<SecretVaultCubit>();
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.dialogDeleteVaultTitle,
      message: l10n.dialogDeleteVaultContent,
      confirmLabel: l10n.dialogDelete,
      destructive: true,
      icon: AppIcons.delete,
    );
    if (confirmed) cubit.deleteVault();
  }
}
