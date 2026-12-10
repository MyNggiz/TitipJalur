import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../models/errand_model.dart';
import '../services/geo_location_service.dart';
import '../theme/app_design_tokens.dart';
import 'location_map_picker.dart';

/// Kartu status & aksi verifikasi lokasi ponsel terhadap titik ambil/antar penitip.
class LocationVerificationCard extends StatelessWidget {
  final ErrandModel errand;
  final IGeoLocationService geoService;
  final GeoCoordinates? userLocation;
  final bool isChecking;
  final String? errorMessage;
  final VoidCallback onVerifyPressed;
  final VoidCallback? onOpenMapPressed;
  final bool compact;

  const LocationVerificationCard({
    super.key,
    required this.errand,
    required this.geoService,
    required this.userLocation,
    required this.isChecking,
    required this.errorMessage,
    required this.onVerifyPressed,
    this.onOpenMapPressed,
    this.compact = false,
  });

  /// Builds emerald (pickup) and crimson (dropoff) preview markers for [errand].
  static List<MapPreviewMarker> buildRoutePreviewMarkers(ErrandModel errand) {
    final markers = <MapPreviewMarker>[];
    if (errand.hasPickupCoordinates) {
      markers.add(
        MapPreviewMarker(
          label: 'Ambil: ${errand.pickup}',
          coordinates: GeoCoordinates(
            latitude: errand.latitude!,
            longitude: errand.longitude!,
          ),
          color: AppDesignTokens.primaryEmerald,
          icon: PhosphorIconsFill.storefront,
        ),
      );
    }
    if (errand.hasDropoffCoordinates) {
      markers.add(
        MapPreviewMarker(
          label: 'Antar: ${errand.dropoff}',
          coordinates: GeoCoordinates(
            latitude: errand.dropoffLatitude!,
            longitude: errand.dropoffLongitude!,
          ),
          color: AppDesignTokens.dangerText,
          icon: PhosphorIconsFill.mapPin,
        ),
      );
    }
    return markers;
  }

  /// Resolves the initial map center from [userLocation], dropoff, pickup, or campus default.
  static GeoCoordinates resolveInitialMapCenter(
    ErrandModel errand,
    GeoCoordinates? userLocation,
  ) {
    if (userLocation != null) return userLocation;
    if (errand.hasDropoffCoordinates) {
      return GeoCoordinates(
        latitude: errand.dropoffLatitude!,
        longitude: errand.dropoffLongitude!,
      );
    }
    if (errand.hasPickupCoordinates) {
      return GeoCoordinates(
        latitude: errand.latitude!,
        longitude: errand.longitude!,
      );
    }
    return const GeoCoordinates(
      latitude: GeoLocationService.campusDefaultLat,
      longitude: GeoLocationService.campusDefaultLng,
    );
  }

