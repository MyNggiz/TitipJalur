import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/errand_model.dart';
import 'auth_service.dart';
import 'mock_data_service.dart';

/// Exception thrown when persistent local storage is unavailable or fails to write.
class LocalStorageException implements Exception {
  final String message;
  const LocalStorageException(this.message);

  @override
  String toString() => 'LocalStorageException: $message';
}

/// Service untuk menangani penyimpanan lokal persisten data titipan
/// menggunakan [SharedPreferences] dengan serialisasi JSON.
class ErrandLocalStorageService {
  static const String storageKey = 'titipjalur_errands_v1';

  final SharedPreferences? _prefs;
  final Future<SharedPreferences?> Function()? _prefsProvider;

  ErrandLocalStorageService({
    SharedPreferences? prefs,
    Future<SharedPreferences?> Function()? prefsProvider,
  })  : _prefs = prefs,
        _prefsProvider = prefsProvider;

  Future<SharedPreferences?> _getPrefs() async {
    if (_prefs != null) return _prefs;
    if (_prefsProvider != null) {
      return await _prefsProvider!();
    }
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }

  String get _activeStorageKey {
    final user = AuthService.instance.currentUser;
    if (user != null && !AuthService.hasSeededActivity(user)) {
      return '${storageKey}_${user.id}';
    }
    return storageKey;
  }

  bool get _shouldSeedDemoData {
    final user = AuthService.instance.currentUser;
    return user == null || AuthService.hasSeededActivity(user);
  }

  /// Memuat daftar pesanan titipan dari penyimpanan lokal.
  /// Akun testing default (`fahrel.hafiz@student.pradita.ac.id`) memuat data awal,
  /// sedangkan akun baru memulai dengan daftar kosong (`[]`).
  Future<List<ErrandModel>> loadErrands() async {
    try {
      final prefs = await _getPrefs();
      if (prefs == null) {
        return _shouldSeedDemoData
            ? MockDataService.getInitialErrands()
            : <ErrandModel>[];
      }
      final activeKey = _activeStorageKey;
      final jsonString = prefs.getString(activeKey);

      if (jsonString == null || jsonString.isEmpty) {
        if (!_shouldSeedDemoData) {
          return <ErrandModel>[];
        }
        final seedData = MockDataService.getInitialErrands();
        await saveErrands(seedData);
        return List<ErrandModel>.from(seedData);
      }

      final dynamic decoded = jsonDecode(jsonString);
      if (decoded is List) {
        final list = decoded
            .map<ErrandModel>(
              (dynamic item) =>
                  ErrandModel.fromMap(Map<String, dynamic>.from(item as Map)),
            )
            .toList();
        return list;
      }
      return _shouldSeedDemoData
          ? MockDataService.getInitialErrands()
          : <ErrandModel>[];
    } catch (_) {
      // Fallback aman jika terjadi error parsing
      return _shouldSeedDemoData
          ? MockDataService.getInitialErrands()
          : <ErrandModel>[];
    }
  }

  /// Menyimpan daftar pesanan titipan ke penyimpanan lokal secara persisten.
  /// Melempar [LocalStorageException] jika penyimpanan lokal tidak tersedia atau gagal menulis.
  Future<void> saveErrands(List<ErrandModel> errands) async {
    final SharedPreferences? prefs;
    try {
      prefs = await _getPrefs();
    } catch (e) {
      throw LocalStorageException('Penyimpanan lokal tidak tersedia: $e');
    }

    if (prefs == null) {
      throw const LocalStorageException(
        'Penyimpanan lokal tidak tersedia untuk menyimpan data titipan.',
      );
    }

    try {
      final jsonList = errands.map((e) => e.toMap()).toList();
      final jsonString = jsonEncode(jsonList);
      final saved = await prefs.setString(_activeStorageKey, jsonString);
      if (!saved) {
        throw const LocalStorageException(
          'Gagal menulis data titipan ke penyimpanan lokal.',
        );
      }
    } on LocalStorageException {
      rethrow;
    } catch (e) {
      throw LocalStorageException(
        'Gagal menyimpan data titipan ke penyimpanan lokal: $e',
      );
    }
  }

  /// Menghapus seluruh data titipan dari penyimpanan lokal (reset).
  Future<void> clear() async {
    final SharedPreferences? prefs;
    try {
      prefs = await _getPrefs();
    } catch (e) {
      throw LocalStorageException('Penyimpanan lokal tidak tersedia: $e');
    }

    if (prefs == null) {
      throw const LocalStorageException(
        'Penyimpanan lokal tidak tersedia untuk menghapus data titipan.',
      );
    }

    try {
      final removed = await prefs.remove(storageKey);
      if (!removed) {
        throw const LocalStorageException(
          'Gagal menghapus data titipan dari penyimpanan lokal.',
        );
      }
    } on LocalStorageException {
      rethrow;
    } catch (e) {
      throw LocalStorageException(
        'Gagal menghapus data titipan dari penyimpanan lokal: $e',
      );
    }
  }
}
