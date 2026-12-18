import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../models/errand_model.dart';
import '../services/app_notification_service.dart';
import '../services/errand_api_service.dart';
import '../services/errand_business_validator.dart';
import '../services/errand_local_storage_service.dart';
import '../services/geo_location_service.dart';
import '../services/mock_data_service.dart';
import '../services/pod_camera_service.dart';
abstract class ErrandRepository {
  Future<List<ErrandModel>> getErrands({
    bool simulateError = false,
    bool simulateEmpty = false,
  });

  Future<ErrandModel> createErrand(
    ErrandModel errand, {
    bool simulateError = false,
  });

  Future<ErrandModel> acceptErrand(
    String id, {
    String runnerName = 'Runner',
    String? runnerId,
  });

  Future<ErrandModel> completeErrand(String id, {String? proofOfDeliveryPath});
  Future<void> deleteErrand(String id);
}

class ErrandRepositoryImpl implements ErrandRepository {
  ErrandRepositoryImpl({
    List<ErrandModel>? initialErrands,
    ErrandLocalStorageService? localStorageService,
    ErrandApiService? apiService,
    IAppNotificationService? notificationService,
    this.fallbackToLocalOnNetworkError = false,
  })  : _localStorageService = localStorageService,
        _apiService = apiService,
        _notificationService = notificationService,
        _errands = List<ErrandModel>.from(
          initialErrands ?? MockDataService.getInitialErrands(),
        );

  final ErrandLocalStorageService? _localStorageService;
  final ErrandApiService? _apiService;
  final IAppNotificationService? _notificationService;
  final bool fallbackToLocalOnNetworkError;
  List<ErrandModel> _errands;
  bool _isLoadedFromStorage = false;
  @override
  Future<List<ErrandModel>> getErrands({
    bool simulateError = false,
    bool simulateEmpty = false,
  }) async {
    if (simulateError) {
      throw Exception(
        'Gagal menghubungi server titipan. Periksa koneksi Anda.',
      );
    }
    if (simulateEmpty) {
      return <ErrandModel>[];
    }

    // 1. If remote API service is injected, attempt remote sync
    if (_apiService != null) {
      try {
        final remoteErrands = await _apiService!.fetchErrands();
        _errands = List<ErrandModel>.from(remoteErrands);
        await _localStorageService?.saveErrands(_errands);
        _isLoadedFromStorage = true;
        return List<ErrandModel>.from(_errands);
      } catch (e) {
        // Fallback to local storage on network/connection failure if available
        final storage = _localStorageService;
        if (storage != null) {
          final localCached = await storage.loadErrands();
          if (localCached.isNotEmpty || fallbackToLocalOnNetworkError) {
            _errands = List<ErrandModel>.from(localCached);
            _isLoadedFromStorage = true;
            return List<ErrandModel>.from(_errands);
          }
        }
        if (fallbackToLocalOnNetworkError) {
          return List<ErrandModel>.from(_errands);
        }
        rethrow;
      }
    }

    // 2. Fallback to local-first / memory storage
    await Future<void>.delayed(const Duration(milliseconds: 10));
    final storage = _localStorageService;
    if (!_isLoadedFromStorage && storage != null) {
      final loaded = await storage.loadErrands();
      _errands = List<ErrandModel>.from(loaded);
      _isLoadedFromStorage = true;
    }

    return List<ErrandModel>.from(_errands);
  }

