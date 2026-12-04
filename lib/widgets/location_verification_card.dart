import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../models/errand_model.dart';
import '../services/geo_location_service.dart';

/// Kartu status & aksi verifikasi lokasi ponsel terhadap titik ambil/antar penitip.
class LocationVerificationCard extends StatelessWidget {
  final ErrandModel errand;
  final IGeoLocationService geoService;
  final GeoCoordinates? userLocation;
  final bool isChecking;
  final String? errorMessage;
  final VoidCallback onVerifyPressed;
  final bool compact;

  const LocationVerificationCard({
    super.key,
    required this.errand,
    required this.geoService,
    required this.userLocation,
    required this.isChecking,
    required this.errorMessage,
    required this.onVerifyPressed,
    this.compact = false,
  });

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
    final Color borderColor;
    final Color accentColor;
    final IconData statusIcon;
    final String statusTitle;

    if (errorMessage != null) {
      bgColor = const Color(0xFFFEF2F2);
      borderColor = const Color(0xFFFECACA);
      accentColor = const Color(0xFFDC2626);
      statusIcon = PhosphorIconsBold.warningCircle;
      statusTitle = 'Akses lokasi ponsel diperlukan';
    } else if (dropoffResult == null) {
      bgColor = const Color(0xFFF8FAFC);
      borderColor = const Color(0xFFE2E8F0);
      accentColor = const Color(0xFF047857);
      statusIcon = PhosphorIconsBold.crosshair;
      statusTitle = 'Verifikasi Lokasi Ponsel';
    } else {
      switch (dropoffResult.status) {
        case LocationMatchStatus.matched:
          bgColor = const Color(0xFFECFDF5);
          borderColor = const Color(0xFFA7F3D0);
          accentColor = const Color(0xFF059669);
          statusIcon = PhosphorIconsFill.sealCheck;
          statusTitle = dropoffResult.usedFallbackPickup
              ? 'Sesuai titik ambil penitip (${dropoffResult.formattedDistance})'
              : 'Sesuai lokasi tujuan penitip (${dropoffResult.formattedDistance})';
        case LocationMatchStatus.nearby:
          bgColor = const Color(0xFFEFF6FF);
          borderColor = const Color(0xFFBFDBFE);
          accentColor = const Color(0xFF1D4ED8);
          statusIcon = PhosphorIconsBold.navigationArrow;
          statusTitle = dropoffResult.usedFallbackPickup
              ? 'Dekat titik ambil (${dropoffResult.formattedDistance})'
              : 'Mendekati tujuan antar (${dropoffResult.formattedDistance})';
        case LocationMatchStatus.far:
          bgColor = const Color(0xFFFFFBEB);
          borderColor = const Color(0xFFFDE68A);
          accentColor = const Color(0xFFB45309);
          statusIcon = PhosphorIconsBold.mapPin;
          statusTitle = dropoffResult.usedFallbackPickup
              ? 'Jarak ${dropoffResult.formattedDistance} dari titik ambil'
              : 'Berjarak ${dropoffResult.formattedDistance} dari tujuan penitip';
        case LocationMatchStatus.unavailable:
          bgColor = const Color(0xFFF8FAFC);
          borderColor = const Color(0xFFE2E8F0);
          accentColor = const Color(0xFF475569);
          statusIcon = PhosphorIconsBold.info;
          statusTitle = 'Koordinat ponsel aktif (penitip belum sematkan pin)';
      }
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 12 : 14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(statusIcon, size: 17, color: accentColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  statusTitle,
                  style: TextStyle(
                    fontSize: compact ? 12 : 12.5,
                    fontWeight: FontWeight.w700,
                    color: accentColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (errorMessage != null)
            Text(
              errorMessage!,
              style: const TextStyle(
                fontSize: 11.5,
                color: Color(0xFFB91C1C),
              ),
            )
          else if (userLoc != null) ...[
            Text(
              'Posisi ponsel Anda: ${formatGeoCoordinates(userLoc)}',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
            if (pickupResult != null && pickupResult.hasDistance)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  'Jarak ke titik ambil: ${pickupResult.formattedDistance}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF475569),
                  ),
                ),
              ),
            if (dropoffResult != null &&
                dropoffResult.hasDistance &&
                !dropoffResult.usedFallbackPickup)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  'Jarak ke titik antar: ${dropoffResult.formattedDistance}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF475569),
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
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.35,
                color: Color(0xFF475569),
              ),
            ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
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
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: accentColor,
                side: BorderSide(color: accentColor.withValues(alpha: 0.45)),
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
