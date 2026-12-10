import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// Exception thrown when location service on device is disabled.
class LocationServiceDisabledException implements Exception {
  final String message;
  const LocationServiceDisabledException([this.message = 'Layanan lokasi GPS perangkat nonaktif.']);

  @override
  String toString() => 'LocationServiceDisabledException: $message';
}

/// Exception thrown when location permission is denied.
class LocationPermissionDeniedException implements Exception {
  final String message;
  const LocationPermissionDeniedException([this.message = 'Izin akses lokasi GPS ditolak oleh pengguna.']);

  @override
  String toString() => 'LocationPermissionDeniedException: $message';
}

/// Exception thrown when location permission is permanently denied.
class LocationPermissionPermanentlyDeniedException implements Exception {
  final String message;
  const LocationPermissionPermanentlyDeniedException([
    this.message = 'Izin lokasi GPS ditolak permanen. Buka pengaturan aplikasi untuk memberikan izin.',
  ]);

  @override
  String toString() => 'LocationPermissionPermanentlyDeniedException: $message';
}

/// Geographic coordinates data structure.
class GeoCoordinates {
  final double latitude;
  final double longitude;

  const GeoCoordinates({required this.latitude, required this.longitude});

  @override
  String toString() => 'GeoCoordinates(lat: $latitude, lng: $longitude)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GeoCoordinates &&
          other.latitude == latitude &&
          other.longitude == longitude;

  @override
  int get hashCode => latitude.hashCode ^ longitude.hashCode;
}

/// Abstract contract for location service, enabling isolated unit test mocking.
abstract class IGeoLocationService {
  Future<GeoCoordinates> getCurrentLocation();

  double calculateDistanceKm({
    required double startLatitude,
    required double startLongitude,
    required double endLatitude,
    required double endLongitude,
  });

  Future<bool> isLocationServiceReady();
}

/// Production implementation of location operations and Haversine distance engine.
class GeoLocationService implements IGeoLocationService {
  // Pradita University Campus Central Coordinates (Scientia Business Park, Gading Serpong)
  static const double campusDefaultLat = -6.2598;
  static const double campusDefaultLng = 106.6179;

  @override
  Future<bool> isLocationServiceReady() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return false;

      final permission = await Geolocator.checkPermission();
      return permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<GeoCoordinates> getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationServiceDisabledException();
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw const LocationPermissionDeniedException();
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationPermissionPermanentlyDeniedException();
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        timeLimit: const Duration(seconds: 8),
      );
      return GeoCoordinates(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } catch (e) {
      debugPrint('[GeoLocationService] GPS hardware timeout, using campus reference fallback: $e');
      return const GeoCoordinates(
        latitude: campusDefaultLat,
        longitude: campusDefaultLng,
      );
    }
  }

  /// Calculates real-time distance in kilometers using the mathematical Haversine formula.
  /// R = 6371.0 km (Earth mean radius)
  @override
  double calculateDistanceKm({
    required double startLatitude,
    required double startLongitude,
    required double endLatitude,
    required double endLongitude,
  }) {
    const double earthRadiusKm = 6371.0;

    final double dLat = _degreesToRadians(endLatitude - startLatitude);
    final double dLon = _degreesToRadians(endLongitude - startLongitude);

    final double lat1 = _degreesToRadians(startLatitude);
    final double lat2 = _degreesToRadians(endLatitude);

    final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.sin(dLon / 2) * math.sin(dLon / 2) * math.cos(lat1) * math.cos(lat2);

    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    final double distance = earthRadiusKm * c;
    // Round to 1 decimal place for clean commuter display
    return double.parse(distance.toStringAsFixed(1));
  }

  double _degreesToRadians(double degrees) {
    return degrees * (math.pi / 180.0);
  }
}

/// Status kesesuaian lokasi ponsel pengguna terhadap titik GPS yang diatur penitip.
enum LocationMatchStatus {
  matched,
  nearby,
  far,
  unavailable,
}

/// Hasil evaluasi jarak real-time antara koordinat ponsel pengguna dan koordinat target.
class LocationProximityResult {
  final LocationMatchStatus status;
  final double? distanceKm;
  final double? targetLatitude;
  final double? targetLongitude;
  final bool usedFallbackPickup;

  const LocationProximityResult({
    required this.status,
    this.distanceKm,
    this.targetLatitude,
    this.targetLongitude,
    this.usedFallbackPickup = false,
  });

  bool get hasDistance => distanceKm != null;
  bool get isMatched => status == LocationMatchStatus.matched;

  String get formattedDistance {
    final km = distanceKm;
    if (km == null) return '-';
    if (km <= 0.05) return '< 50 m';
    if (km < 1.0) return '${(km * 1000).round()} m';
    return '${km.toStringAsFixed(1)} km';
  }
}

/// Memformat pasangan koordinat GPS menjadi teks ringkas 4 desimal.
String formatGeoCoordinates(GeoCoordinates coords) {
  return '${coords.latitude.toStringAsFixed(4)}, ${coords.longitude.toStringAsFixed(4)}';
}

/// Mengevaluasi kesesuaian lokasi ponsel pengguna terhadap titik tujuan (atau titik ambil) penitip.
LocationProximityResult evaluateLocationProximity({
  required IGeoLocationService geoService,
  required GeoCoordinates userLocation,
  double? targetLatitude,
  double? targetLongitude,
  double? fallbackLatitude,
  double? fallbackLongitude,
  double matchedThresholdKm = 0.2,
  double nearbyThresholdKm = 0.8,
}) {
  final hasPrimary = targetLatitude != null && targetLongitude != null;
  final hasFallback = fallbackLatitude != null && fallbackLongitude != null;

  if (!hasPrimary && !hasFallback) {
    return const LocationProximityResult(status: LocationMatchStatus.unavailable);
  }

  final resolvedLat = hasPrimary ? targetLatitude : fallbackLatitude!;
  final resolvedLng = hasPrimary ? targetLongitude : fallbackLongitude!;

  final km = geoService.calculateDistanceKm(
    startLatitude: userLocation.latitude,
    startLongitude: userLocation.longitude,
    endLatitude: resolvedLat,
    endLongitude: resolvedLng,
  );

  final LocationMatchStatus status;
  if (km <= matchedThresholdKm) {
    status = LocationMatchStatus.matched;
  } else if (km <= nearbyThresholdKm) {
    status = LocationMatchStatus.nearby;
  } else {
    status = LocationMatchStatus.far;
  }

  return LocationProximityResult(
    status: status,
    distanceKm: km,
    targetLatitude: resolvedLat,
    targetLongitude: resolvedLng,
    usedFallbackPickup: !hasPrimary && hasFallback,
  );
}
