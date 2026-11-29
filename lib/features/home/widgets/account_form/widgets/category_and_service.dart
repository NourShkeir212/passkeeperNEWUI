import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/widgets/custom_text_field.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../cubit/account_form/account_form_cubit.dart';
import '../../../cubit/account_form/account_form_state.dart';
import '../../../cubit/category_cubit/states.dart';

/// Sentinel stored in the form for a custom service name. The display label
/// is localized and the stored value is unchanged.
const String kOtherServiceValue = 'Other...';

/// Dropdown value that opens the "create category" dialog.
const int kCreateCategoryValue = -1;

class CategoryAndServiceFields extends StatelessWidget {
  final AccountFormState formState;
  final CategoryState categoryState;
  final TextEditingController otherServiceController;
  final List<String> services;
  final VoidCallback onCreateCategory;

  const CategoryAndServiceFields({
    super.key,
    required this.formState,
    required this.categoryState,
    required this.otherServiceController,
    required this.services,
    required this.onCreateCategory,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final categories =
        categoryState is CategoryLoaded ? (categoryState as CategoryLoaded).categories : null;

    // Only pass a selected id that is in the list, otherwise the dropdown asserts.
    final selectedCategory = categories != null &&
            categories.any((c) => c.id == formState.selectedCategoryId)
        ? formState.selectedCategoryId
        : null;

    return Column(
      children: [
        if (categories != null)
          DropdownButtonFormField<int>(
            key: ValueKey('category-$selectedCategory-${categories.length}'),
            initialValue: selectedCategory,
            isExpanded: true,
            borderRadius: AppRadius.mdAll,
            icon: const Icon(AppIcons.chevronDown, size: 18),
            decoration: InputDecoration(
              labelText: l10n.accountFormCategoryHint,
              prefixIcon: const Icon(AppIcons.category, size: 20),
            ),
            items: [
              ...categories.map(
                (c) => DropdownMenuItem<int>(value: c.id, child: Text(c.name)),
              ),
              DropdownMenuItem(
                value: kCreateCategoryValue,
                child: Row(
                  children: [
                    Icon(AppIcons.createFolder, size: 18, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      l10n.accountFormCreateCategory,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            onChanged: (newValue) {
              if (newValue == kCreateCategoryValue) {
                onCreateCategory();
              } else {
                context.read<AccountFormCubit>().selectCategory(newValue);
              }
            },
            validator: (v) =>
                (v == null || v == kCreateCategoryValue) ? l10n.validationSelectCategory : null,
          )
        else
          const LinearProgressIndicator(),
        const SizedBox(height: AppSpacing.md),
        DropdownButtonFormField<String>(
          key: ValueKey('service-${formState.selectedService}'),
          initialValue: formState.selectedService,
          isExpanded: true,
          borderRadius: AppRadius.mdAll,
          icon: const Icon(AppIcons.chevronDown, size: 18),
          decoration: InputDecoration(
            labelText: l10n.accountFormServiceNameHint,
            prefixIcon: const Icon(AppIcons.service, size: 20),
          ),
          items: services
              .map((s) => DropdownMenuItem<String>(
                    value: s,
                    child: Text(s == kOtherServiceValue ? l10n.serviceOther : s),
                  ))
              .toList(),
          onChanged: (val) => context.read<AccountFormCubit>().selectService(val),
          validator: (v) => v == null ? l10n.validationSelectService : null,
        ),
        AnimatedSize(
          duration: AppDurations.medium,
          curve: AppDurations.curve,
          child: formState.selectedService == kOtherServiceValue
              ? Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: CustomTextField(
                    controller: otherServiceController,
                    labelText: l10n.accountFormEnterServiceName,
                    prefixIcon: AppIcons.edit,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? l10n.validationEnterServiceName : null,
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
