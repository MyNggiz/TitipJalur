import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';

/// Menyimpan dan menyinkronkan preferensi perjalanan & layanan pengguna secara persisten.
class UserPreferencesService extends ChangeNotifier {
  UserPreferencesService._internal();
  static final UserPreferencesService instance =
      UserPreferencesService._internal();

  static const String _keyRadiusKm = 'titipjalur_pref_radius_km';
  static const String _keyOfflineFirst = 'titipjalur_pref_offline_first';
  static const String _keyNearbyNotif = 'titipjalur_pref_nearby_notif';
  static const String _keyAutoRunner = 'titipjalur_pref_auto_runner';

  double _commuterRadius = 3.0;
  bool _offlineFirstMode = true;
  bool _nearbyNotifications = true;
  bool _autoRunnerMode = false;
  bool _loaded = false;

  double get commuterRadius => _commuterRadius;
  bool get offlineFirstMode => _offlineFirstMode;
  bool get nearbyNotifications => _nearbyNotifications;
  bool get autoRunnerMode => _autoRunnerMode;

  Future<void> load({bool force = false}) async {
    if (_loaded && !force) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      _commuterRadius =
          (prefs.getDouble(_keyRadiusKm) ?? 3.0).clamp(0.5, 5.0);
      _offlineFirstMode = prefs.getBool(_keyOfflineFirst) ?? true;
      _nearbyNotifications = prefs.getBool(_keyNearbyNotif) ?? true;
      _autoRunnerMode = prefs.getBool(_keyAutoRunner) ?? false;
      _loaded = true;
      notifyListeners();
    } catch (_) {
      // Tetap gunakan nilai default aman bila SharedPreferences belum siap.
    }
  }

  Future<void> setCommuterRadius(double value) async {
    final clamped = value.clamp(0.5, 5.0);
    _commuterRadius = clamped;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_keyRadiusKm, clamped);
    } catch (_) {}
  }

  Future<void> setOfflineFirstMode(bool enabled) async {
    _offlineFirstMode = enabled;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyOfflineFirst, enabled);
    } catch (_) {}
  }

  Future<void> setNearbyNotifications(bool enabled) async {
    _nearbyNotifications = enabled;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyNearbyNotif, enabled);
    } catch (_) {}
  }

  Future<void> setAutoRunnerMode(bool enabled) async {
    _autoRunnerMode = enabled;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyAutoRunner, enabled);
      if (enabled && AuthService.instance.isAuthenticated) {
        await AuthService.instance.switchRole('Runner');
      }
    } catch (_) {}
  }

  @visibleForTesting
  void resetForTest() {
    _commuterRadius = 3.0;
    _offlineFirstMode = true;
    _nearbyNotifications = true;
    _autoRunnerMode = false;
    _loaded = false;
  }
}
