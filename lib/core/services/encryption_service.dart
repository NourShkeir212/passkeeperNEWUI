import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:encrypt/encrypt.dart' as encrypt;

class EncryptionService {
  // Singleton pattern
  static final EncryptionService _instance = EncryptionService._internal();
  factory EncryptionService() => _instance;
  EncryptionService._internal();

  encrypt.Encrypter? _encrypter;
  bool get isInitialized => _encrypter != null;
  /// Initializes the encrypter with a key derived from the user's master password.
  void init(String masterPassword) {
    final key = _deriveKey(masterPassword);
    _encrypter = encrypt.Encrypter(encrypt.AES(key));
  }

  /// Derives a secure 32-byte key from the user's password using SHA-256.
  encrypt.Key _deriveKey(String password) {
    var passwordBytes = utf8.encode(password);
    var hash = sha256.convert(passwordBytes);

    return encrypt.Key(Uint8List.fromList(hash.bytes));
  }

  /// Encrypts a piece of plain text.
  String encryptText(String plainText) {
    if (_encrypter == null) throw Exception("EncryptionService not initialized.");
    final iv = encrypt.IV.fromSecureRandom(16);
    final encrypted = _encrypter!.encrypt(plainText, iv: iv);
    return '${iv.base64}:${encrypted.base64}';
  }

  /// Decrypts a combined "iv:encrypted" string.
  String decryptText(String combined) {
    if (_encrypter == null) throw Exception("EncryptionService not initialized.");
    try {
      final parts = combined.split(':');
      if (parts.length != 2) return "Invalid Data";
      final iv = encrypt.IV.fromBase64(parts[0]);
      final encrypted = encrypt.Encrypted.fromBase64(parts[1]);
      return _encrypter!.decrypt(encrypted, iv: iv);
    } catch (e) {
      debugPrint('Decryption error: $e');
      return "Decryption Error";
    }
  }

  /// Like [decryptText], but returns `null` instead of a placeholder string
  /// when the value cannot be decrypted or the service is locked.
  String? tryDecryptText(String combined) {
    final encrypter = _encrypter;
    if (encrypter == null) return null;
    try {
      final parts = combined.split(':');
      if (parts.length != 2) return null;
      return encrypter.decrypt(
        encrypt.Encrypted.fromBase64(parts[1]),
        iv: encrypt.IV.fromBase64(parts[0]),
      );
    } catch (_) {
      return null;
    }
  }

  /// Hashes a password using SHA-256. This is a one-way process.
  String hashPassword(String password) {
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);
    return digest.toString(); // Returns the hex string representation of the hash
  }

  /// Creates a temporary encrypter instance from a given password.
  /// This is used for the master password change process.
  encrypt.Encrypter createEncrypter(String password) {
    final key = _deriveKey(password);
    return encrypt.Encrypter(encrypt.AES(key));
  }

  /// Encrypts [plainText] with a given [encrypter], in the same "iv:cipher"
  /// format as [encryptText]. Used to write data for another vault (the decoy)
  /// without touching the session key.
  String encryptWith(encrypt.Encrypter encrypter, String plainText) {
    final iv = encrypt.IV.fromSecureRandom(16);
    final encrypted = encrypter.encrypt(plainText, iv: iv);
    return '${iv.base64}:${encrypted.base64}';
  }

  /// Clears the encryption key from memory on logout.
  void clear() {
    _encrypter = null;
  }
}