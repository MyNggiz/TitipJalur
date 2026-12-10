import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'profile_validator.dart';

/// Exception thrown when authentication, registration, or password reset fails.
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

/// Authentication, account registry, and role management service for TitipJalur.
/// Persists registered accounts and active user sessions via SharedPreferences.
class AuthService extends ChangeNotifier {
  AuthService._();
  static final AuthService instance = AuthService._();
  factory AuthService() => instance;

  static const String _userStorageKey = 'titip_jalur_active_user_session';
  static const String _accountsStorageKey =
      'titip_jalur_registered_accounts_v1';
  static const String defaultTestEmail = 'fahrel.hafiz@student.pradita.ac.id';
  static const String defaultTestPassword = '123456';

  /// Returns `true` only for the single pre-seeded testing account
  /// (`fahrel.hafiz@student.pradita.ac.id` / `usr_mhs_01`) or when no user
  /// session is active in isolated widget previews. Newly registered accounts
  /// return `false` so they start with zero activity log/usage.
  static bool hasSeededActivity(UserModel? user) {
    if (user == null) return true;
    return user.id == 'usr_mhs_01' ||
        user.email.trim().toLowerCase() == defaultTestEmail;
  }

  UserModel? _currentUser;
  bool _isInitialized = false;

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isRunner =>
      _currentUser?.role.toLowerCase() == 'runner' ||
      _currentUser?.role.toLowerCase() == 'komuter';
  bool get isRequester => !isRunner;

