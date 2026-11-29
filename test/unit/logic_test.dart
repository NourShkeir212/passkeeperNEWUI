import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:secure_accounts/core/services/encryption_service.dart';
import 'package:secure_accounts/core/services/password_generator_service.dart';
import 'package:secure_accounts/core/utils/password_strength.dart';
import 'package:secure_accounts/features/home/cubit/account_cubit/states.dart';
import 'package:secure_accounts/features/home/logic/account_filter.dart';
import 'package:secure_accounts/features/home/logic/vault_insights.dart';
import 'package:secure_accounts/model/account_model.dart';
import 'package:secure_accounts/model/category_model.dart';

Account _account(int id, {int category = 1, String service = 'Gmail', String user = 'a@b.c', String password = 'x'}) =>
    Account(
      id: id,
      userId: 1,
      categoryId: category,
      serviceName: service,
      username: user,
      password: password,
      profileTag: 'real',
    );

void main() {
  group('PasswordStrength', () {
    test('keeps the original 4-criteria scoring', () {
      expect(PasswordStrength.score(''), 0);
      expect(PasswordStrength.score('abc'), 0);
      expect(PasswordStrength.score('abcdefgh'), 0.25);
      expect(PasswordStrength.score('abcdEFGH'), 0.5);
      expect(PasswordStrength.score('abcdEFG1'), 0.75);
      expect(PasswordStrength.score('abcdEF1!'), 1.0);
    });

    test('weak means below 0.75', () {
      expect(PasswordStrength.isWeak('password'), isTrue);
      expect(PasswordStrength.isWeak('Password1'), isFalse);
    });
  });

  group('PasswordGeneratorService', () {
    test('honours the length', () {
      for (final length in [8, 16, 32]) {
        expect(PasswordGeneratorService.generatePassword(length: length).length, length);
      }
    });

    test('always contains every selected character class', () {
      for (var i = 0; i < 200; i++) {
        final p = PasswordGeneratorService.generatePassword(length: 8);
        expect(p, matches(RegExp(r'[a-z]')));
        expect(p, matches(RegExp(r'[A-Z]')));
        expect(p, matches(RegExp(r'[0-9]')));
        expect(p, matches(RegExp(r'[^a-zA-Z0-9]')));
      }
    });

    test('excludes classes that are turned off', () {
      final p = PasswordGeneratorService.generatePassword(
        length: 32,
        includeUppercase: false,
        includeNumbers: false,
        includeSymbols: false,
      );
      expect(p, matches(RegExp(r'^[a-z]{32}$')));
    });
  });

  group('VaultInsights', () {
    test('detects weak and reused passwords and skips undecryptable ones', () {
      final accounts = [
        _account(1, password: 'enc-strong-unique'),
        _account(2, password: 'enc-weak'),
        _account(3, password: 'enc-reused'),
        _account(4, password: 'enc-reused-2'),
        _account(5, password: 'enc-broken'),
      ];
      const plain = {
        'enc-strong-unique': 'Un1que!Pass',
        'enc-weak': 'password',
        'enc-reused': 'Same!Pass1',
        'enc-reused-2': 'Same!Pass1',
      };

      final insights = VaultInsights.compute(accounts, (e) => plain[e]);

      expect(insights.totalAccounts, 5);
      expect(insights.weakIds, {2});
      expect(insights.reusedIds, {3, 4});
      expect(insights.atRiskCount, 3);
      expect(insights.score, 40);
    });

    test('an empty vault scores 100', () {
      expect(VaultInsights.compute(const [], (_) => null).score, 100);
    });
  });

  group('applyAccountFilters', () {
    final accounts = [
      _account(1, category: 1, service: 'Gmail', user: 'john@gmail.com'),
      _account(2, category: 1, service: 'Outlook', user: 'work@outlook.com'),
      _account(3, category: 2, service: 'Facebook', user: 'john.fb'),
    ];

    test('returns null when nothing is filtered', () {
      expect(applyAccountFilters(accounts), isNull);
      expect(applyAccountFilters(accounts, query: '   '), isNull);
    });

    test('combines category and search (search no longer resets the category)', () {
      final result = applyAccountFilters(accounts, categoryId: 1, query: 'john');
      expect(result!.map((a) => a.id), [1]);
    });

    test('matches service name or username, case-insensitively', () {
      expect(applyAccountFilters(accounts, query: 'FACE')!.map((a) => a.id), [3]);
      expect(applyAccountFilters(accounts, query: 'work')!.map((a) => a.id), [2]);
    });

    test('filters by password health', () {
      const insights = VaultInsights(totalAccounts: 3, weakIds: {2}, reusedIds: {1, 3});
      expect(
        applyAccountFilters(accounts, securityFilter: SecurityFilter.weak, insights: insights)!.map((a) => a.id),
        [2],
      );
      expect(
        applyAccountFilters(accounts, securityFilter: SecurityFilter.reused, insights: insights)!.map((a) => a.id),
        [1, 3],
      );
    });
  });

  group('Models', () {
    test('Account map round-trip keeps every column, including custom fields', () {
      const account = Account(
        id: 7,
        userId: 1,
        categoryId: 2,
        serviceName: 'GitHub',
        username: 'dev',
        password: 'iv:cipher',
        recoveryAccount: 'r@x.y',
        phoneNumbers: '123',
        notes: 'note',
        isFavorite: true,
        customFields: {'PIN': '1234'},
        accountOrder: 3,
        profileTag: 'decoy',
      );
      final map = account.toMap();
      expect(map['customFields'], jsonEncode({'PIN': '1234'}));
      expect(map['isFavorite'], 1);
      expect(Account.fromMap(map), account);
    });

    test('Account equality notices custom-field edits', () {
      const a = Account(userId: 1, categoryId: 1, serviceName: 's', username: 'u', password: 'p', profileTag: 'real');
      expect(a.copyWith(customFields: {'k': 'v'}) == a, isFalse);
    });

    test('Category.copyWith keeps the profile tag', () {
      const c = Category(id: 1, userId: 1, name: 'Work', profileTag: 'decoy');
      expect(c.copyWith(name: 'Home').profileTag, 'decoy');
    });
  });

  group('EncryptionService', () {
    final service = EncryptionService();
    tearDown(service.clear);

    test('round-trips text in the iv:cipher format', () {
      service.init('master-Pass1!');
      final encrypted = service.encryptText('secret');
      expect(encrypted.split(':'), hasLength(2));
      expect(service.decryptText(encrypted), 'secret');
      expect(service.tryDecryptText(encrypted), 'secret');
    });

    test('encryptWith produces data readable with that key only', () {
      service.init('real-Pass1!');
      final decoyEncrypter = service.createEncrypter('decoy-Pass1!');
      final forDecoy = service.encryptWith(decoyEncrypter, 'fake');

      // The session key stays untouched and cannot read decoy data.
      expect(service.isInitialized, isTrue);
      expect(service.tryDecryptText(forDecoy), isNull);

      service.init('decoy-Pass1!');
      expect(service.decryptText(forDecoy), 'fake');
    });

    test('tryDecryptText returns null while locked or on bad data', () {
      expect(service.tryDecryptText('a:b'), isNull);
      service.init('k');
      expect(service.tryDecryptText('not-valid'), isNull);
    });
  });
}