  @override
  Widget build(BuildContext context) {
    final userLoc = userLocation;
    final LocationProximityResult? dropoffResult = userLoc != null
        ? evaluateLocationProximity(
            geoService: geoService,
            userLocation: userLoc,
            targetLatitude: errand.dropoffLatitude,
            targetLongitude: errand.dropoffLongitude,
            fallbackLatitude: errand.latitude,
            fallbackLongitude: errand.longitude,
          )
        : null;

    final LocationProximityResult? pickupResult =
        (userLoc != null && errand.hasPickupCoordinates)
            ? evaluateLocationProximity(
                geoService: geoService,
                userLocation: userLoc,
                targetLatitude: errand.latitude,
                targetLongitude: errand.longitude,
              )
            : null;

    final Color bgColor;
    final Color accentColor;
    final IconData statusIcon;
    final String statusTitle;

    if (errorMessage != null) {
      bgColor = AppDesignTokens.dangerBg;
      accentColor = AppDesignTokens.dangerText;
      statusIcon = PhosphorIconsBold.warningCircle;
      statusTitle = 'Akses lokasi ponsel diperlukan';
    } else if (dropoffResult == null) {
      bgColor = AppDesignTokens.secondarySoft;
      accentColor = AppDesignTokens.secondaryTeal;
      statusIcon = PhosphorIconsBold.crosshair;
      statusTitle = 'Verifikasi Lokasi Ponsel';
    } else {
      switch (dropoffResult.status) {
        case LocationMatchStatus.matched:
          bgColor = AppDesignTokens.emeraldSoftBg;
          accentColor = AppDesignTokens.primaryEmerald;
          statusIcon = PhosphorIconsFill.sealCheck;
          statusTitle = dropoffResult.usedFallbackPickup
              ? 'Sesuai titik ambil penitip (${dropoffResult.formattedDistance})'
              : 'Sesuai lokasi tujuan penitip (${dropoffResult.formattedDistance})';
        case LocationMatchStatus.nearby:
          bgColor = const Color(0xFFEFF6FF);
          accentColor = const Color(0xFF1D4ED8);
          statusIcon = PhosphorIconsBold.navigationArrow;
          statusTitle = dropoffResult.usedFallbackPickup
              ? 'Dekat titik ambil (${dropoffResult.formattedDistance})'
              : 'Mendekati tujuan antar (${dropoffResult.formattedDistance})';
        case LocationMatchStatus.far:
          bgColor = AppDesignTokens.warningBg;
          accentColor = AppDesignTokens.warningText;
          statusIcon = PhosphorIconsBold.mapPin;
          statusTitle = dropoffResult.usedFallbackPickup
              ? 'Jarak ${dropoffResult.formattedDistance} dari titik ambil'
              : 'Berjarak ${dropoffResult.formattedDistance} dari tujuan penitip';
        case LocationMatchStatus.unavailable:
          bgColor = AppDesignTokens.surfaceSubtle;
          accentColor = AppDesignTokens.inkTertiary;
          statusIcon = PhosphorIconsBold.info;
          statusTitle = 'Koordinat ponsel aktif (penitip belum sematkan pin)';
      }
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
        compact ? AppDesignTokens.spaceMd : AppDesignTokens.cardPadding,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: compact
            ? AppDesignTokens.borderRadiusDefault
            : AppDesignTokens.borderRadiusMd,
        border: Border.all(color: accentColor.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(statusIcon, size: 17, color: accentColor),
              const SizedBox(width: AppDesignTokens.spaceSm),
              Expanded(
                child: Text(
                  statusTitle,
                  style: AppDesignTokens.sm(
                    color: accentColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDesignTokens.spaceXs),
          if (errorMessage != null)
            Text(
              errorMessage!,
              style: AppDesignTokens.xs(color: AppDesignTokens.dangerText),
            )
          else if (userLoc != null) ...[
            Text(
              'Posisi ponsel Anda: ${formatGeoCoordinates(userLoc)}',
              style: AppDesignTokens.sm(
                color: AppDesignTokens.inkPrimary,
                fontWeight: FontWeight.w600,
                tabular: true,
              ),
            ),
            if (pickupResult != null && pickupResult.hasDistance)
              Padding(
                padding: const EdgeInsets.only(top: AppDesignTokens.spaceXs),
                child: Text(
                  'Jarak ke titik ambil: ${pickupResult.formattedDistance}',
                  style: AppDesignTokens.xs(
                    color: AppDesignTokens.inkTertiary,
                    tabular: true,
                  ),
                ),
              ),
            if (dropoffResult != null &&
                dropoffResult.hasDistance &&
                !dropoffResult.usedFallbackPickup)
              Padding(
                padding: const EdgeInsets.only(top: AppDesignTokens.spaceXs),
                child: Text(
                  'Jarak ke titik antar: ${dropoffResult.formattedDistance}',
                  style: AppDesignTokens.xs(
                    color: AppDesignTokens.inkTertiary,
                    tabular: true,
                  ),
                ),
              ),
          ] else
            Text(
              errand.hasDropoffCoordinates
                  ? 'Penitip membagikan pin tujuan antar. Cek GPS ponsel untuk memastikan posisi sesuai.'
                  : (errand.hasPickupCoordinates
                      ? 'Penitip membagikan pin pengambilan. Cek GPS ponsel untuk mengukur jarak ke lokasi.'
                      : 'Aktifkan GPS ponsel untuk mencocokkan posisi Anda dengan rute titipan.'),
              style: AppDesignTokens.xs(
                color: AppDesignTokens.inkTertiary,
              ),
            ),
          const SizedBox(height: AppDesignTokens.spaceMd),
          _buildActionButtons(context, accentColor, userLoc),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    Color accentColor,
    GeoCoordinates? userLoc,
  ) {
    final verifyButton = ElevatedButton.icon(
      onPressed: isChecking ? null : onVerifyPressed,
      icon: isChecking
          ? const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(PhosphorIconsBold.crosshair, size: 15),
      label: Text(
        isChecking
            ? 'Mengakses Lokasi Ponsel...'
            : (userLoc != null
                ? 'Perbarui Cek Lokasi Ponsel'
                : 'Cek Lokasi Ponsel Sekarang'),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontFamily: AppDesignTokens.fontFamily,
          fontSize: AppDesignTokens.fontSizeSm,
          fontWeight: FontWeight.w700,
        ),
      ),
      style: ElevatedButton.styleFrom(
        foregroundColor: accentColor,
        backgroundColor: AppDesignTokens.surfaceWhite,
        elevation: 0,
        shadowColor: Colors.transparent,
        side: BorderSide(color: accentColor.withValues(alpha: 0.5)),
        shape: const RoundedRectangleBorder(
          borderRadius: AppDesignTokens.borderRadiusPill,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDesignTokens.spaceMd,
          vertical: AppDesignTokens.spaceSm,
        ),
      ),
    );

    final openMapCallback = onOpenMapPressed;
    if (openMapCallback == null) {
      return SizedBox(width: double.infinity, child: verifyButton);
    }

    final mapButton = ElevatedButton.icon(
      key: const Key('location_card_open_map_button'),
      onPressed: isChecking ? null : openMapCallback,
      icon: const Icon(PhosphorIconsBold.mapTrifold, size: 15),
      label: const Text(
        'Lihat / Geser di Peta',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: AppDesignTokens.fontFamily,
          fontSize: AppDesignTokens.fontSizeSm,
          fontWeight: FontWeight.w700,
        ),
      ),
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: AppDesignTokens.secondaryTeal,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: AppDesignTokens.borderRadiusPill,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDesignTokens.spaceMd,
          vertical: AppDesignTokens.spaceSm,
        ),
      ),
    );

    final useHorizontalRow =
        !compact && MediaQuery.sizeOf(context).width >= 560;
    if (useHorizontalRow) {
      return Row(
        children: [
          Expanded(child: verifyButton),
          const SizedBox(width: AppDesignTokens.spaceSm),
          Expanded(child: mapButton),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        verifyButton,
        const SizedBox(height: AppDesignTokens.spaceSm),
        mapButton,
      ],
    );
  }
}
