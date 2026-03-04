import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:cat_tinder/domain/repositories/i_auth_repository.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthRepository implements IAuthRepository {
  final FlutterSecureStorage _secureStorage;
  final SharedPreferences _prefs;

  static const _keyPrefix = 'auth_user_';
  static const _keyLoggedIn = 'auth_logged_in';
  static const _keyCurrentEmail = 'auth_current_email';

  AuthRepository({
    required FlutterSecureStorage secureStorage,
    required SharedPreferences prefs,
  })  : _secureStorage = secureStorage,
        _prefs = prefs;

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  String _passwordKey(String email) => '${_keyPrefix}password_$email';
  String _nameKey(String email) => '${_keyPrefix}name_$email';

  @override
  Future<bool> register({
    required String email,
    required String password,
    required String name,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final existing = await _secureStorage.read(
      key: _passwordKey(normalizedEmail),
    );
    if (existing != null) {
      return false;
    }

    await _secureStorage.write(
      key: _passwordKey(normalizedEmail),
      value: _hashPassword(password),
    );
    await _secureStorage.write(
      key: _nameKey(normalizedEmail),
      value: name.trim(),
    );

    await _prefs.setBool(_keyLoggedIn, true);
    await _prefs.setString(_keyCurrentEmail, normalizedEmail);

    return true;
  }

  @override
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final storedHash = await _secureStorage.read(
      key: _passwordKey(normalizedEmail),
    );
    if (storedHash == null) return false;

    final inputHash = _hashPassword(password);
    if (storedHash != inputHash) return false;

    await _prefs.setBool(_keyLoggedIn, true);
    await _prefs.setString(_keyCurrentEmail, normalizedEmail);

    return true;
  }

  @override
  Future<void> logout() async {
    await _prefs.setBool(_keyLoggedIn, false);
    await _prefs.remove(_keyCurrentEmail);
  }

  @override
  Future<bool> isLoggedIn() async {
    return _prefs.getBool(_keyLoggedIn) ?? false;
  }

  @override
  Future<String?> currentUserName() async {
    final email = _prefs.getString(_keyCurrentEmail);
    if (email == null) return null;
    return await _secureStorage.read(key: _nameKey(email));
  }

  @override
  Future<String?> currentUserEmail() async {
    return _prefs.getString(_keyCurrentEmail);
  }
}
