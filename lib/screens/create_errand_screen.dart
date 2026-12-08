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
      if (existing.isEmpty || existing.startsWith('Kantin Kampus UNESA (')) {
        _pickupController.text = 'Kantin Kampus UNESA ($coordText)';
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
      appBar: AppBar(
        title: Text(
          'Buat Titipan Baru',
          style: AppDesignTokens.title(color: AppDesignTokens.inkStrong),
        ),
        actions: [
          IconButton(
            tooltip: 'Reset Formulir',
            icon: const Icon(PhosphorIconsBold.arrowsClockwise),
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
              // Info Card
              Container(
                padding: AppDesignTokens.cardInsets,
                decoration: const BoxDecoration(
                  color: Color(0xFFEFF6FF),
                  borderRadius: AppDesignTokens.borderRadiusMd,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      PhosphorIconsBold.info,
                      color: Color(0xFF2563EB),
                      size: 20,
                    ),
                    const SizedBox(width: AppDesignTokens.spaceMd),
                    Expanded(
                      child: Text(
                        'Isi detail titipan Anda. Komuter di sekitar rute kampus akan menerima notifikasi dan membantu membawakannya.',
                        style: AppDesignTokens.sm(
                          color: Colors.blue.shade900,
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
                  fontWeight: FontWeight.w600,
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
                    selectedColor: spec.foregroundColor,
                    backgroundColor: spec.backgroundColor,
                    showCheckmark: false,
                    labelStyle: AppDesignTokens.sm(
                      color: isSelected ? Colors.white : spec.foregroundColor,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w600,
                    ),
                    side: BorderSide.none,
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
                hint: 'Minimal 3 karakter (misal: Nasi Padang Rendang)',
                controller: _itemController,
                prefixIcon: PhosphorIconsRegular.shoppingBagOpen,
                textInputAction: TextInputAction.next,
                errorText: formState.itemError,
                enabled: !formState.isSubmitting,
                onChanged: formNotifier.setItem,
              ),
              const SizedBox(height: AppDesignTokens.cardPadding),

              // Adaptive Pickup & Dropoff Fields (2-kolom pada layar lebar/tablet, 1-kolom pada mobile)
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 560;

                  final pickupWidget = AppTextField(
                    label: 'Lokasi Pengambilan (Pickup)',
                    hint: 'Minimal 3 karakter (misal: Kantin Utama FMIPA Lt. 1)',
                    controller: _pickupController,
                    prefixIcon: PhosphorIconsRegular.storefront,
                    textInputAction: TextInputAction.next,
                    suffixIcon: IconButton(
                      tooltip: 'Gunakan Koordinat GPS Kampus',
                      icon: const Icon(
                        Icons.my_location_rounded,
                        color: AppDesignTokens.primaryEmerald,
                        size: 20,
                      ),
                      onPressed: formState.isSubmitting
                          ? null
                          : () => _captureLocationForField(isPickup: true),
                    ),
                    errorText: formState.pickupError,
                    enabled: !formState.isSubmitting,
                    onChanged: formNotifier.setPickup,
                  );

                  final dropoffWidget = AppTextField(
                    label: 'Lokasi Tujuan Pengantaran (Dropoff)',
                    hint: 'Minimal 3 karakter (misal: Lab Komputer Gedung B R.204)',
                    controller: _dropoffController,
                    prefixIcon: PhosphorIconsRegular.mapPin,
                    textInputAction: TextInputAction.next,
                    suffixIcon: IconButton(
                      tooltip: 'Gunakan Koordinat GPS Tujuan Antar',
                      icon: const Icon(
                        PhosphorIconsBold.mapPinArea,
                        color: AppDesignTokens.primaryEmerald,
                        size: 20,
                      ),
                      onPressed: formState.isSubmitting
                          ? null
                          : () => _captureLocationForField(isPickup: false),
                    ),
                    errorText: formState.dropoffError,
                    enabled: !formState.isSubmitting,
                    onChanged: formNotifier.setDropoff,
                  );

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: pickupWidget),
                        const SizedBox(width: AppDesignTokens.cardPadding),
                        Expanded(child: dropoffWidget),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      pickupWidget,
                      const SizedBox(height: AppDesignTokens.cardPadding),
                      dropoffWidget,
                    ],
                  );
                },
              ),
              const SizedBox(height: AppDesignTokens.spaceMd),
              _GpsSharingHintBanner(
                hasPickupCoords: formState.hasPickupCoordinates,
                hasDropoffCoords: formState.hasDropoffCoordinates,
                onPickPickupOnMap: formState.isSubmitting
                    ? null
                    : () => _pickLocationOnMap(isPickup: true),
                onPickDropoffOnMap: formState.isSubmitting
                    ? null
                    : () => _pickLocationOnMap(isPickup: false),
              ),
              const SizedBox(height: AppDesignTokens.cardPadding),
              // Tip Amount
              AppTextField(
                label: 'Nominal Tip Imbalan (Rupiah)',
                hint: 'Minimal 2000',
                controller: _tipController,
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

class _GpsSharingHintBanner extends StatelessWidget {
  final bool hasPickupCoords;
  final bool hasDropoffCoords;
  final VoidCallback? onPickPickupOnMap;
  final VoidCallback? onPickDropoffOnMap;

  const _GpsSharingHintBanner({
    required this.hasPickupCoords,
    required this.hasDropoffCoords,
    required this.onPickPickupOnMap,
    required this.onPickDropoffOnMap,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasAny = hasPickupCoords || hasDropoffCoords;
    return Container(
      width: double.infinity,
      padding: AppDesignTokens.cardCompactInsets,
      decoration: BoxDecoration(
        color: hasAny
            ? AppDesignTokens.emeraldSoftBg
            : AppDesignTokens.surfaceSubtle,
        borderRadius: AppDesignTokens.borderRadiusMd,
        border: Border.all(
          color: hasAny
              ? AppDesignTokens.emeraldMutedBorder
              : AppDesignTokens.hairlineBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                hasAny
                    ? PhosphorIconsBold.navigationArrow
                    : PhosphorIconsRegular.compass,
                size: 16,
                color: hasAny
                    ? AppDesignTokens.primaryEmerald
                    : AppDesignTokens.inkMuted,
              ),
              const SizedBox(width: AppDesignTokens.spaceSm),
              Expanded(
                child: Text(
                  hasAny
                      ? 'Koordinat lokasi tersimpan untuk membantu Runner menemukan titik ambil & antar serta memverifikasi lokasi.'
                      : 'Tip: Ketuk ikon GPS atau geser pin di peta agar Runner mudah menuju titik ambil & antar.',
                  style: AppDesignTokens.xs(
                    color: hasAny
                        ? AppDesignTokens.emeraldDark
                        : AppDesignTokens.inkTertiary,
                    fontWeight: hasAny ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDesignTokens.spaceSm),
          Wrap(
            spacing: AppDesignTokens.spaceSm,
            runSpacing: AppDesignTokens.spaceSm,
            children: [
              _MapPinActionButton(
                label: 'Geser Pin Ambil di Peta',
                icon: PhosphorIconsBold.mapPin,
                accentColor: AppDesignTokens.primaryEmerald,
                isActive: hasPickupCoords,
                onTap: onPickPickupOnMap,
              ),
              _MapPinActionButton(
                label: 'Geser Pin Antar di Peta',
                icon: PhosphorIconsBold.mapPinArea,
                accentColor: AppDesignTokens.primaryEmerald,
                isActive: hasDropoffCoords,
                onTap: onPickDropoffOnMap,
              ),
            ],
          ),
          if (hasAny) ...[
            const SizedBox(height: AppDesignTokens.spaceSm),
            Wrap(
              spacing: AppDesignTokens.spaceSm,
              runSpacing: AppDesignTokens.spaceXs,
              children: [
                if (hasPickupCoords)
                  _CoordStatusChip(
                    label: 'GPS Pengambilan Aktif',
                    onTap: onPickPickupOnMap,
                  ),
                if (hasDropoffCoords)
                  _CoordStatusChip(
                    label: 'GPS Tujuan Antar Aktif',
                    onTap: onPickDropoffOnMap,
                  ),
              ],
            ),
          ],
        ],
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
                const SizedBox(width: 6),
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
                  const SizedBox(width: 4),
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
