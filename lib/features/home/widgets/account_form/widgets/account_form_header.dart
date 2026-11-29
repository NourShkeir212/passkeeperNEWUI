import 'package:flutter/material.dart';

import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../../l10n/app_localizations.dart';

class AccountFormHeader extends StatelessWidget {
  final bool isEdit;
  const AccountFormHeader({super.key, required this.isEdit});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        const SheetHandle(),
        SheetHeader(
          title: isEdit ? l10n.accountFormEditTitle : l10n.accountFormAddTitle,
          trailing: IconButton(
            tooltip: l10n.actionClose,
            icon: const Icon(AppIcons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ],
    );
  }
}
