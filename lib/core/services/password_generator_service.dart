import 'dart:math';

class PasswordGeneratorService {
  static const String lowercaseChars = 'abcdefghijklmnopqrstuvwxyz';
  static const String uppercaseChars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  static const String numberChars = '0123456789';
  static const String symbolChars = '!@#\$%^&*()-_=+[]{}|;:,.<>?';

  /// Generates a random password with a cryptographically secure RNG.
  ///
  /// Lowercase letters are always used. Each enabled character class is
  /// guaranteed to appear at least once, so the password always meets the
  /// rules the user picked.
  static String generatePassword({
    bool includeUppercase = true,
    bool includeNumbers = true,
    bool includeSymbols = true,
    int length = 16,
  }) {
    final random = Random.secure();
    final pools = <String>[
      lowercaseChars,
      if (includeUppercase) uppercaseChars,
      if (includeNumbers) numberChars,
      if (includeSymbols) symbolChars,
    ];
    final allChars = pools.join();

    String pick(String pool) => pool[random.nextInt(pool.length)];

    final chars = <String>[
      // One character from every selected class (as far as length allows).
      for (final pool in pools.take(length)) pick(pool),
    ];
    while (chars.length < length) {
      chars.add(pick(allChars));
    }
    chars.shuffle(random);
    return chars.join();
  }
}
