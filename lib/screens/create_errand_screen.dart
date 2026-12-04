import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../controllers/errand_feed_notifier.dart';
import '../controllers/errand_form_notifier.dart';
import '../models/errand_model.dart';
import '../repositories/errand_repository.dart';
import '../services/auth_service.dart';
import '../services/geo_location_service.dart';
import '../widgets/app_text_field.dart';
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

  Future<void> _captureLocationForField({required bool isPickup}) async {
    final formNotifier = ref.read(errandFormNotifierProvider.notifier);
    try {
      final coords =
          await ref.read(geoLocationServiceProvider).getCurrentLocation();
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isPickup
                ? 'Titik koordinat GPS berhasil disematkan ke formulir!'
                : 'Lokasi tujuan antar berhasil disematkan untuk panduan Runner!',
          ),
          backgroundColor: const Color(0xFF059669),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lokasi GPS: $e'),
          backgroundColor: const Color(0xFFDC2626),
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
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
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Titipan "${_itemController.text.trim()}" berhasil dibuat!',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF059669),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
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
        title: const Text(
          'Buat Titipan Baru',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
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
          maxWidth: 760,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              // Info Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      PhosphorIconsBold.info,
                      color: Color(0xFF2563EB),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Isi detail titipan Anda. Komuter di sekitar rute kampus akan menerima notifikasi dan membantu membawakannya.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.blue.shade900,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Category Selector
              const Text(
                'Kategori Titipan',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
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
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : spec.foregroundColor,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w600,
                      fontSize: 13,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected
                            ? spec.foregroundColor
                            : spec.borderColor,
                      ),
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
              const SizedBox(height: 20),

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
              const SizedBox(height: 16),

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
                        color: Color(0xFF059669),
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
                        color: Color(0xFF059669),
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
                        const SizedBox(width: 16),
                        Expanded(child: dropoffWidget),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      pickupWidget,
                      const SizedBox(height: 16),
                      dropoffWidget,
                    ],
                  );
                },
              ),
              const SizedBox(height: 10),
              _GpsSharingHintBanner(
                hasPickupCoords: formState.hasPickupCoordinates,
                hasDropoffCoords: formState.hasDropoffCoordinates,
              ),
              const SizedBox(height: 16),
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
              const SizedBox(height: 10),

              // Quick Tip Buttons
              Row(
                children: [
                  const Text(
                    'Tambah Cepat:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(width: 8),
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
                          const SizedBox(width: 6),
                          _QuickTipChip(
                            label: '+Rp 5.000',
                            onTap: formState.isSubmitting
                                ? null
                                : () => _addTipAmount(5000),
                          ),
                          const SizedBox(width: 6),
                          _QuickTipChip(
                            label: '+Rp 10.000',
                            onTap: formState.isSubmitting
                                ? null
                                : () => _addTipAmount(10000),
                          ),
                          const SizedBox(width: 6),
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
              const SizedBox(height: 24),

              // Submit Error Banner
              if (formState.submitError != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFCA5A5)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        PhosphorIconsBold.warningCircle,
                        color: Color(0xFFDC2626),
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          formState.submitError!,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF991B1B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Submit Button (Anti-Double Tap via isLoading / null onPressed)
              PrimaryButton(
                label: 'Kirim Permintaan Titipan',
                icon: PhosphorIconsBold.paperPlaneTilt,
                isLoading: formState.isSubmitting,
                width: double.infinity,
                onPressed: _handleSubmit,
              ),
              const SizedBox(height: 12),

              Center(
                child: Text(
                  formState.isSubmitting
                      ? 'Sedang memproses permintaan titipan...'
                      : 'Validasi otomatis aktif (Minimal 3 huruf & tip Rp 2.000)',
                  style: TextStyle(
                    fontSize: 12,
                    color: formState.isSubmitting
                        ? theme.colorScheme.primary
                        : const Color(0xFF94A3B8),
                    fontWeight: formState.isSubmitting
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),
              const SizedBox(height: 24),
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
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isExact ? const Color(0xFFE0F2FE) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isExact ? const Color(0xFFBAE6FD) : const Color(0xFFCBD5E1),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isExact ? const Color(0xFF0284C7) : const Color(0xFF334155),
          ),
        ),
      ),
    );
  }
}

class _GpsSharingHintBanner extends StatelessWidget {
  final bool hasPickupCoords;
  final bool hasDropoffCoords;

  const _GpsSharingHintBanner({
    required this.hasPickupCoords,
    required this.hasDropoffCoords,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasAny = hasPickupCoords || hasDropoffCoords;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: hasAny ? const Color(0xFFECFDF5) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasAny ? const Color(0xFFA7F3D0) : const Color(0xFFE2E8F0),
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
                    ? const Color(0xFF059669)
                    : const Color(0xFF64748B),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  hasAny
                      ? 'Koordinat lokasi tersimpan untuk membantu Runner menemukan titik ambil & antar serta memverifikasi lokasi.'
                      : 'Tip: Ketuk ikon GPS pada Pengambilan & Tujuan agar Runner mudah menuju titik antar serta memverifikasi lokasi.',
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.35,
                    color: hasAny
                        ? const Color(0xFF065F46)
                        : const Color(0xFF475569),
                    fontWeight: hasAny ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          if (hasAny) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (hasPickupCoords)
                  const _CoordStatusChip(label: 'GPS Pengambilan Aktif'),
                if (hasDropoffCoords)
                  const _CoordStatusChip(label: 'GPS Tujuan Antar Aktif'),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _CoordStatusChip extends StatelessWidget {
  final String label;

  const _CoordStatusChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFD1FAE5),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            PhosphorIconsFill.checkCircle,
            size: 13,
            color: Color(0xFF047857),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFF065F46),
            ),
          ),
        ],
      ),
    );
  }
}
