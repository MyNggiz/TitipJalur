import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../controllers/errand_feed_notifier.dart';
import '../models/errand_model.dart';
import '../repositories/errand_repository.dart';
import '../services/geo_location_service.dart';
import '../services/mock_data_service.dart';
import '../theme/app_design_tokens.dart';
import '../widgets/location_map_picker.dart';
import '../widgets/location_verification_card.dart';
import '../widgets/primary_button.dart';
import '../widgets/responsive_container.dart';

class DetailScreen extends ConsumerStatefulWidget {
  final ErrandModel? errand;

  const DetailScreen({super.key, this.errand});

  @override
  ConsumerState<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends ConsumerState<DetailScreen> {
  late ErrandModel _currentErrand;
  bool _isAccepting = false;
  GeoCoordinates? _userLocation;
  bool _isCheckingLocation = false;
  String? _locationError;

  @override
  void initState() {
    super.initState();
    _currentErrand = widget.errand ?? MockDataService.getInitialErrands().first;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tryAutoCheckLocation();
    });
  }

  IGeoLocationService _resolveGeoService() {
    try {
      return ProviderScope.containerOf(context, listen: false)
          .read(geoLocationServiceProvider);
    } catch (_) {
      return GeoLocationService();
    }
  }

  Future<void> _tryAutoCheckLocation() async {
    try {
      final geo = _resolveGeoService();
      if (await geo.isLocationServiceReady() && mounted) {
        await _verifyPhoneLocation();
      }
    } catch (_) {
      // Ignore silent auto-check errors in environments without GPS permission.
    }
  }

  Future<void> _verifyPhoneLocation() async {
    if (_isCheckingLocation) return;
    setState(() {
      _isCheckingLocation = true;
      _locationError = null;
    });
    try {
      final coords = await _resolveGeoService().getCurrentLocation();
      if (!mounted) return;
      setState(() {
        _userLocation = coords;
        _isCheckingLocation = false;
        _locationError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isCheckingLocation = false;
        _locationError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _openLocationMapPicker() async {
    final errand = _currentErrand;
    final picked = await showLocationMapPicker(
      context,
      title: 'Posisi Anda & Rute Titipan',
      initialCoordinates: LocationVerificationCard.resolveInitialMapCenter(
        errand,
        _userLocation,
      ),
      previewMarkers: LocationVerificationCard.buildRoutePreviewMarkers(errand),
      confirmLabel: 'Gunakan Posisi Ini',
      geoService: _resolveGeoService(),
    );

    if (picked == null || !mounted) return;
    setState(() {
      _userLocation = picked;
      _locationError = null;
    });
  }

  Future<void> _handleAcceptErrand() async {
    setState(() => _isAccepting = true);
    try {
      await ref
          .read(errandFeedNotifierProvider.notifier)
          .acceptErrand(_currentErrand.id);

      setState(() {
        _currentErrand = _currentErrand.copyWith(status: OrderStatus.accepted);
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(PhosphorIconsBold.checkCircle, color: Colors.white, size: 20),
              const SizedBox(width: AppDesignTokens.spaceSm),
              Expanded(
                child: Text(
                  'Berhasil! Anda bersedia membantu mengantarkan "${_currentErrand.item}".',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          backgroundColor: AppDesignTokens.primaryEmerald,
          behavior: SnackBarBehavior.floating,
          shape: const RoundedRectangleBorder(
            borderRadius: AppDesignTokens.borderRadiusSm,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil titipan: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => _isAccepting = false);
    }
  }

  Widget _buildTimelineStep({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isCompleted,
    required bool isActive,
    required bool isLast,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Indicator column with line
          Column(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? AppDesignTokens.primaryEmerald
                      : (isActive
                          ? AppDesignTokens.emeraldSoftBg
                          : AppDesignTokens.surfaceMuted),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isCompleted ? PhosphorIconsBold.check : icon,
                  size: 17,
                  color: isCompleted
                      ? Colors.white
                      : (isActive
                          ? AppDesignTokens.primaryEmerald
                          : AppDesignTokens.inkSubtle),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(
                      vertical: AppDesignTokens.spaceXs,
                    ),
                    color: isCompleted
                        ? AppDesignTokens.primaryEmerald
                        : AppDesignTokens.hairlineBorder,
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppDesignTokens.spaceMd),

          // Content
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: isLast ? 0 : AppDesignTokens.sectionSpacing,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppDesignTokens.body(
                      fontWeight: isActive || isCompleted
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isActive || isCompleted
                          ? AppDesignTokens.inkStrong
                          : AppDesignTokens.inkSubtle,
                    ),
                  ),
                  const SizedBox(height: AppDesignTokens.spaceXs),
                  Text(
                    subtitle,
                    style: AppDesignTokens.sm(color: AppDesignTokens.inkMuted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final errand = _currentErrand;
    final categorySpec = ErrandCategorySpec.resolve(errand.category);
    final status = errand.status;

    final isStep1Done = status == OrderStatus.accepted || status == OrderStatus.completed;
    final isStep2Active = status == OrderStatus.accepted;
    final isStep2Done = status == OrderStatus.completed;
    final isStep3Active = status == OrderStatus.completed;

    return Scaffold(
      backgroundColor: AppDesignTokens.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppDesignTokens.surfaceWhite,
        foregroundColor: AppDesignTokens.inkPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: AppDesignTokens.hairlineBorder,
          ),
        ),
        title: Text(
          'Detail Permintaan Titipan',
          style: AppDesignTokens.subhead(
            color: AppDesignTokens.inkStrong,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Lihat Peta Lokasi',
            onPressed: _openLocationMapPicker,
            icon: const Icon(
              PhosphorIconsBold.mapTrifold,
              color: AppDesignTokens.secondaryTeal,
              size: 20,
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: AppDesignTokens.pageMargin),
            padding: const EdgeInsets.symmetric(
              horizontal: AppDesignTokens.spaceMd,
              vertical: AppDesignTokens.spaceXs,
            ),
            decoration: BoxDecoration(
              color: status.backgroundColor,
              borderRadius: AppDesignTokens.borderRadiusPill,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: status.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppDesignTokens.spaceSm),
                Text(
                  status.label,
                  style: AppDesignTokens.sm(
                    color: status.color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContainer.scrollable(
          padding: AppDesignTokens.pageInsets,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Main Item Summary Card
              Container(
                padding: AppDesignTokens.cardInsets,
                decoration: BoxDecoration(
                  color: AppDesignTokens.surfaceWhite,
                  borderRadius: AppDesignTokens.borderRadiusMd,
                  border: AppDesignTokens.flatHairline(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppDesignTokens.spaceMd),
                          decoration: BoxDecoration(
                            color: categorySpec.backgroundColor,
                            borderRadius: AppDesignTokens.borderRadiusMd,
                          ),
                          child: Icon(
                            categorySpec.icon,
                            size: 28,
                            color: categorySpec.foregroundColor,
                          ),
                        ),
                        const SizedBox(width: AppDesignTokens.spaceMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                errand.item,
                                style: AppDesignTokens.title(
                                  color: AppDesignTokens.inkStrong,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: AppDesignTokens.spaceSm),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppDesignTokens.spaceSm,
                                      vertical: AppDesignTokens.spaceXs,
                                    ),
                                    decoration: BoxDecoration(
                                      color: categorySpec.backgroundColor,
                                      borderRadius:
                                          AppDesignTokens.borderRadiusPill,
                                    ),
                                    child: Text(
                                      errand.category,
                                      style: AppDesignTokens.xs(
                                        color: categorySpec.foregroundColor,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppDesignTokens.spaceSm),
                                  const Icon(
                                    PhosphorIconsBold.navigationArrow,
                                    size: 13.5,
                                    color: AppDesignTokens.inkMuted,
                                  ),
                                  const SizedBox(width: AppDesignTokens.spaceXs),
                                  Expanded(
                                    child: Text(
                                      '${errand.distanceKm} km dari posisi rute',
                                      overflow: TextOverflow.ellipsis,
                                      style: AppDesignTokens.sm(
                                        color: AppDesignTokens.inkMuted,
                                        tabular: true,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(
                      height: AppDesignTokens.space3xl,
                      thickness: 1,
                      color: AppDesignTokens.hairlineSubtle,
                    ),

                    // Tip Highlight Banner
                    Container(
                      padding: AppDesignTokens.cardCompactInsets,
                      decoration: const BoxDecoration(
                        color: AppDesignTokens.emeraldSoftBg,
                        borderRadius: AppDesignTokens.borderRadiusSm,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                const Icon(
                                  PhosphorIconsBold.coins,
                                  color: AppDesignTokens.primaryEmerald,
                                  size: 19,
                                ),
                                const SizedBox(width: AppDesignTokens.spaceSm),
                                Flexible(
                                  child: Text(
                                    'Tip Imbalan Komuter',
                                    overflow: TextOverflow.ellipsis,
                                    style: AppDesignTokens.sm(
                                      color: AppDesignTokens.emeraldDark,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            errand.formattedTip,
                            style: AppDesignTokens.title(
                              color: AppDesignTokens.primaryEmerald,
                              fontWeight: FontWeight.w800,
                              tabular: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDesignTokens.cardPadding),

              // Route Details Card (Pickup & Dropoff)
              Container(
                padding: AppDesignTokens.cardInsets,
                decoration: BoxDecoration(
                  color: AppDesignTokens.surfaceWhite,
                  borderRadius: AppDesignTokens.borderRadiusMd,
                  border: AppDesignTokens.flatHairline(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rute Pengantaran Kampus',
                      style: AppDesignTokens.subhead(
                        color: AppDesignTokens.inkPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppDesignTokens.cardPadding),

                    // Pickup Point
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppDesignTokens.spaceSm),
                          decoration: BoxDecoration(
                            color: AppDesignTokens.primaryEmerald
                                .withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            PhosphorIconsBold.storefront,
                            color: AppDesignTokens.primaryEmerald,
                            size: 17,
                          ),
                        ),
                        const SizedBox(width: AppDesignTokens.spaceMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Titik Pengambilan (Pickup)',
                                style: AppDesignTokens.xs(
                                  color: AppDesignTokens.inkMuted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: AppDesignTokens.spaceXs),
                              Text(
                                errand.pickup,
                                style: AppDesignTokens.body(
                                  color: AppDesignTokens.inkStrong,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (errand.formattedPickupCoordinates != null) ...[
                                const SizedBox(height: AppDesignTokens.spaceSm),
                                _CoordinateBadge(
                                  label:
                                      'Pin GPS Ambil: ${errand.formattedPickupCoordinates}',
                                  color: AppDesignTokens.successText,
                                  bgColor: AppDesignTokens.emeraldSoftBg,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(
                        left: AppDesignTokens.cardPadding,
                      ),
                      child: Container(
                        width: 2,
                        height: AppDesignTokens.sectionSpacingLg,
                        color: AppDesignTokens.hairlineBorder,
                      ),
                    ),

                    // Dropoff Point
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppDesignTokens.spaceSm),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444)
                                .withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            PhosphorIconsBold.mapPin,
                            color: Color(0xFFEF4444),
                            size: 17,
                          ),
                        ),
                        const SizedBox(width: AppDesignTokens.spaceMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Titik Pengantaran (Dropoff)',
                                style: AppDesignTokens.xs(
                                  color: AppDesignTokens.inkMuted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: AppDesignTokens.spaceXs),
                              Text(
                                errand.dropoff,
                                style: AppDesignTokens.body(
                                  color: AppDesignTokens.inkStrong,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (errand.formattedDropoffCoordinates != null) ...[
                                const SizedBox(height: AppDesignTokens.spaceSm),
                                _CoordinateBadge(
                                  label:
                                      'Pin GPS Antar: ${errand.formattedDropoffCoordinates}',
                                  color: AppDesignTokens.dangerText,
                                  bgColor: AppDesignTokens.dangerBg,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDesignTokens.cardPadding),
                    LocationVerificationCard(
                      errand: errand,
                      geoService: _resolveGeoService(),
                      userLocation: _userLocation,
                      isChecking: _isCheckingLocation,
                      errorMessage: _locationError,
                      onVerifyPressed: _verifyPhoneLocation,
                      onOpenMapPressed: _openLocationMapPicker,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDesignTokens.cardPadding),

              // Requester Card
              Container(
                padding: AppDesignTokens.cardInsets,
                decoration: BoxDecoration(
                  color: AppDesignTokens.surfaceWhite,
                  borderRadius: AppDesignTokens.borderRadiusMd,
                  border: AppDesignTokens.flatHairline(),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor:
                          AppDesignTokens.primaryEmerald.withValues(alpha: 0.12),
                      child: Text(
                        errand.requester.isNotEmpty
                            ? errand.requester[0].toUpperCase()
                            : 'M',
                        style: AppDesignTokens.subhead(
                          color: AppDesignTokens.primaryEmerald,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppDesignTokens.spaceMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pemesan Titipan',
                            style: AppDesignTokens.xs(
                              color: AppDesignTokens.inkMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            errand.requester,
                            style: AppDesignTokens.subhead(
                              color: AppDesignTokens.inkStrong,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Mahasiswa Terverifikasi Kampus',
                            style: AppDesignTokens.xs(
                              color: AppDesignTokens.primaryEmerald,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDesignTokens.cardPadding),

              // Timeline Stepper Card (Terbuka -> Diambil -> Selesai)
              Container(
                padding: AppDesignTokens.cardInsets,
                decoration: BoxDecoration(
                  color: AppDesignTokens.surfaceWhite,
                  borderRadius: AppDesignTokens.borderRadiusMd,
                  border: AppDesignTokens.flatHairline(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          PhosphorIconsBold.path,
                          size: 19,
                          color: AppDesignTokens.primaryEmerald,
                        ),
                        const SizedBox(width: AppDesignTokens.spaceSm),
                        Expanded(
                          child: Text(
                            'Status Progres Titipan',
                            overflow: TextOverflow.ellipsis,
                            style: AppDesignTokens.subhead(
                              color: AppDesignTokens.inkPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDesignTokens.sectionSpacing),
                    _buildTimelineStep(
                      title: '1. Terbuka (Open)',
                      subtitle: 'Menunggu komuter searah yang bersedia membantu.',
                      icon: PhosphorIconsBold.lockOpen,
                      isCompleted: isStep1Done,
                      isActive: status == OrderStatus.open,
                      isLast: false,
                    ),
                    _buildTimelineStep(
                      title: '2. Diambil Komuter (Accepted)',
                      subtitle:
                          'Komuter sedang menuju lokasi pickup dan mengambil barang.',
                      icon: PhosphorIconsBold.moped,
                      isCompleted: isStep2Done,
                      isActive: isStep2Active,
                      isLast: false,
                    ),
                    _buildTimelineStep(
                      title: '3. Titipan Selesai (Completed)',
                      subtitle: 'Barang berhasil diantarkan ke tujuan dropoff.',
                      icon: PhosphorIconsBold.sealCheck,
                      isCompleted: false,
                      isActive: isStep3Active,
                      isLast: true,
                    ),
                  ],
                ),
              ),
              if (errand.proofOfDeliveryPath != null) ...[
                const SizedBox(height: AppDesignTokens.cardPadding),
                Container(
                  padding: AppDesignTokens.cardInsets,
                  decoration: BoxDecoration(
                    color: AppDesignTokens.emeraldSoftBg,
                    borderRadius: AppDesignTokens.borderRadiusMd,
                    border: Border.all(color: AppDesignTokens.primaryEmerald),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppDesignTokens.spaceMd),
                        decoration: BoxDecoration(
                          color: AppDesignTokens.primaryEmerald
                              .withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          PhosphorIconsBold.camera,
                          color: AppDesignTokens.primaryEmerald,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: AppDesignTokens.spaceMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Bukti Serah Terima (Proof of Delivery)',
                              style: AppDesignTokens.sm(
                                color: AppDesignTokens.emeraldDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: AppDesignTokens.spaceXs),
                            Text(
                              'Foto bukti: ${errand.proofOfDeliveryPath!.split(RegExp(r"[/\\]")).last}',
                              style: AppDesignTokens.xs(
                                color: AppDesignTokens.successText,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: AppDesignTokens.spaceXs),
                            Text(
                              'Status: Terverifikasi oleh Kamera Perangkat',
                              style: AppDesignTokens.xs(
                                color: AppDesignTokens.primaryEmerald,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppDesignTokens.sectionSpacingLg),
              // Action Button
              PrimaryButton(
                label: status == OrderStatus.open
                    ? 'Bantu Teman (Ambil Titipan Ini)'
                    : (status == OrderStatus.accepted
                        ? 'Titipan Sedang Berjalan (Anda Ambil)'
                        : 'Titipan Ini Sudah Selesai'),
                icon: status == OrderStatus.open
                    ? PhosphorIconsBold.handshake
                    : (status == OrderStatus.accepted
                        ? PhosphorIconsBold.checkCircle
                        : PhosphorIconsBold.sealCheck),
                borderRadius: AppDesignTokens.radiusPill,
                isLoading: _isAccepting,
                color: status == OrderStatus.open
                    ? AppDesignTokens.primaryEmerald
                    : AppDesignTokens.inkMuted,
                onPressed:
                    status == OrderStatus.open ? _handleAcceptErrand : null,
              ),
              const SizedBox(height: AppDesignTokens.sectionSpacingLg),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoordinateBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color bgColor;

  const _CoordinateBadge({
    required this.label,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDesignTokens.spaceSm,
        vertical: AppDesignTokens.spaceXs,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppDesignTokens.borderRadiusPill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(PhosphorIconsBold.mapPinLine, size: 12, color: color),
          const SizedBox(width: AppDesignTokens.spaceXs),
          Flexible(
            child: Text(
              label,
              style: AppDesignTokens.xs(
                color: color,
                fontWeight: FontWeight.w600,
                tabular: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
