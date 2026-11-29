import 'package:secure_accounts/core/services/encryption_service.dart';
import 'package:secure_accounts/features/home/cubit/account_cubit/states.dart';
import 'package:secure_accounts/features/home/cubit/category_cubit/states.dart';
import 'package:secure_accounts/features/home/logic/vault_insights.dart';
import 'package:secure_accounts/model/account_model.dart';
import 'package:secure_accounts/model/category_model.dart';

const sampleCategories = [
  Category(id: 1, userId: 1, name: 'Email', categoryOrder: 0, profileTag: 'real'),
  Category(id: 2, userId: 1, name: 'Social', categoryOrder: 1, profileTag: 'real'),
  Category(id: 3, userId: 1, name: 'Work', categoryOrder: 2, profileTag: 'real'),
];

/// Builds a small, realistic vault encrypted with [masterPassword].
List<Account> buildSampleAccounts({String masterPassword = 'Sample-Pass1!'}) {
  final crypto = EncryptionService()..init(masterPassword);
  Account a(int id, int cat, String service, String user, String pass) => Account(
        id: id,
        userId: 1,
        categoryId: cat,
        serviceName: service,
        username: user,
        password: crypto.encryptText(pass),
        profileTag: 'real',
        accountOrder: id,
        notes: id == 1 ? 'Recovery codes stored in the Secret Vault.' : null,
        recoveryAccount: id == 1 ? 'backup@outlook.com' : null,
        customFields: id == 1 ? const {'Backup PIN': '4821'} : const {},
      );
  return [
    a(1, 1, 'Gmail', 'nour.dev@gmail.com', 'G7#kLp!29qRz'),
    a(2, 1, 'Gmail', 'nour.work@gmail.com', 'password1'),
    a(3, 1, 'Outlook', 'nour@outlook.com', 'Tr0ub4dor&3x'),
    a(4, 2, 'Instagram', 'nour.photos', 'Sunshine!2024'),
    a(5, 2, 'Facebook', 'nour.shkeir', 'Sunshine!2024'),
    a(6, 3, 'GitHub', 'nour-dev', 'Xq9!vB2#mL7@pZ'),
    a(7, 3, 'Figma', 'design@studio.io', 'figma123'),
  ];
}

AccountLoaded sampleAccountState({bool unlocked = true}) {
  final accounts = buildSampleAccounts();
  final crypto = EncryptionService();
  return AccountLoaded(
    accounts,
    insights: unlocked ? VaultInsights.compute(accounts, crypto.tryDecryptText) : null,
  );
}

const CategoryLoaded sampleCategoryState = CategoryLoaded(sampleCategories);
