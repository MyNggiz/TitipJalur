import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../controllers/errand_feed_notifier.dart';
import '../models/errand_model.dart';
import '../repositories/errand_repository.dart';
import '../routes/app_routes.dart';
import '../services/geo_location_service.dart';
import '../theme/app_design_tokens.dart';
import '../widgets/bento_motion.dart';
import '../widgets/emerald_stage_header.dart';
import '../widgets/errand_card.dart';
import '../widgets/fade_slide_entry.dart';
import '../widgets/location_map_picker.dart';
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
            backgroundColor: const Color(0xFFB45309),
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
        // Fall back to UNESA campus default coordinates.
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
      radiusKm: _radiusKm,
      previewMarkers: previewMarkers,
      confirmLabel: 'Terapkan Lokasi Ini',
      geoService: geo,
    );

    if (picked == null || !mounted) return;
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
          backgroundColor: const Color(0xFFDC2626),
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

  Widget _buildGpsStatusBar(BuildContext context) {
    final statusIcon = Icon(
      _userLocation != null
          ? PhosphorIconsFill.mapPin
          : PhosphorIconsBold.navigationArrow,
      size: 13,
      color: _userLocation != null
          ? const Color(0xFFA7F3D0)
          : Colors.white.withValues(alpha: 0.8),
    );

    final statusText = Text(
      _userLocation != null
          ? 'GPS Ponsel Aktif (${formatGeoCoordinates(_userLocation!)})'
          : (_locationError ?? 'Akses GPS ponsel untuk jarak real-time'),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppDesignTokens.xs(
        fontWeight: FontWeight.w500,
        color: _locationError != null
            ? const Color(0xFFFDE68A)
            : const Color(0xFFD1FAE5),
      ),
    );

    final mapPickerPill = Tooltip(
      message: 'Geser Pusat Lokasi di Peta',
      child: InkWell(
        key: const Key('dashboard_map_picker_button'),
        borderRadius: AppDesignTokens.borderRadiusPill,
        onTap: _openMapLocationPicker,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: AppDesignTokens.spaceXs,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: AppDesignTokens.borderRadiusPill,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                PhosphorIconsBold.mapTrifold,
                size: 13,
                color: Colors.white,
              ),
              const SizedBox(width: AppDesignTokens.spaceXs),
              Text(
                'Geser Peta',
                style: AppDesignTokens.xs(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final gpsPill = InkWell(
      borderRadius: AppDesignTokens.borderRadiusPill,
      onTap: _isLocating
          ? null
          : () => _activatePhoneLocation(showFeedback: true),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDesignTokens.spaceMd,
          vertical: AppDesignTokens.spaceXs,
        ),
        decoration: BoxDecoration(
          color: _userLocation != null
              ? AppDesignTokens.emeraldDeep
              : Colors.white,
          borderRadius: AppDesignTokens.borderRadiusPill,
        ),
        child: Text(
          _isLocating
              ? 'Mencari...'
              : (_userLocation != null ? 'Perbarui GPS' : 'Akses Lokasi'),
          style: AppDesignTokens.xs(
            fontWeight: FontWeight.w700,
            color: _userLocation != null
                ? Colors.white
                : AppDesignTokens.emeraldDark,
          ),
        ),
      ),
    );

    final isWide = MediaQuery.sizeOf(context).width >= 520;
    if (isWide) {
      return Row(
        children: [
          statusIcon,
          const SizedBox(width: AppDesignTokens.spaceXs),
          Expanded(child: statusText),
          const SizedBox(width: AppDesignTokens.spaceSm),
          mapPickerPill,
          const SizedBox(width: 6),
          gpsPill,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            statusIcon,
            const SizedBox(width: AppDesignTokens.spaceXs),
            Expanded(child: statusText),
          ],
        ),
        const SizedBox(height: AppDesignTokens.spaceSm),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 6,
          runSpacing: 6,
          children: [
            mapPickerPill,
            gpsPill,
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final feedState = ref.watch(errandFeedNotifierProvider);
    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // 1. Standardized Curved Emerald Stage Header (matching Home & Akun)
          EmeraldStageHeader(
            padding: EdgeInsets.fromLTRB(
              AppDesignTokens.pageMargin,
              topInset + AppDesignTokens.spaceMd,
              AppDesignTokens.pageMargin,
              AppDesignTokens.cardPadding,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Stage title bar (no Halo greeting, no AppBar)
                    Row(
                      children: [
                        if (!widget.isEmbedded && Navigator.of(context).canPop())
                          FrostedCircleIcon(
                            icon: PhosphorIconsBold.arrowLeft,
                            tooltip: 'Kembali',
                            size: 36,
                            onPressed: () => Navigator.of(context).maybePop(),
                          )
                        else
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: AppDesignTokens.borderRadiusSm,
                            ),
                            child: const Icon(
                              PhosphorIconsBold.compass,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                        const SizedBox(width: AppDesignTokens.spaceMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Feed Rute Komuter',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppDesignTokens.subhead(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: -0.25,
                                  height: AppDesignTokens.lineHeightTight,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Titipan searah di sekitar jalur kampus Anda',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppDesignTokens.xs(
                                  color: const Color(0xFFD1FAE5),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppDesignTokens.spaceSm),
                        FrostedCircleIcon(
                          icon: PhosphorIconsBold.arrowsClockwise,
                          tooltip: 'Muat Ulang Feed',
                          size: 38,
                          onPressed: () {
                            ref
                                .read(errandFeedNotifierProvider.notifier)
                                .loadErrands();
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDesignTokens.spaceMd),

                    // Frosted Hyperlocal Radius Filter Container
                    Container(
                      padding: const EdgeInsets.fromLTRB(
                        AppDesignTokens.spaceMd,
                        AppDesignTokens.spaceMd,
                        AppDesignTokens.spaceMd,
                        AppDesignTokens.spaceSm,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: AppDesignTokens.borderRadiusMd,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    const Icon(
                                      PhosphorIconsBold.crosshair,
                                      size: 15,
                                      color: Color(0xFFA7F3D0),
                                    ),
                                    const SizedBox(
                                      width: AppDesignTokens.spaceXs,
                                    ),
                                    Flexible(
                                      child: Text(
                                        'Radius Pengantaran:',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppDesignTokens.sm(
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(
                                      width: AppDesignTokens.spaceSm,
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppDesignTokens.spaceSm,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppDesignTokens.emeraldDeep
                                            .withValues(alpha: 0.72),
                                        borderRadius:
                                            AppDesignTokens.borderRadiusPill,
                                      ),
                                      child: Text(
                                        '${_radiusKm.toStringAsFixed(1)} km',
                                        style: AppDesignTokens.xs(
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                          tabular: true,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppDesignTokens.spaceSm),
                              Text(
                                'Max 5 km',
                                style: AppDesignTokens.xs(
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFFD1FAE5),
                                ),
                              ),
                            ],
                          ),
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: const Color(0xFFA7F3D0),
                              inactiveTrackColor:
                                  Colors.white.withValues(alpha: 0.24),
                              thumbColor: Colors.white,
                              overlayColor:
                                  Colors.white.withValues(alpha: 0.18),
                              trackHeight: 3,
                              thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 7,
                              ),
                              overlayShape: const RoundSliderOverlayShape(
                                overlayRadius: 14,
                              ),
                            ),
                            child: SizedBox(
                              height: 28,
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
                          const SizedBox(height: AppDesignTokens.spaceSm),
                          _buildGpsStatusBar(context),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 2. Clean White Category Chip Strip
          Container(
            color: AppDesignTokens.surfaceWhite,
            padding: const EdgeInsets.fromLTRB(
              0,
              AppDesignTokens.spaceMd,
              0,
              AppDesignTokens.spaceSm,
            ),
            child: ResponsiveContainer(
              maxWidth: 960,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final chips = _categories.map((cat) {
                    final isSelected = _selectedCategory == cat;
                    final isAll = cat == 'Semua';
                    final spec =
                        isAll ? null : ErrandCategorySpec.resolve(cat);
                    final activeColor = spec?.foregroundColor ??
                        AppDesignTokens.primaryEmerald;
                    final idleBg =
                        spec?.backgroundColor ?? AppDesignTokens.surfaceMuted;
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
                        color: isSelected ? Colors.white : idleFg,
                      ),
                      backgroundColor: idleBg,
                      selectedColor: activeColor,
                      checkmarkColor: Colors.white,
                      showCheckmark: false,
                      side: BorderSide.none,
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppDesignTokens.borderRadiusPill,
                      ),
                      onSelected: (selected) {
                        setState(() {
                          _selectedCategory = cat;
                        });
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

          // 3. Feed Content (Scrollable underneath header + category strip)
          Expanded(
            child: ResponsiveContainer(
              maxWidth: 960,
              child: feedState.when(
                // Kondisi UI 1: Initial Loading
                loading: () => const LoadingStateView(
                  message: 'Memuat feed titipan komuter...',
                ),

                // Kondisi UI 4: Error State dengan tombol Retry
                error: (err, _) => ErrorStateView(
                  title: 'Gagal Memuat Titipan',
                  message: err.toString().replaceFirst('Exception: ', ''),
                  onRetry: () =>
                      ref.read(errandFeedNotifierProvider.notifier).retry(),
                ),

                // Kondisi UI 2 & 3: Data Loaded / Empty State
                data: (errands) {
                  // Kondisi UI 3: Empty State jika data dari repository kosong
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

                  // Filter berdasarkan slider radius, lokasi ponsel & kategori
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
                        height: 40,
                        onPressed: () {
                          setState(() {
                            _radiusKm = 5.0;
                            _selectedCategory = 'Semua';
                          });
                        },
                      ),
                    );
                  }

                  // Kondisi UI 2: Data Berhasil Dimuat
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
                            vertical: AppDesignTokens.spaceSm,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  'Titipan Tersedia (${filtered.length})',
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontFamily: AppDesignTokens.fontFamily,
                                    fontWeight: FontWeight.w700,
                                    color: AppDesignTokens.inkPrimary,
                                  ),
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
                                      ? AppDesignTokens.emeraldSoftBg
                                      : AppDesignTokens.surfaceMuted,
                                  borderRadius:
                                      AppDesignTokens.borderRadiusPill,
                                ),
                                child: Text(
                                  _userLocation != null
                                      ? 'GPS Live'
                                      : 'P2P Kampus',
                                  style: AppDesignTokens.xs(
                                    fontWeight: FontWeight.w600,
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
                                    96,
                                  ),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisExtent: 260,
                                    crossAxisSpacing:
                                        AppDesignTokens.cardPadding,
                                    mainAxisSpacing:
                                        AppDesignTokens.cardPadding,
                                  ),
                                  itemCount: filtered.length,
                                  itemBuilder: (context, index) {
                                    final errand = filtered[index];
                                    return FadeSlideEntry.staggered(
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
                                                ? () =>
                                                    _handleAcceptErrand(errand)
                                                : null,
                                      ),
                                    );
                                  },
                                );
                              }
                              return ListView.builder(
                                padding: const EdgeInsets.only(
                                  top: AppDesignTokens.spaceXs,
                                  bottom: 96,
                                ),
                                itemCount: filtered.length,
                                itemBuilder: (context, index) {
                                  final errand = filtered[index];
                                  return FadeSlideEntry.staggered(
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
                                              ? () =>
                                                  _handleAcceptErrand(errand)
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
      floatingActionButton: BentoPressScale(
        pressedScale: 0.96,
        child: FloatingActionButton.extended(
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
      ),
    );
  }
}