  @override
  Future<ErrandModel> createErrand(
    ErrandModel errand, {
    bool simulateError = false,
  }) async {
    // Validate domain business constraints
    ErrandBusinessValidator.validateErrandCreation(errand);

    if (simulateError) {
      throw Exception(
        'Gagal memproses pembuatan titipan baru. Silakan coba lagi.',
      );
    }

    ErrandModel created = errand;
    if (_apiService != null) {
      try {
        created = await _apiService!.createErrand(errand);
      } catch (_) {
        if (!fallbackToLocalOnNetworkError) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    } else {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }

    _errands.insert(0, created);
    try {
      await _localStorageService?.saveErrands(_errands);
    } catch (_) {
      _errands.removeAt(0);
      rethrow;
    }
    await _notificationService?.showOrderCreatedNotification(
      item: created.item,
      tip: created.tip,
    );
    return created;
  }

  @override
  Future<ErrandModel> acceptErrand(
    String id, {
    String runnerName = 'Runner',
    String? runnerId,
  }) async {
    final index = _errands.indexWhere((element) => element.id == id);
    if (index == -1) {
      throw Exception('Titipan dengan ID $id tidak ditemukan.');
    }

    final current = _errands[index];
    ErrandBusinessValidator.validateAccept(current, runnerName);

    ErrandModel updated = current.copyWith(
      status: OrderStatus.accepted,
      runnerName: runnerName,
      runnerId: runnerId,
    );
    if (_apiService != null) {
      try {
        updated = await _apiService!.acceptErrand(id, runnerName: runnerName);
        updated = updated.copyWith(
          runnerName: updated.runnerName ?? runnerName,
          runnerId: updated.runnerId ?? runnerId,
        );
      } catch (_) {
        if (!fallbackToLocalOnNetworkError) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    } else {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }

    _errands[index] = updated;
    try {
      await _localStorageService?.saveErrands(_errands);
    } catch (_) {
      _errands[index] = current;
      rethrow;
    }
    await _notificationService?.showOrderAcceptedNotification(
      item: updated.item,
      runnerName: runnerName,
    );
    return updated;
  }

  @override
  Future<ErrandModel> completeErrand(
    String id, {
    String? proofOfDeliveryPath,
  }) async {
    final index = _errands.indexWhere((element) => element.id == id);
    if (index == -1) {
      throw Exception('Titipan dengan ID $id tidak ditemukan.');
    }

    final current = _errands[index];
    ErrandBusinessValidator.validateComplete(current);

    ErrandModel updated = current.copyWith(
      status: OrderStatus.completed,
      proofOfDeliveryPath: proofOfDeliveryPath ?? current.proofOfDeliveryPath,
    );
    if (_apiService != null) {
      try {
        updated = await _apiService!.completeErrand(id);
        if (proofOfDeliveryPath != null) {
          updated = updated.copyWith(proofOfDeliveryPath: proofOfDeliveryPath);
        }
      } catch (_) {
        if (!fallbackToLocalOnNetworkError) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    } else {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }

    _errands[index] = updated;
    try {
      await _localStorageService?.saveErrands(_errands);
    } catch (_) {
      _errands[index] = current;
      rethrow;
    }
    await _notificationService?.showOrderCompletedNotification(
      item: updated.item,
      hasProofOfDelivery: updated.proofOfDeliveryPath != null,
    );
    return updated;
  }
  @override
  Future<void> deleteErrand(String id) async {
    final index = _errands.indexWhere((element) => element.id == id);
    if (index == -1) {
      throw Exception('Titipan dengan ID $id tidak ditemukan.');
    }

    final current = _errands[index];
    ErrandBusinessValidator.validateCancellation(current);

    if (_apiService != null) {
      try {
        await _apiService!.deleteErrand(id);
      } catch (_) {
        if (!fallbackToLocalOnNetworkError) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    } else {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }

    _errands.removeAt(index);
    try {
      await _localStorageService?.saveErrands(_errands);
    } catch (_) {
      _errands.insert(index, current);
      rethrow;
    }
  }
}

final errandLocalStorageServiceProvider =
    Provider<ErrandLocalStorageService>((ref) {
  return ErrandLocalStorageService();
});

const String _defaultApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://127.0.0.1:8082/api/v1',
);

final errandApiServiceProvider = Provider<ErrandApiService>((ref) {
  return ErrandApiService(
    client: http.Client(),
    baseUrl: Uri.parse(_defaultApiBaseUrl),
    timeoutDuration: const Duration(seconds: 3),
  );
});

final podCameraServiceProvider = Provider<IPodCameraService>((ref) {
  return PodCameraService();
});

final geoLocationServiceProvider = Provider<IGeoLocationService>((ref) {
  return GeoLocationService();
});

final appNotificationServiceProvider = Provider<IAppNotificationService>((ref) {
  return AppNotificationService();
});

final errandRepositoryProvider = Provider<ErrandRepository>((ref) {
  final storage = ref.watch(errandLocalStorageServiceProvider);
  final apiService = ref.watch(errandApiServiceProvider);
  final notifications = ref.watch(appNotificationServiceProvider);
  return ErrandRepositoryImpl(
    localStorageService: storage,
    apiService: apiService,
    notificationService: notifications,
    fallbackToLocalOnNetworkError: true,
  );
});
