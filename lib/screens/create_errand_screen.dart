import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../controllers/errand_feed_notifier.dart';
import '../controllers/errand_form_notifier.dart';
import '../models/errand_model.dart';
import '../repositories/errand_repository.dart';
import '../services/auth_service.dart';
import '../services/geo_location_service.dart';
import '../theme/app_design_tokens.dart';
import '../widgets/app_text_field.dart';
import '../widgets/location_map_picker.dart';
import '../widgets/primary_button.dart';
import '../widgets/responsive_container.dart';

class CreateErrandScreen extends ConsumerStatefulWidget {
  final String? initialCategory;

  const CreateErrandScreen({
    super.key,
    this.initialCategory,
  });

  @override
  ConsumerState<CreateErrandScreen> createState() => _CreateErrandScreenState();
}

class _CreateErrandScreenState extends ConsumerState<CreateErrandScreen> {
  late final TextEditingController _itemController;
  late final TextEditingController _pickupController;
  late final TextEditingController _dropoffController;
  late final TextEditingController _tipController;

  List<String> get _categoryOptions => ErrandCategorySpec.selectableCategories;

  @override
  void initState() {
    super.initState();
    _itemController = TextEditingController();
    _pickupController = TextEditingController();
    _dropoffController = TextEditingController();
    _tipController = TextEditingController(text: '5000');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(errandFormNotifierProvider.notifier);
      notifier.reset();
      notifier.setTip(_tipController.text);
      final initialCat = widget.initialCategory;
      notifier.setCategory(
        (initialCat != null && _categoryOptions.contains(initialCat))
            ? initialCat
            : 'Kantin',
      );
    });
  }

  @override
  void dispose() {
    _itemController.dispose();
    _pickupController.dispose();
    _dropoffController.dispose();
    _tipController.dispose();
    super.dispose();
  }

  void _addTipAmount(int amount) {
    final clean = _tipController.text.replaceAll(RegExp(r'[^0-9]'), '').trim();
    final current = int.tryParse(clean) ?? 0;
    final updated = current + amount;
    _tipController.text = updated.toString();
    ref.read(errandFormNotifierProvider.notifier).setTip(updated.toString());
  }

  void _setExactTip(int amount) {
    _tipController.text = amount.toString();
    ref.read(errandFormNotifierProvider.notifier).setTip(amount.toString());
  }

  void _applyCoordinatesToField({
    required bool isPickup,
    required GeoCoordinates coords,
    required String snackBarMessage,
  }) {
    final formNotifier = ref.read(errandFormNotifierProvider.notifier);
    final coordText = formatGeoCoordinates(coords);

    if (isPickup) {
      final existing = _pickupController.text.trim();
      if (existing.isEmpty ||
          existing.startsWith('Kampus Pradita (') ||
          existing.startsWith('Kantin Kampus UNESA (')) {
        _pickupController.text = 'Kampus Pradita ($coordText)';
      }
      formNotifier.setPickup(_pickupController.text);
      formNotifier.setPickupCoordinates(coords.latitude, coords.longitude);
    } else {
      final existing = _dropoffController.text.trim();
      if (existing.isEmpty || existing.startsWith('Titik Antar Saya (')) {
        _dropoffController.text = 'Titik Antar Saya ($coordText)';
      }
      formNotifier.setDropoff(_dropoffController.text);
      formNotifier.setDropoffCoordinates(coords.latitude, coords.longitude);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(snackBarMessage),
          backgroundColor: AppDesignTokens.primaryEmerald,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _captureLocationForField({required bool isPickup}) async {
    try {
      final coords =
          await ref.read(geoLocationServiceProvider).getCurrentLocation();
      if (!mounted) return;
      _applyCoordinatesToField(
        isPickup: isPickup,
        coords: coords,
        snackBarMessage: isPickup
            ? 'Titik koordinat GPS berhasil disematkan ke formulir!'
            : 'Lokasi tujuan antar berhasil disematkan untuk panduan Runner!',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Lokasi GPS: $e'),
            backgroundColor: AppDesignTokens.dangerText,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  Future<GeoCoordinates> _resolveInitialMapCoordinates({
    required bool isPickup,
  }) async {
    final formState = ref.read(errandFormNotifierProvider);
    if (isPickup && formState.hasPickupCoordinates) {
      return GeoCoordinates(
        latitude: formState.pickupLatitude!,
        longitude: formState.pickupLongitude!,
      );
    }
    if (!isPickup && formState.hasDropoffCoordinates) {
      return GeoCoordinates(
        latitude: formState.dropoffLatitude!,
        longitude: formState.dropoffLongitude!,
      );
    }

    final geoService = ref.read(geoLocationServiceProvider);
    try {
      if (await geoService.isLocationServiceReady()) {
        return await geoService.getCurrentLocation();
      }
    } catch (_) {
      // Fallback ke titik kampus default jika GPS tidak siap atau gagal dibaca.
    }

    return const GeoCoordinates(
      latitude: GeoLocationService.campusDefaultLat,
      longitude: GeoLocationService.campusDefaultLng,
    );
  }

  List<MapPreviewMarker> _buildOtherPointPreviewMarkers({
    required bool isPickup,
  }) {
    final formState = ref.read(errandFormNotifierProvider);
    if (isPickup && formState.hasDropoffCoordinates) {
      return [
        MapPreviewMarker(
          label: 'Tujuan Antar',
          coordinates: GeoCoordinates(
            latitude: formState.dropoffLatitude!,
            longitude: formState.dropoffLongitude!,
          ),
          color: AppDesignTokens.dangerText,
          icon: PhosphorIconsFill.mapPinArea,
        ),
      ];
    }
    if (!isPickup && formState.hasPickupCoordinates) {
      return [
        MapPreviewMarker(
          label: 'Titik Ambil',
          coordinates: GeoCoordinates(
            latitude: formState.pickupLatitude!,
            longitude: formState.pickupLongitude!,
          ),
          color: AppDesignTokens.primaryEmerald,
          icon: PhosphorIconsFill.storefront,
        ),
      ];
    }
    return const [];
  }

  Future<void> _pickLocationOnMap({required bool isPickup}) async {
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    final initialCoords =
        await _resolveInitialMapCoordinates(isPickup: isPickup);
    if (!mounted) return;

    final geoService = ref.read(geoLocationServiceProvider);
    final previewMarkers = _buildOtherPointPreviewMarkers(isPickup: isPickup);

    final selectedCoords = await showLocationMapPicker(
      context,
      title: isPickup
          ? 'Geser Pin Lokasi Pengambilan'
          : 'Geser Pin Lokasi Tujuan Antar',
      initialCoordinates: initialCoords,
      confirmLabel: isPickup
          ? 'Gunakan Titik Ambil Ini'
          : 'Gunakan Titik Antar Ini',
      accentColor: isPickup
          ? AppDesignTokens.primaryEmerald
          : AppDesignTokens.dangerText,
      previewMarkers: previewMarkers,
      geoService: geoService,
    );

    if (!mounted || selectedCoords == null) return;

    _applyCoordinatesToField(
      isPickup: isPickup,
      coords: selectedCoords,
      snackBarMessage: isPickup
          ? 'Pin lokasi pengambilan dari peta berhasil disematkan!'
          : 'Pin lokasi tujuan antar dari peta berhasil disematkan!',
    );
  }

  Future<void> _handleSubmit() async {
    final authUser = AuthService.instance.currentUser;
    final requesterName = authUser?.name.isNotEmpty == true
        ? authUser!.name
        : 'Mahasiswa Komuter';

    final repository = ref.read(errandRepositoryProvider);
    final formNotifier = ref.read(errandFormNotifierProvider.notifier);

    final success = await formNotifier.submit(
      repository,
      requesterName: requesterName,
    );

    if (!mounted) return;

    if (success) {
      final createdErrand =
          ref.read(errandFormNotifierProvider).lastCreatedErrand;
      if (createdErrand != null) {
        ref.read(errandFeedNotifierProvider.notifier).addErrand(createdErrand);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                PhosphorIconsBold.checkCircle,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: AppDesignTokens.spaceMd),
              Expanded(
                child: Text(
                  'Titipan "${_itemController.text.trim()}" berhasil dibuat!',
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
          duration: const Duration(seconds: 3),
        ),
      );

      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(errandFormNotifierProvider);
    final formNotifier = ref.read(errandFormNotifierProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppDesignTokens.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppDesignTokens.surfaceWhite,
        foregroundColor: AppDesignTokens.inkPrimary,
        elevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: AppDesignTokens.hairlineBorder,
          ),
        ),
        title: Text(
          'Buat Titipan Baru',
          style: AppDesignTokens.title(color: AppDesignTokens.inkStrong),
        ),
        actions: [
          Tooltip(
            message: 'Reset Formulir',
            child: TextButton.icon(
              onPressed: formState.isSubmitting
                  ? null
                  : () {
                      _itemController.clear();
                      _pickupController.clear();
                      _dropoffController.clear();
                      _tipController.text = '5000';
                      formNotifier.reset();
                      formNotifier.setTip('5000');
                      formNotifier.setCategory('Kantin');
                    },
              icon: const Icon(PhosphorIconsBold.arrowsClockwise, size: 16),
              label: const Text('Reset'),
              style: TextButton.styleFrom(
                foregroundColor: AppDesignTokens.inkMuted,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          maxWidth: ResponsiveContainer.formMaxWidth,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: AppDesignTokens.pageInsets,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              // Secondary-soft Explainer Banner
              Container(
                padding: AppDesignTokens.cardInsets,
                decoration: BoxDecoration(
                  color: AppDesignTokens.secondarySoft,
                  borderRadius: AppDesignTokens.borderRadiusMd,
                  border: Border.all(color: AppDesignTokens.secondaryTeal),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      PhosphorIconsBold.info,
                      color: AppDesignTokens.secondaryTeal,
                      size: 20,
                    ),
                    const SizedBox(width: AppDesignTokens.spaceMd),
                    Expanded(
                      child: Text(
                        'Isi detail titipan Anda. Komuter di sekitar rute Pradita & Scientia akan membantu membawakannya.',
                        style: AppDesignTokens.sm(
                          color: AppDesignTokens.onSecondarySoft,
                          height: AppDesignTokens.lineHeightMeta,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDesignTokens.sectionSpacing),

              // Category Selector
              Text(
                'Kategori Titipan',
                style: AppDesignTokens.body(
                  color: AppDesignTokens.inkPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppDesignTokens.spaceSm),
              Wrap(
                spacing: AppDesignTokens.spaceSm,
                runSpacing: AppDesignTokens.spaceSm,
                children: _categoryOptions.map((cat) {
                  final isSelected = formState.category == cat;
                  final spec = ErrandCategorySpec.resolve(cat);
                  return ChoiceChip(
                    avatar: Icon(
                      spec.icon,
                      size: 15,
                      color: isSelected ? Colors.white : spec.foregroundColor,
                    ),
                    label: Text(cat),
                    selected: isSelected,
                    selectedColor: AppDesignTokens.primaryEmerald,
                    backgroundColor: AppDesignTokens.surfaceWhite,
                    showCheckmark: false,
                    labelStyle: AppDesignTokens.sm(
                      color: isSelected
                          ? Colors.white
                          : AppDesignTokens.inkPrimary,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w600,
                    ),
                    side: BorderSide(
                      color: isSelected
                          ? AppDesignTokens.primaryEmerald
                          : AppDesignTokens.hairlineBorder,
                    ),
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppDesignTokens.borderRadiusPill,
                    ),
                    onSelected: formState.isSubmitting
                        ? null
                        : (selected) {
                            if (selected) {
                              formNotifier.setCategory(cat);
                            }
                          },
                  );
                }).toList(),
              ),
              const SizedBox(height: AppDesignTokens.sectionSpacing),

              // Item Field
              AppTextField(
                label: 'Nama Barang / Pesanan',
                hint: 'Minimal 3 karakter (misal: Kopi Kenangan & Roti)',
                controller: _itemController,
                fillColor: AppDesignTokens.surfaceWhite,
                prefixIcon: PhosphorIconsRegular.shoppingBagOpen,
                textInputAction: TextInputAction.next,
                errorText: formState.itemError,
                enabled: !formState.isSubmitting,
                onChanged: formNotifier.setItem,
              ),
              const SizedBox(height: AppDesignTokens.cardPadding),

              // Adaptive Pickup & Dropoff Structured Cards
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 560;

                  final pickupCard = _buildLocationCard(
                    title: 'Lokasi Pengambilan (Pickup)',
                    hint: 'Misal: Kantin Scientia Square Park',
                    controller: _pickupController,
                    prefixIcon: PhosphorIconsRegular.storefront,
                    gpsTooltip: 'Gunakan Koordinat GPS Kampus',
                    gpsIcon: Icons.my_location_rounded,
                    mapButtonLabel: 'Geser Pin Ambil di Peta',
                    mapButtonIcon: PhosphorIconsBold.mapPin,
                    errorText: formState.pickupError,
                    hasCoords: formState.hasPickupCoordinates,
                    lat: formState.pickupLatitude,
                    lng: formState.pickupLongitude,
                    coordsChipLabel: 'GPS Pengambilan Aktif',
                    isSubmitting: formState.isSubmitting,
                    onChanged: formNotifier.setPickup,
                    onCaptureGps: () => _captureLocationForField(isPickup: true),
                    onPickMap: () => _pickLocationOnMap(isPickup: true),
                  );

                  final dropoffCard = _buildLocationCard(
                    title: 'Lokasi Tujuan Pengantaran (Dropoff)',
                    hint: 'Misal: Lobby Pradita Tower 1 Lt. 2',
                    controller: _dropoffController,
                    prefixIcon: PhosphorIconsRegular.mapPin,
                    gpsTooltip: 'Gunakan Koordinat GPS Tujuan Antar',
                    gpsIcon: PhosphorIconsBold.mapPinArea,
                    mapButtonLabel: 'Geser Pin Antar di Peta',
                    mapButtonIcon: PhosphorIconsBold.mapPinArea,
                    errorText: formState.dropoffError,
                    hasCoords: formState.hasDropoffCoordinates,
                    lat: formState.dropoffLatitude,
                    lng: formState.dropoffLongitude,
                    coordsChipLabel: 'GPS Tujuan Antar Aktif',
                    isSubmitting: formState.isSubmitting,
                    onChanged: formNotifier.setDropoff,
                    onCaptureGps: () => _captureLocationForField(isPickup: false),
                    onPickMap: () => _pickLocationOnMap(isPickup: false),
                  );

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: pickupCard),
                        const SizedBox(width: AppDesignTokens.cardPadding),
                        Expanded(child: dropoffCard),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      pickupCard,
                      const SizedBox(height: AppDesignTokens.cardPadding),
                      dropoffCard,
                    ],
                  );
                },
              ),
              const SizedBox(height: AppDesignTokens.cardPadding),
              // Tip Amount
              AppTextField(
                label: 'Nominal Tip Imbalan (Rupiah)',
                hint: 'Minimal 2000',
                controller: _tipController,
                fillColor: AppDesignTokens.surfaceWhite,
                prefixIcon: PhosphorIconsRegular.coins,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _handleSubmit(),
                errorText: formState.tipError,
                enabled: !formState.isSubmitting,
                onChanged: formNotifier.setTip,
              ),
              const SizedBox(height: AppDesignTokens.spaceMd),

              // Quick Tip Buttons
              Row(
                children: [
                  Text(
                    'Tambah Cepat:',
                    style: AppDesignTokens.sm(
                      color: AppDesignTokens.inkMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: AppDesignTokens.spaceSm),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _QuickTipChip(
                            label: '+Rp 2.000',
                            onTap: formState.isSubmitting
                                ? null
                                : () => _addTipAmount(2000),
                          ),
                          const SizedBox(width: AppDesignTokens.spaceSm),
                          _QuickTipChip(
                            label: '+Rp 5.000',
                            onTap: formState.isSubmitting
                                ? null
                                : () => _addTipAmount(5000),
                          ),
                          const SizedBox(width: AppDesignTokens.spaceSm),
                          _QuickTipChip(
                            label: '+Rp 10.000',
                            onTap: formState.isSubmitting
                                ? null
                                : () => _addTipAmount(10000),
                          ),
                          const SizedBox(width: AppDesignTokens.spaceSm),
                          _QuickTipChip(
                            label: 'Rp 5.000',
                            isExact: true,
                            onTap: formState.isSubmitting
                                ? null
                                : () => _setExactTip(5000),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDesignTokens.sectionSpacingLg),

              // Submit Error Banner
              if (formState.submitError != null) ...[
                Container(
                  width: double.infinity,
                  padding: AppDesignTokens.cardCompactInsets,
                  decoration: const BoxDecoration(
                    color: AppDesignTokens.dangerBg,
                    borderRadius: AppDesignTokens.borderRadiusSm,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        PhosphorIconsBold.warningCircle,
                        color: AppDesignTokens.dangerText,
                        size: 20,
                      ),
                      const SizedBox(width: AppDesignTokens.spaceMd),
                      Expanded(
                        child: Text(
                          formState.submitError!,
                          style: AppDesignTokens.sm(
                            color: const Color(0xFF991B1B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDesignTokens.cardPadding),
              ],

              // Submit Button (Anti-Double Tap via isLoading / null onPressed)
              PrimaryButton(
                label: 'Kirim Permintaan Titipan',
                icon: PhosphorIconsBold.paperPlaneTilt,
                borderRadius: AppDesignTokens.radiusPill,
                isLoading: formState.isSubmitting,
                width: double.infinity,
                onPressed: _handleSubmit,
              ),
              const SizedBox(height: AppDesignTokens.spaceMd),

              Center(
                child: Text(
                  formState.isSubmitting
                      ? 'Sedang memproses permintaan titipan...'
                      : 'Validasi otomatis aktif (Minimal 3 huruf & tip Rp 2.000)',
                  style: AppDesignTokens.sm(
                    color: formState.isSubmitting
                        ? theme.colorScheme.primary
                        : AppDesignTokens.inkSubtle,
                    fontWeight: formState.isSubmitting
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),
              const SizedBox(height: AppDesignTokens.sectionSpacingLg),
            ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLocationCard({
    required String title,
    required String hint,
    required TextEditingController controller,
    required IconData prefixIcon,
    required String gpsTooltip,
    required IconData gpsIcon,
    required String mapButtonLabel,
    required IconData mapButtonIcon,
    required String? errorText,
    required bool hasCoords,
    required double? lat,
    required double? lng,
    required String coordsChipLabel,
    required bool isSubmitting,
    required ValueChanged<String> onChanged,
    required VoidCallback onCaptureGps,
    required VoidCallback onPickMap,
  }) {
    final String? coordText = (lat != null && lng != null)
        ? formatGeoCoordinates(GeoCoordinates(latitude: lat, longitude: lng))
        : null;

    return Container(
      padding: const EdgeInsets.all(AppDesignTokens.spaceMd),
      decoration: BoxDecoration(
        color: AppDesignTokens.surfaceWhite,
        borderRadius: AppDesignTokens.borderRadiusMd,
        border: Border.all(
          color: hasCoords
              ? AppDesignTokens.secondaryTeal
              : AppDesignTokens.hairlineBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  mapButtonLabel == 'Geser Pin Ambil di Peta'
                      ? 'Ambil Barang (Pickup)'
                      : 'Tujuan Antar (Dropoff)',
                  style: AppDesignTokens.sm(
                    color: AppDesignTokens.inkPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (hasCoords)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDesignTokens.spaceSm,
                    vertical: 2,
                  ),
                  decoration: const BoxDecoration(
                    color: AppDesignTokens.secondarySoft,
                    borderRadius: AppDesignTokens.borderRadiusPill,
                  ),
                  child: Text(
                    'GPS Aktif',
                    style: AppDesignTokens.xs(
                      color: AppDesignTokens.onSecondarySoft,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppDesignTokens.spaceSm),
          AppTextField(
            label: title,
            hint: hint,
            controller: controller,
            fillColor: AppDesignTokens.scaffoldBg,
            prefixIcon: prefixIcon,
            textInputAction: TextInputAction.next,
            suffixIcon: IconButton(
              tooltip: gpsTooltip,
              icon: Icon(
                gpsIcon,
                color: AppDesignTokens.primaryEmerald,
                size: 20,
              ),
              onPressed: isSubmitting ? null : onCaptureGps,
            ),
            errorText: errorText,
            enabled: !isSubmitting,
            onChanged: onChanged,
          ),
          const SizedBox(height: AppDesignTokens.spaceSm),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppDesignTokens.spaceSm,
            runSpacing: AppDesignTokens.spaceSm,
            children: [
              if (coordText != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _CoordStatusChip(
                      label: coordsChipLabel,
                      onTap: isSubmitting ? null : onPickMap,
                    ),
                    const SizedBox(height: AppDesignTokens.spaceXs),
                    Text(
                      coordText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppDesignTokens.mono(
                        fontSize: AppDesignTokens.fontSizeXs,
                        color: AppDesignTokens.secondaryTeal,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                )
              else
                Text(
                  'Tip: ketuk GPS atau geser pin peta',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppDesignTokens.xs(
                    color: AppDesignTokens.inkMuted,
                  ),
                ),
              _MapPinActionButton(
                label: mapButtonLabel,
                icon: mapButtonIcon,
                accentColor: AppDesignTokens.primaryEmerald,
                isActive: hasCoords,
                onTap: isSubmitting ? null : onPickMap,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickTipChip extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool isExact;

  const _QuickTipChip({
    required this.label,
    required this.onTap,
    this.isExact = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppDesignTokens.borderRadiusPill,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDesignTokens.spaceMd,
          vertical: AppDesignTokens.spaceSm,
        ),
        decoration: BoxDecoration(
          color: isExact ? const Color(0xFFE0F2FE) : AppDesignTokens.surfaceMuted,
          borderRadius: AppDesignTokens.borderRadiusPill,
        ),
        child: Text(
          label,
          style: AppDesignTokens.sm(
            color: isExact
                ? const Color(0xFF0284C7)
                : AppDesignTokens.inkSecondary,
            fontWeight: FontWeight.w600,
            tabular: true,
          ),
        ),
      ),
    );
  }
}

class _MapPinActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color accentColor;
  final bool isActive;
  final VoidCallback? onTap;

  const _MapPinActionButton({
    required this.label,
    required this.icon,
    required this.accentColor,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Material(
        color: isActive
            ? AppDesignTokens.surfaceWhite
            : AppDesignTokens.emeraldSoftBg,
        borderRadius: AppDesignTokens.borderRadiusPill,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppDesignTokens.borderRadiusPill,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDesignTokens.spaceMd,
              vertical: AppDesignTokens.spaceSm,
            ),
            decoration: BoxDecoration(
              borderRadius: AppDesignTokens.borderRadiusPill,
              border: Border.all(
                color: isActive
                    ? accentColor
                    : AppDesignTokens.emeraldMutedBorder,
                width: isActive ? 1.3 : 1.0,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 15,
                  color: enabled ? accentColor : AppDesignTokens.inkSubtle,
                ),
                const SizedBox(width: AppDesignTokens.spaceXs),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppDesignTokens.xs(
                      color: enabled
                          ? AppDesignTokens.emeraldDark
                          : AppDesignTokens.inkMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CoordStatusChip extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const _CoordStatusChip({
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Ketuk untuk geser & sesuaikan pin di peta',
      child: Material(
        color: const Color(0xFFD1FAE5),
        borderRadius: AppDesignTokens.borderRadiusPill,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppDesignTokens.borderRadiusPill,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDesignTokens.spaceSm,
              vertical: AppDesignTokens.spaceXs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  PhosphorIconsFill.checkCircle,
                  size: 13,
                  color: AppDesignTokens.successText,
                ),
                const SizedBox(width: AppDesignTokens.spaceXs),
                Text(
                  label,
                  style: AppDesignTokens.xs(
                    color: AppDesignTokens.emeraldDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: AppDesignTokens.spaceXs),
                  const Icon(
                    PhosphorIconsBold.pencilSimple,
                    size: 11,
                    color: AppDesignTokens.emeraldDark,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