  /// Restores saved authentication session from local disk on app startup.
  Future<UserModel?> restoreSession({bool force = false}) async {
    if (_isInitialized && !force) return _currentUser;
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(_userStorageKey);
      if (jsonStr != null && jsonStr.isNotEmpty) {
        final map = jsonDecode(jsonStr) as Map<String, dynamic>;
        _currentUser = UserModel.fromMap(map);
      } else {
        _currentUser = null;
      }
    } catch (e) {
      _currentUser = null;
      debugPrint('[AuthService] Gagal memulihkan sesi login: $e');
    }
    _isInitialized = true;
    notifyListeners();
    return _currentUser;
  }

  @visibleForTesting
  void resetForTest() {
    _currentUser = null;
    _isInitialized = false;
  }

  /// Registers a new student/commuter account and persists it locally.
  Future<UserModel> registerAccount({
    required String name,
    required String email,
    required String password,
    String? nim,
    String? phoneNumber,
    String role = 'Mahasiswa',
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));

    final trimmedName = name.trim();
    final nameErr = ProfileValidator.validateName(trimmedName);
    if (nameErr != null) {
      throw AuthException(nameErr);
    }

    final emailKey = _normalizeEmail(email);
    final emailErr = ProfileValidator.validateEmail(emailKey);
    if (emailErr != null) {
      throw AuthException(emailErr);
    }

    final trimmedNim = nim?.trim() ?? '';
    if (trimmedNim.isNotEmpty) {
      final nimErr = ProfileValidator.validateNim(trimmedNim);
      if (nimErr != null) {
        throw AuthException(nimErr);
      }
    }

    final trimmedPassword = password.trim();
    if (trimmedPassword.length < 6) {
      throw const AuthException('Kata sandi minimal 6 karakter.');
    }

    final accounts = await _loadAccountsMap();
    if (accounts.containsKey(emailKey)) {
      throw const AuthException(
        'Email ini sudah terdaftar. Silakan masuk atau gunakan Lupa Password.',
      );
    }

    final newUser = UserModel(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: trimmedName,
      email: emailKey,
      role: role,
      nim: trimmedNim.isNotEmpty ? trimmedNim : null,
      phoneNumber: phoneNumber?.trim().isNotEmpty == true
          ? phoneNumber!.trim()
          : null,
    );

    accounts[emailKey] = {
      'user': newUser.toMap(),
      'passwordHash': _hashPassword(emailKey, trimmedPassword),
    };
    await _saveAccountsMap(accounts);

    _currentUser = newUser;
    _isInitialized = true;
    await _saveSessionToDisk();
    notifyListeners();
    return newUser;
  }

  /// Authenticates against persisted registered accounts with strict validation.
  Future<UserModel> loginWithCredentials(
    String email,
    String password,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));

    final emailKey = _normalizeEmail(email);
    final emailErr = ProfileValidator.validateEmail(emailKey);
    if (emailErr != null) {
      throw AuthException(emailErr);
    }

    final trimmedPassword = password.trim();
    if (trimmedPassword.length < 6) {
      throw const AuthException('Kata sandi minimal 6 karakter.');
    }

    final accounts = await _loadAccountsMap();
    final record = accounts[emailKey];
    if (record == null) {
      throw const AuthException(
        'Email belum terdaftar. Silakan buat akun di tab Daftar Akun.',
      );
    }

    final storedHash = record['passwordHash'] as String?;
    final inputHash = _hashPassword(emailKey, trimmedPassword);
    if (storedHash == null || storedHash != inputHash) {
      throw const AuthException(
        'Kata sandi salah. Periksa kembali atau klik Lupa Password.',
      );
    }

    final rawUser = record['user'];
    if (rawUser is! Map<String, dynamic>) {
      throw const AuthException('Data akun rusak. Silakan daftar ulang.');
    }

    _currentUser = UserModel.fromMap(rawUser);
    _isInitialized = true;
    await _saveSessionToDisk();
    notifyListeners();
    return _currentUser!;
  }

  /// Resets password for a registered account after verifying registered email & NIM.
  Future<void> resetPassword({
    required String email,
    required String nim,
    required String newPassword,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));

    final emailKey = _normalizeEmail(email);
    final emailErr = ProfileValidator.validateEmail(emailKey);
    if (emailErr != null) {
      throw AuthException(emailErr);
    }

    final trimmedNim = nim.trim();
    final nimErr = ProfileValidator.validateNim(trimmedNim);
    if (nimErr != null) {
      throw AuthException(nimErr);
    }

    final trimmedPassword = newPassword.trim();
    if (trimmedPassword.length < 6) {
      throw const AuthException('Kata sandi baru minimal 6 karakter.');
    }

    final accounts = await _loadAccountsMap();
    final record = accounts[emailKey];
    if (record == null) {
      throw const AuthException('Email belum terdaftar di sistem.');
    }

    final rawUser = record['user'];
    if (rawUser is Map<String, dynamic>) {
      final storedNim = (rawUser['nim'] as String?)?.trim() ?? '';
      if (storedNim.isNotEmpty && storedNim != trimmedNim) {
        throw const AuthException(
          'NIM tidak sesuai dengan data akun yang terdaftar.',
        );
      }
      if (storedNim.isEmpty) {
        final updatedUser =
            UserModel.fromMap(rawUser).copyWith(nim: trimmedNim);
        record['user'] = updatedUser.toMap();
      }
    }

    record['passwordHash'] = _hashPassword(emailKey, trimmedPassword);
    accounts[emailKey] = record;
    await _saveAccountsMap(accounts);
  }

  Future<bool> hasRegisteredAccount(String email) async {
    final accounts = await _loadAccountsMap();
    return accounts.containsKey(_normalizeEmail(email));
  }

  /// Legacy login helper retained for compatibility with P7/P11 direct session tests.
  /// If an account is already registered for [email], enforces strict password verification.
  Future<UserModel> login(
    String email,
    String password, {
    String role = 'Mahasiswa',
  }) async {
    final emailKey = _normalizeEmail(email);
    final accounts = await _loadAccountsMap();
    if (accounts.containsKey(emailKey)) {
      final user = await loginWithCredentials(emailKey, password);
      if (role != user.role) {
        return (await switchRole(role)) ?? user;
      }
      return user;
    }

    await Future<void>.delayed(const Duration(milliseconds: 150));
    final rawName = emailKey.contains('@') ? emailKey.split('@').first : emailKey;
    final displayName = rawName.isNotEmpty
        ? '${rawName[0].toUpperCase()}${rawName.substring(1)}'
        : 'Pengguna';

    _currentUser = UserModel(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: displayName,
      email: emailKey,
      role: role,
    );

    _isInitialized = true;
    await _saveSessionToDisk();
    notifyListeners();
    return _currentUser!;
  }

  Future<UserModel> loginAsGuest({String role = 'Mahasiswa'}) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    _currentUser = UserModel.guest().copyWith(role: role);
    _isInitialized = true;
    await _saveSessionToDisk();
    notifyListeners();
    return _currentUser!;
  }

  /// Toggles or sets user role (e.g. switching between Requester and Runner).
  Future<UserModel?> switchRole(String newRole) async {
    if (_currentUser == null) return null;
    _currentUser = _currentUser!.copyWith(role: newRole);
    await _saveSessionToDisk();
    await _syncCurrentUserToAccountRegistry();
    notifyListeners();
    return _currentUser;
  }

  /// Updates the current active user and persists the updated model to local disk.
  Future<void> setCurrentUser(UserModel user) async {
    _currentUser = user;
    _isInitialized = true;
    await _saveSessionToDisk();
    await _syncCurrentUserToAccountRegistry();
    notifyListeners();
  }

  Future<void> logout() async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    _currentUser = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_userStorageKey);
    } catch (_) {}
    notifyListeners();
  }

  @override
  void dispose() {
    // Lindungi singleton dari disposal permanen saat widget test unmount
    if (identical(this, instance)) {
      return;
    }
    super.dispose();
  }

  String _normalizeEmail(String email) => email.trim().toLowerCase();

  String _hashPassword(String emailKey, String password) {
    final bytes = utf8.encode('titipjalur.v1::$emailKey::$password');
    var h1 = 0x811c9dc5;
    var h2 = 0x9e3779b9;
    for (var i = 0; i < bytes.length; i++) {
      final b = bytes[i];
      h1 ^= b;
      h1 = (h1 * 0x01000193) & 0xFFFFFFFF;
      h2 = ((h2 << 5) + h2 + b + i) & 0xFFFFFFFF;
    }
    final p1 = h1.toRadixString(16).padLeft(8, '0');
    final p2 = h2.toRadixString(16).padLeft(8, '0');
    final mix = ((h1 ^ h2) & 0xFFFFFFFF).toRadixString(16).padLeft(8, '0');
    return '$p1$p2$mix';
  }

  Future<Map<String, Map<String, dynamic>>> _loadAccountsMap() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(_accountsStorageKey);
      if (jsonStr == null || jsonStr.isEmpty) {
        final seeded = _buildInitialTestAccountRegistry();
        await _saveAccountsMap(seeded);
        return seeded;
      }
      final decoded = jsonDecode(jsonStr);
      if (decoded is! Map<String, dynamic>) {
        final seeded = _buildInitialTestAccountRegistry();
        await _saveAccountsMap(seeded);
        return seeded;
      }
      final result = <String, Map<String, dynamic>>{};
      for (final entry in decoded.entries) {
        if (entry.value is Map<String, dynamic>) {
          result[entry.key] = Map<String, dynamic>.from(
            entry.value as Map<String, dynamic>,
          );
        }
      }
      if (result.isEmpty) {
        final seeded = _buildInitialTestAccountRegistry();
        await _saveAccountsMap(seeded);
        return seeded;
      }
      return result;
    } catch (e) {
      debugPrint('[AuthService] Gagal membaca daftar akun: $e');
      return _buildInitialTestAccountRegistry();
    }
  }

  Map<String, Map<String, dynamic>> _buildInitialTestAccountRegistry() {
    final testUser = UserModel.guest();
    return {
      defaultTestEmail: {
        'user': testUser.toMap(),
        'passwordHash': _hashPassword(defaultTestEmail, defaultTestPassword),
      },
    };
  }

  Future<void> _saveAccountsMap(
    Map<String, Map<String, dynamic>> accounts,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_accountsStorageKey, jsonEncode(accounts));
    } catch (e) {
      debugPrint('[AuthService] Gagal menyimpan daftar akun: $e');
    }
  }

  Future<void> _syncCurrentUserToAccountRegistry() async {
    final user = _currentUser;
    if (user == null) return;
    final emailKey = _normalizeEmail(user.email);
    final accounts = await _loadAccountsMap();
    final existing = accounts[emailKey];
    if (existing != null) {
      existing['user'] = user.toMap();
      accounts[emailKey] = existing;
      await _saveAccountsMap(accounts);
    }
  }

  Future<void> _saveSessionToDisk() async {
    if (_currentUser == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userStorageKey, jsonEncode(_currentUser!.toMap()));
    } catch (e) {
      debugPrint('[AuthService] Gagal menyimpan sesi ke disk: $e');
    }
  }
}

final authServiceProvider = ChangeNotifierProvider<AuthService>((ref) {
  return AuthService.instance;
});

final currentUserProvider = Provider<UserModel?>((ref) {
  return ref.watch(authServiceProvider).currentUser;
});
