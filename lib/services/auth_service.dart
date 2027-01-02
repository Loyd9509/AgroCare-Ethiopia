import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'diagnosis_service.dart';

class AuthService {
  static const String adminEmail = 'admin@agrocare.com';

  // Given at run time, so it is never written in the code.
  static const String _adminPassword = String.fromEnvironment('ADMIN_PASSWORD');

  final DiagnosisService _databaseService = DiagnosisService();

  final Pbkdf2 _algorithm = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 100000,
    bits: 256,
  );

  String _randomSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64Encode(bytes);
  }

  Future<String> _hashPassword(String password, String salt) async {
    final key = await _algorithm.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: base64Decode(salt),
    );

    return base64Encode(await key.extractBytes());
  }

  bool _constantTimeEquals(String a, String b) {
    final first = utf8.encode(a);
    final second = utf8.encode(b);

    if (first.length != second.length) return false;

    var difference = 0;
    for (var i = 0; i < first.length; i++) {
      difference |= first[i] ^ second[i];
    }

    return difference == 0;
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();

    if (cleanName.isEmpty || cleanEmail.isEmpty || password.length < 8) {
      throw ArgumentError(
        'Please enter valid details and a password of at least 8 characters.',
      );
    }

    if (cleanEmail == adminEmail) {
      throw StateError('This email is reserved for the administrator.');
    }

    final db = await _databaseService.database;

    final existing = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [cleanEmail],
      limit: 1,
    );

    if (existing.isNotEmpty) {
      throw StateError('An account with this email already exists.');
    }

    final salt = _randomSalt();
    final passwordHash = await _hashPassword(password, salt);

    final userId = DiagnosisService.newId();

    await db.insert('users', {
      'id': userId,
      'name': cleanName,
      'email': cleanEmail,
      'password_hash': passwordHash,
      'password_salt': salt,
      'created_at': DateTime.now().toIso8601String(),
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('currentUserId', userId);
  }

  // Creates the admin account, or updates its password.
  Future<void> _ensureAdminAccount() async {
    if (_adminPassword.length < 8) return;

    final db = await _databaseService.database;
    final salt = _randomSalt();
    final values = {
      'password_hash': await _hashPassword(_adminPassword, salt),
      'password_salt': salt,
      'role': 'admin',
    };

    final updated = await db.update(
      'users',
      values,
      where: 'email = ?',
      whereArgs: [adminEmail],
    );

    if (updated == 0) {
      await db.insert('users', {
        'id': DiagnosisService.newId(),
        'name': 'Administrator',
        'email': adminEmail,
        'created_at': DateTime.now().toIso8601String(),
        ...values,
      });
    }
  }

  /// Logs in and returns the user's role: 'admin' or 'farmer'.
  Future<String> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();

    if (cleanEmail == adminEmail) {
      await _ensureAdminAccount();
    }

    final db = await _databaseService.database;

    final users = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [cleanEmail],
      limit: 1,
    );

    if (users.isEmpty) {
      throw StateError('Invalid email or password.');
    }

    final user = users.first;
    final salt = user['password_salt'] as String;
    final savedHash = user['password_hash'] as String;
    final enteredHash = await _hashPassword(password, salt);

    if (!_constantTimeEquals(savedHash, enteredHash)) {
      throw StateError('Invalid email or password.');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('currentUserId', user['id'] as String);

    return user['role'] as String;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('currentUserId');
  }

  Future<bool> get isLoggedIn async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('currentUserId');
  }

  Future<Map<String, dynamic>?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('currentUserId');

    if (userId == null) return null;

    final db = await _databaseService.database;

    final users = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );

    return users.isEmpty ? null : users.first;
  }
}
