import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../controllers/errand_feed_notifier.dart';
import '../models/errand_model.dart';
import '../repositories/errand_repository.dart';
import '../routes/app_routes.dart';
import '../services/geo_location_service.dart';
import '../theme/app_design_tokens.dart';
import '../widgets/errand_card.dart';
import '../widgets/location_map_picker.dart';
import '../widgets/motion_graphics.dart';
import '../widgets/primary_button.dart';
import '../widgets/responsive_container.dart';
import '../widgets/state_view.dart';
import 'create_errand_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  final bool isEmbedded;
  const DashboardScreen({super.key, this.isEmbedded = false});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  double _radiusKm = 3.0;
  String _selectedCategory = 'Semua';
  GeoCoordinates? _userLocation;
  bool _isLocating = false;
  String? _locationError;

  static const Color _primaryEmerald = AppDesignTokens.primaryEmerald;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tryAutoDetectLocation();
    });
  }

  Future<void> _tryAutoDetectLocation() async {
    try {
      final geo = ref.read(geoLocationServiceProvider);
      final ready = await geo.isLocationServiceReady();
      if (!ready || !mounted) return;
      await _activatePhoneLocation(showFeedback: false);
    } catch (_) {
      // Ignore silent auto-check errors in environments without GPS plugin/permission.
    }
  }

  Future<void> _activatePhoneLocation({bool showFeedback = true}) async {
    if (_isLocating) return;
    setState(() {
      _isLocating = true;
      _locationError = null;
    });

    try {
      final coords =
          await ref.read(geoLocationServiceProvider).getCurrentLocation();
      if (!mounted) return;
      setState(() {
        _userLocation = coords;
        _isLocating = false;
        _locationError = null;
      });
      if (showFeedback) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Lokasi ponsel aktif (${formatGeoCoordinates(coords)}). Jarak titipan diperbarui.',
            ),
            backgroundColor: _primaryEmerald,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      final cleanError = e.toString().replaceFirst('Exception: ', '');
      setState(() {
        _isLocating = false;
        _locationError = cleanError;
      });
      if (showFeedback) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Akses lokasi ponsel: $cleanError'),
            backgroundColor: AppDesignTokens.warningText,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _openMapLocationPicker() async {
    final geo = ref.read(geoLocationServiceProvider);
    GeoCoordinates initialCoords = _userLocation ??
        const GeoCoordinates(
          latitude: GeoLocationService.campusDefaultLat,
          longitude: GeoLocationService.campusDefaultLng,
        );

    if (_userLocation == null) {
      try {
        if (await geo.isLocationServiceReady()) {
          initialCoords = await geo.getCurrentLocation();
        }
      } catch (_) {
        // Fall back to Pradita University campus default coordinates.
      }
    }

    if (!mounted) return;

    final errands =
        ref.read(errandFeedNotifierProvider).valueOrNull ?? const <ErrandModel>[];
    final previewMarkers = <MapPreviewMarker>[];
    for (final errand in errands) {
      final double? lat = errand.latitude ?? errand.dropoffLatitude;
      final double? lng = errand.longitude ?? errand.dropoffLongitude;
      if (lat == null || lng == null) continue;
      final spec = ErrandCategorySpec.resolve(errand.category);
      previewMarkers.add(
        MapPreviewMarker(
          label: errand.item,
          coordinates: GeoCoordinates(latitude: lat, longitude: lng),
          color: spec.foregroundColor,
          icon: spec.icon,
        ),
      );
    }

    final picked = await showLocationMapPicker(
      context,
      title: 'Geser Pusat Lokasi & Radius',
      initialCoordinates: initialCoords,
      confirmLabel: 'Terapkan Lokasi Ini',
      radiusKm: _radiusKm,
      previewMarkers: previewMarkers,
      geoService: geo,
    );

    if (!mounted || picked == null) return;
    setState(() {
      _userLocation = picked;
      _locationError = null;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Pusat lokasi peta diterapkan (${formatGeoCoordinates(picked)}). Jarak titipan diperbarui.',
          ),
          backgroundColor: _primaryEmerald,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  ErrandModel _withLiveDistance(
    ErrandModel errand,
    IGeoLocationService geo,
  ) {
    final userLoc = _userLocation;
    if (userLoc == null) return errand;

    final double? targetLat = errand.latitude ?? errand.dropoffLatitude;
    final double? targetLng = errand.longitude ?? errand.dropoffLongitude;
    if (targetLat == null || targetLng == null) return errand;

    final liveKm = geo.calculateDistanceKm(
      startLatitude: userLoc.latitude,
      startLongitude: userLoc.longitude,
      endLatitude: targetLat,
      endLongitude: targetLng,
    );
    return errand.copyWith(distanceKm: liveKm);
  }

  List<String> get _categories => ErrandCategorySpec.filterCategories;

  List<ErrandModel> _filterErrands(
    List<ErrandModel> errands,
    IGeoLocationService geo,
  ) {
    final result = errands
        .map((e) => _withLiveDistance(e, geo))
        .where((errand) {
      final inRadius = errand.distanceKm <= _radiusKm;
      final inCategory =
          ErrandCategorySpec.matchesFilter(errand, _selectedCategory);
      return inRadius && inCategory;
    }).toList();

    if (_userLocation != null) {
      result.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    }
    return result;
  }

  Future<void> _handleAcceptErrand(ErrandModel errand) async {
    try {
      await ref
          .read(errandFeedNotifierProvider.notifier)
          .acceptErrand(errand.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                PhosphorIconsBold.checkCircle,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: AppDesignTokens.spaceSm),
              Expanded(
                child: Text(
                  'Titipan "${errand.item}" berhasil diambil!',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          backgroundColor: _primaryEmerald,
          behavior: SnackBarBehavior.floating,
          shape: const RoundedRectangleBorder(
            borderRadius: AppDesignTokens.borderRadiusSm,
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal mengambil titipan: ${e.toString().replaceFirst('Exception: ', '')}',
          ),
          backgroundColor: AppDesignTokens.dangerText,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _openCreateErrandScreen() {
    Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const CreateErrandScreen()),
    );
  }

  Widget _buildGpsAndRadiusCard(BuildContext context) {
    final String gpsLabel = _userLocation != null
        ? 'GPS Ponsel Aktif'
        : (_locationError ?? 'GPS Kampus Pradita Default');
    final String coordsText = _userLocation != null
        ? formatGeoCoordinates(_userLocation!)
        : '${GeoLocationService.campusDefaultLat.toStringAsFixed(4)}, ${GeoLocationService.campusDefaultLng.toStringAsFixed(4)}';

    return Container(
      padding: const EdgeInsets.all(AppDesignTokens.spaceMd),
      decoration: BoxDecoration(
        color: AppDesignTokens.secondarySoft,
        borderRadius: AppDesignTokens.borderRadiusMd,
        border: Border.all(color: AppDesignTokens.secondaryTeal),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                _userLocation != null
                    ? PhosphorIconsFill.mapPin
                    : PhosphorIconsBold.crosshair,
                size: 16,
                color: AppDesignTokens.secondaryTeal,
              ),
              const SizedBox(width: AppDesignTokens.spaceXs),
              Expanded(
                child: Text(
                  gpsLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppDesignTokens.xs(
                    fontWeight: FontWeight.w700,
                    color: _locationError != null
                        ? AppDesignTokens.warningText
                        : AppDesignTokens.onSecondarySoft,
                  ),
                ),
              ),
              const SizedBox(width: AppDesignTokens.spaceSm),
              Text(
                coordsText,
                style: AppDesignTokens.mono(
                  fontSize: AppDesignTokens.fontSizeSm,
                  fontWeight: FontWeight.w700,
                  color: AppDesignTokens.secondaryTeal,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDesignTokens.spaceSm),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: AppDesignTokens.borderRadiusPill,
                  onTap: _isLocating
                      ? null
                      : () => _activatePhoneLocation(showFeedback: true),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDesignTokens.spaceSm,
                      vertical: AppDesignTokens.spaceSm,
                    ),
                    decoration: BoxDecoration(
                      color: AppDesignTokens.surfaceWhite,
                      borderRadius: AppDesignTokens.borderRadiusPill,
                      border: Border.all(color: AppDesignTokens.secondaryTeal),
                    ),
                    child: Center(
                      child: Text(
                        _isLocating
                            ? 'Mencari...'
                            : (_userLocation != null
                                ? 'Perbarui GPS'
                                : 'Akses Lokasi'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppDesignTokens.xs(
                          fontWeight: FontWeight.w700,
                          color: AppDesignTokens.secondaryTeal,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppDesignTokens.spaceSm),
              Expanded(
                child: Tooltip(
                  message: 'Geser Pusat Lokasi di Peta',
                  child: InkWell(
                    key: const Key('dashboard_map_picker_button'),
                    borderRadius: AppDesignTokens.borderRadiusPill,
                    onTap: _openMapLocationPicker,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDesignTokens.spaceSm,
                        vertical: AppDesignTokens.spaceSm,
                      ),
                      decoration: const BoxDecoration(
                        color: AppDesignTokens.secondaryTeal,
                        borderRadius: AppDesignTokens.borderRadiusPill,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            PhosphorIconsBold.mapTrifold,
                            size: 14,
                            color: Colors.white,
                          ),
                          const SizedBox(width: AppDesignTokens.spaceXs),
                          Flexible(
                            child: Text(
                              'Geser Peta',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppDesignTokens.xs(
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDesignTokens.spaceSm),
          Container(
            padding: const EdgeInsets.only(top: AppDesignTokens.spaceSm),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: AppDesignTokens.secondaryTeal.withValues(alpha: 0.2),
                ),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Radius Pengantaran:',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppDesignTokens.xs(
                          fontWeight: FontWeight.w700,
                          color: AppDesignTokens.onSecondarySoft,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppDesignTokens.spaceSm),
                    Text(
                      '${_radiusKm.toStringAsFixed(1)} km',
                      style: AppDesignTokens.mono(
                        fontSize: AppDesignTokens.fontSizeSm,
                        fontWeight: FontWeight.w700,
                        color: AppDesignTokens.secondaryTeal,
                      ),
                    ),
                  ],
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppDesignTokens.primaryEmerald,
                    inactiveTrackColor: AppDesignTokens.surfaceWhite,
                    thumbColor: AppDesignTokens.primaryEmerald,
                    overlayColor:
                        AppDesignTokens.primaryEmerald.withValues(alpha: 0.14),
                    trackHeight: 4,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 7,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 14,
                    ),
                  ),
                  child: SizedBox(
                    height: AppDesignTokens.controlHeightSm,
                    child: Slider(
                      value: _radiusKm,
                      min: 0.5,
                      max: 5.0,
                      divisions: 9,
                      onChanged: (val) {
                        setState(() => _radiusKm = val);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final feedState = ref.watch(errandFeedNotifierProvider);

    return Scaffold(
      backgroundColor: AppDesignTokens.scaffoldBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // 1. Flat Header & GPS + Radius Panel
            Container(
              color: AppDesignTokens.scaffoldBg,
              padding: const EdgeInsets.fromLTRB(
                AppDesignTokens.pageMargin,
                AppDesignTokens.spaceMd,
                AppDesignTokens.pageMargin,
                AppDesignTokens.spaceSm,
              ),
              child: ResponsiveContainer(
                maxWidth: 960,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        if (!widget.isEmbedded && Navigator.of(context).canPop()) ...[
                          Tooltip(
                            message: 'Kembali',
                            child: InkWell(
                              onTap: () => Navigator.of(context).maybePop(),
                              borderRadius: AppDesignTokens.borderRadiusPill,
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppDesignTokens.surfaceWhite,
                                  shape: BoxShape.circle,
                                  border: AppDesignTokens.flatHairline(),
                                ),
                                child: const Icon(
                                  PhosphorIconsBold.arrowLeft,
                                  size: 18,
                                  color: AppDesignTokens.inkPrimary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppDesignTokens.spaceSm),
                        ],
                        Expanded(
                          child: Text(
                            'Feed Rute Komuter',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppDesignTokens.headline(
                              fontWeight: FontWeight.w700,
                              color: AppDesignTokens.inkPrimary,
                              tabular: false,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppDesignTokens.spaceSm),
                        Tooltip(
                          message: 'Muat Ulang Feed',
                          child: InkWell(
                            onTap: () {
                              ref
                                  .read(errandFeedNotifierProvider.notifier)
                                  .loadErrands();
                            },
                            borderRadius: AppDesignTokens.borderRadiusPill,
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppDesignTokens.surfaceWhite,
                                shape: BoxShape.circle,
                                border: AppDesignTokens.flatHairline(),
                              ),
                              child: const Icon(
                                PhosphorIconsBold.arrowsClockwise,
                                size: 18,
                                color: AppDesignTokens.inkPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDesignTokens.spaceMd),
                    _buildGpsAndRadiusCard(context),
                  ],
                ),
              ),
            ),

            // 2. Category Filter Bar (10 Pills)
            Container(
              color: AppDesignTokens.scaffoldBg,
              padding: const EdgeInsets.only(bottom: AppDesignTokens.spaceSm),
              child: ResponsiveContainer(
                maxWidth: 960,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final chips = _categories.map((cat) {
                      final isSelected = _selectedCategory == cat;
                      final isAll = cat == 'Semua';
                      final spec =
                          isAll ? null : ErrandCategorySpec.resolve(cat);
                      final idleFg =
                          spec?.foregroundColor ?? AppDesignTokens.inkSecondary;

                      return FilterChip(
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        elevation: 0,
                        pressElevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDesignTokens.spaceSm,
                          vertical: AppDesignTokens.spaceXs,
                        ),
                        selected: isSelected,
                        avatar: spec != null
                            ? Icon(
                                spec.icon,
                                size: 14,
                                color: isSelected ? Colors.white : idleFg,
                              )
                            : Icon(
                                PhosphorIconsBold.funnel,
                                size: 13,
                                color: isSelected ? Colors.white : idleFg,
                              ),
                        label: Text(cat),
                        labelStyle: AppDesignTokens.sm(
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : AppDesignTokens.inkPrimary,
                        ),
                        backgroundColor: AppDesignTokens.surfaceWhite,
                        selectedColor: AppDesignTokens.primaryEmerald,
                        checkmarkColor: Colors.white,
                        showCheckmark: false,
                        side: BorderSide(
                          color: isSelected
                              ? AppDesignTokens.primaryEmerald
                              : AppDesignTokens.hairlineBorder,
                        ),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppDesignTokens.borderRadiusPill,
                        ),
                        onSelected: (_) {
                          setState(() => _selectedCategory = cat);
                        },
                      );
                    }).toList();

                    if (constraints.maxWidth >= 680) {
                      return Padding(
                        padding: AppDesignTokens.pageHorizontalInsets,
                        child: Wrap(
                          spacing: AppDesignTokens.spaceSm,
                          runSpacing: AppDesignTokens.spaceSm,
                          children: chips,
                        ),
                      );
                    }

                    return SingleChildScrollView(
                      padding: AppDesignTokens.pageHorizontalInsets,
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (int i = 0; i < chips.length; i++)
                            Padding(
                              padding: EdgeInsets.only(
                                right: i == chips.length - 1
                                    ? 0
                                    : AppDesignTokens.spaceSm,
                              ),
                              child: chips[i],
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),

            // 3. Feed Content
            Expanded(
              child: ResponsiveContainer(
                maxWidth: 960,
                child: feedState.when(
                  loading: () => const LoadingStateView(
                    message: 'Memuat feed titipan komuter...',
                  ),
                  error: (err, _) => ErrorStateView(
                    title: 'Gagal Memuat Titipan',
                    message: err.toString().replaceFirst('Exception: ', ''),
                    onRetry: () =>
                        ref.read(errandFeedNotifierProvider.notifier).retry(),
                  ),
                  data: (errands) {
                    if (errands.isEmpty) {
                      return EmptyStateView(
                        title: 'Belum Ada Titipan Aktif',
                        message:
                            'Saat ini belum ada pesanan titipan di rute Anda. Jadilah yang pertama membuat titipan!',
                        icon: PhosphorIconsRegular.package,
                        action: PrimaryButton(
                          label: 'Buat Titipan Pertama',
                          icon: PhosphorIconsBold.plus,
                          onPressed: _openCreateErrandScreen,
                        ),
                      );
                    }

                    final geo = ref.read(geoLocationServiceProvider);
                    final filtered = _filterErrands(errands, geo);

                    if (filtered.isEmpty) {
                      return EmptyStateView(
                        title: 'Tidak Ada Titipan Ditemukan',
                        message:
                            'Tidak ada titipan pada radius ${_radiusKm.toStringAsFixed(1)} km kategori "$_selectedCategory". Cobalah memperluas radius atau ubah kategori.',
                        icon: PhosphorIconsRegular.magnifyingGlass,
                        action: PrimaryButton(
                          label: 'Reset Filter',
                          height: 48,
                          onPressed: () {
                            setState(() {
                              _radiusKm = 5.0;
                              _selectedCategory = 'Semua';
                            });
                          },
                        ),
                      );
                    }

                    return RefreshIndicator(
                      color: _primaryEmerald,
                      onRefresh: () => ref
                          .read(errandFeedNotifierProvider.notifier)
                          .loadErrands(),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDesignTokens.pageMargin,
                              vertical: AppDesignTokens.spaceXs,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: AppDesignTokens.successText,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(
                                        width: AppDesignTokens.spaceXs,
                                      ),
                                      Flexible(
                                        child: Text(
                                          'Titipan Tersedia (${filtered.length})',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppDesignTokens.subhead(
                                            fontWeight: FontWeight.w700,
                                            color: AppDesignTokens.inkPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppDesignTokens.spaceSm),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppDesignTokens.spaceSm,
                                    vertical: AppDesignTokens.spaceXs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _userLocation != null
                                        ? AppDesignTokens.successBg
                                        : AppDesignTokens.surfaceMuted,
                                    borderRadius:
                                        AppDesignTokens.borderRadiusPill,
                                  ),
                                  child: Text(
                                    _userLocation != null
                                        ? 'GPS Live'
                                        : 'P2P Kampus',
                                    style: AppDesignTokens.xs(
                                      fontWeight: FontWeight.w700,
                                      color: _userLocation != null
                                          ? AppDesignTokens.successText
                                          : AppDesignTokens.inkMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final isWide = constraints.maxWidth >= 680;
                                if (isWide) {
                                  return GridView.builder(
                                    padding: const EdgeInsets.fromLTRB(
                                      AppDesignTokens.pageMargin,
                                      AppDesignTokens.spaceXs,
                                      AppDesignTokens.pageMargin,
                                      AppDesignTokens.spaceDockClearance,
                                    ),
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      mainAxisExtent: 272,
                                      crossAxisSpacing:
                                          AppDesignTokens.cardPadding,
                                      mainAxisSpacing:
                                          AppDesignTokens.cardPadding,
                                    ),
                                    itemCount: filtered.length,
                                    itemBuilder: (context, index) {
                                      final errand = filtered[index];
                                      return KineticPopEntry(
                                        index: index,
                                        child: ErrandCard(
                                          margin: EdgeInsets.zero,
                                          errand: errand,
                                          onTap: () {
                                            Navigator.pushNamed(
                                              context,
                                              AppRoutes.detail,
                                              arguments: errand,
                                            );
                                          },
                                          onAccept:
                                              errand.status == OrderStatus.open
                                                  ? () => _handleAcceptErrand(
                                                        errand,
                                                      )
                                                  : null,
                                        ),
                                      );
                                    },
                                  );
                                }
                                return ListView.builder(
                                  padding: const EdgeInsets.only(
                                    top: AppDesignTokens.spaceXs,
                                    bottom: AppDesignTokens.spaceDockClearance,
                                  ),
                                  itemCount: filtered.length,
                                  itemBuilder: (context, index) {
                                    final errand = filtered[index];
                                    return KineticPopEntry(
                                      index: index,
                                      child: ErrandCard(
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: AppDesignTokens.pageMargin,
                                          vertical: AppDesignTokens.spaceSm,
                                        ),
                                        errand: errand,
                                        onTap: () {
                                          Navigator.pushNamed(
                                            context,
                                            AppRoutes.detail,
                                            arguments: errand,
                                          );
                                        },
                                        onAccept:
                                            errand.status == OrderStatus.open
                                                ? () => _handleAcceptErrand(
                                                      errand,
                                                    )
                                                : null,
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: widget.isEmbedded
          ? null
          : FloatingActionButton.extended(
              heroTag: 'dashboard_create_errand_fab',
              tooltip: 'Buat pesanan titipan baru',
              onPressed: _openCreateErrandScreen,
              backgroundColor: AppDesignTokens.primaryEmerald,
              foregroundColor: Colors.white,
              elevation: 0,
              highlightElevation: 0,
              shape: const RoundedRectangleBorder(
                borderRadius: AppDesignTokens.borderRadiusPill,
              ),
              icon: const Icon(PhosphorIconsBold.plus, size: 18),
              label: Text(
                'Titip Cepat',
                style: AppDesignTokens.body(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
    );
  }
}
