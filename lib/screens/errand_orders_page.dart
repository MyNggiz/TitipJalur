import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../controllers/errand_feed_notifier.dart';
import '../models/errand_model.dart';
import '../repositories/errand_repository.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/geo_location_service.dart';
import '../widgets/emerald_stage_header.dart';
import '../widgets/errand_card.dart';
import '../widgets/fade_slide_entry.dart';
import '../widgets/location_verification_card.dart';
import '../widgets/primary_button.dart';
import '../widgets/responsive_container.dart';
import '../widgets/state_view.dart';

enum StatusFilter {
  all('Semua', null),
  open('Terbuka', OrderStatus.open),
  accepted('Diambil', OrderStatus.accepted),
  completed('Selesai', OrderStatus.completed);

  final String label;
  final OrderStatus? status;
  const StatusFilter(this.label, this.status);
}

class ErrandOrdersPage extends ConsumerStatefulWidget {
  final VoidCallback? onExploreFeed;

  const ErrandOrdersPage({
    super.key,
    this.onExploreFeed,
  });

  /// Filters orders belonging strictly to the active requester.
  static List<ErrandModel> filterMyRequests(
    List<ErrandModel> allErrands, {
    required String currentUserName,
    String? currentUserId,
  }) {
    final normalizedUser = currentUserName.toLowerCase().trim();
    final normalizedUserId = currentUserId?.trim();
    return allErrands.where((item) {
      if (normalizedUserId != null &&
          normalizedUserId.isNotEmpty &&
          item.requesterId != null &&
          item.requesterId!.trim().isNotEmpty) {
        return item.requesterId!.trim() == normalizedUserId;
      }
      final req = item.requester.toLowerCase().trim();
      return normalizedUser.isNotEmpty && req == normalizedUser;
    }).toList();
  }

  /// Filters tasks claimed by the active runner (never includes unclaimed open orders).
  static List<ErrandModel> filterRunnerTasks(
    List<ErrandModel> allErrands, {
    required String currentUserName,
    String? currentUserId,
  }) {
    final normalizedUser = currentUserName.toLowerCase().trim();
    final normalizedUserId = currentUserId?.trim();
    return allErrands.where((item) {
      if (item.status == OrderStatus.open) {
        return false;
      }
      if (normalizedUserId != null &&
          normalizedUserId.isNotEmpty &&
          item.runnerId != null &&
          item.runnerId!.trim().isNotEmpty) {
        return item.runnerId!.trim() == normalizedUserId;
      }
      if (item.runnerName != null && item.runnerName!.trim().isNotEmpty) {
        return normalizedUser.isNotEmpty &&
            item.runnerName!.toLowerCase().trim() == normalizedUser;
      }
      final req = item.requester.toLowerCase().trim();
      return normalizedUser.isNotEmpty && req != normalizedUser;
    }).toList();
  }

  @override
  ConsumerState<ErrandOrdersPage> createState() => _ErrandOrdersPageState();
}

class _ErrandOrdersPageState extends ConsumerState<ErrandOrdersPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  StatusFilter _selectedFilter = StatusFilter.all;

  static const Color _matteBlack = Color(0xFF09090B);
  static const Color _primaryEmerald = Color(0xFF059669);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<ErrandModel> _filterErrands(List<ErrandModel> list) {
    if (_selectedFilter.status == null) {
      return list;
    }
    return list.where((item) => item.status == _selectedFilter.status).toList();
  }

  Future<void> _handleCompleteErrand(ErrandModel errand) async {
    String? selectedPhotoPath;
    String? permissionError;
    GeoCoordinates? checkedLocation;
    bool isCheckingLocation = false;
    String? locationCheckError;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Color(0xFFECEEF2)),
              ),
              title: const Row(
                children: [
                  Icon(
                    PhosphorIconsBold.checkCircle,
                    color: _primaryEmerald,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Selesaikan Tugas?',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Apakah Anda yakin telah menyelesaikan pembelian dan pengantaran untuk "${errand.item}"?',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(height: 14),
                    LocationVerificationCard(
                      compact: true,
                      errand: errand,
                      geoService: ref.read(geoLocationServiceProvider),
                      userLocation: checkedLocation,
                      isChecking: isCheckingLocation,
                      errorMessage: locationCheckError,
                      onVerifyPressed: () async {
                        setDialogState(() {
                          isCheckingLocation = true;
                          locationCheckError = null;
                        });
                        try {
                          final coords = await ref
                              .read(geoLocationServiceProvider)
                              .getCurrentLocation();
                          if (!context.mounted) return;
                          setDialogState(() {
                            checkedLocation = coords;
                            isCheckingLocation = false;
                            locationCheckError = null;
                          });
                        } catch (e) {
                          if (!context.mounted) return;
                          setDialogState(() {
                            isCheckingLocation = false;
                            locationCheckError =
                                e.toString().replaceFirst('Exception: ', '');
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Bukti Foto Serah Terima (Kamera POD):',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (permissionError != null)
                      Container(
                        padding: const EdgeInsets.all(8),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          permissionError!,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFFDC2626),
                          ),
                        ),
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              try {
                                final path = await ref
                                    .read(podCameraServiceProvider)
                                    .captureProofOfDelivery(
                                      source: ImageSource.camera,
                                    );
                                setDialogState(() {
                                  selectedPhotoPath = path;
                                  permissionError = null;
                                });
                              } catch (e) {
                                setDialogState(() {
                                  permissionError = e.toString();
                                });
                              }
                            },
                            icon: const Icon(PhosphorIconsBold.camera, size: 16),
                            label: const Text('Kamera', style: TextStyle(fontSize: 12)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              try {
                                final path = await ref
                                    .read(podCameraServiceProvider)
                                    .captureProofOfDelivery(
                                      source: ImageSource.gallery,
                                    );
                                setDialogState(() {
                                  selectedPhotoPath = path;
                                  permissionError = null;
                                });
                              } catch (e) {
                                setDialogState(() {
                                  permissionError = e.toString();
                                });
                              }
                            },
                            icon: const Icon(PhosphorIconsBold.image, size: 16),
                            label: const Text('Galeri', style: TextStyle(fontSize: 12)),
                          ),
                        ),
                      ],
                    ),
                    if (selectedPhotoPath != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _primaryEmerald.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              PhosphorIconsFill.checkCircle,
                              color: _primaryEmerald,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Foto bukti terlampir: ${selectedPhotoPath!.split(RegExp(r"[/\\]")).last}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFF065F46),
                                  fontWeight: FontWeight.w500,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: const Text(
                    'Batal',
                    style: TextStyle(color: Color(0xFF64748B)),
                  ),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryEmerald,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Ya, Selesaikan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed == true && mounted) {
      try {
        await ref
            .read(errandFeedNotifierProvider.notifier)
            .completeErrand(
              errand.id,
              proofOfDeliveryPath: selectedPhotoPath,
            );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                selectedPhotoPath != null
                    ? 'Tugas "${errand.item}" diselesaikan dengan bukti foto POD!'
                    : 'Tugas "${errand.item}" berhasil diselesaikan!',
              ),
              backgroundColor: _primaryEmerald,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal menyelesaikan tugas: $e'),
              backgroundColor: const Color(0xFFDC2626),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  Future<void> _handleCancelErrand(ErrandModel errand) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFFECEEF2)),
          ),
          title: const Row(
            children: [
              Icon(PhosphorIconsBold.xCircle, color: Color(0xFFEF4444)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Batalkan Pesanan Titipan?',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'Apakah Anda yakin ingin membatalkan titipan "${errand.item}"? Pesanan akan dihapus dari feed komuter.',
            style: const TextStyle(fontSize: 13, color: Color(0xFF475569)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text(
                'Kembali',
                style: TextStyle(color: Color(0xFF64748B)),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Batalkan Titipan'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      try {
        await ref
            .read(errandFeedNotifierProvider.notifier)
            .deleteErrand(errand.id);

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Titipan "${errand.item}" berhasil dibatalkan.'),
            backgroundColor: _primaryEmerald,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membatalkan titipan: $e'),
            backgroundColor: const Color(0xFFDC2626),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Widget _buildRequesterCancelButton(ErrandModel errand) {
    if (errand.status != OrderStatus.open) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 6),
      child: OutlinedButton.icon(
        onPressed: () => _handleCancelErrand(errand),
        icon: const Icon(
          PhosphorIconsBold.trash,
          size: 15,
          color: Color(0xFFDC2626),
        ),
        label: const Text(
          'Batalkan Titipan Ini',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFFDC2626),
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: const Color(0xFFFEF2F2),
          side: const BorderSide(color: Color(0xFFFECACA)),
          padding: const EdgeInsets.symmetric(vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusFilterChips() {
    return Container(
      color: Colors.white,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 8),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        child: Row(
          children: StatusFilter.values.asMap().entries.map((entry) {
            final index = entry.key;
            final filter = entry.value;
            final isSelected = _selectedFilter == filter;
            return Padding(
              padding: EdgeInsets.only(
                right: index == StatusFilter.values.length - 1 ? 0 : 8,
              ),
              child: FilterChip(
                label: Text(filter.label),
                selected: isSelected,
                selectedColor: _matteBlack,
                showCheckmark: false,
                labelPadding:
                    const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                labelStyle: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: isSelected ? Colors.white : const Color(0xFF4B5563),
                ),
                backgroundColor: const Color(0xFFF8F9FB),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: isSelected ? _matteBlack : const Color(0xFFEDF0F4),
                  ),
                ),
                onSelected: (_) {
                  setState(() {
                    _selectedFilter = filter;
                  });
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTrackingBanner(ErrandModel errand) {
    String estimateText;
    IconData iconData;
    Color statusColor;

    switch (errand.status) {
      case OrderStatus.open:
        estimateText = 'Menunggu Runner mengambil pesanan';
        iconData = PhosphorIconsBold.hourglassMedium;
        statusColor = _primaryEmerald;
        break;
      case OrderStatus.accepted:
        final minutes = (errand.distanceKm * 15).round().clamp(5, 45);
        estimateText = 'Sedang diproses • Estimasi tiba ~$minutes menit';
        iconData = PhosphorIconsBold.moped;
        statusColor = const Color(0xFFD97706);
        break;
      case OrderStatus.completed:
        estimateText = 'Pesanan telah selesai diantar';
        iconData = PhosphorIconsFill.checkCircle;
        statusColor = const Color(0xFF4B5563);
        break;
    }

    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: statusColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(iconData, size: 16, color: statusColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              estimateText,
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRunnerActionButton(ErrandModel errand) {
    if (errand.status != OrderStatus.accepted) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 6),
      child: ElevatedButton.icon(
        onPressed: () => _handleCompleteErrand(errand),
        icon: const Icon(PhosphorIconsBold.checkCircle, size: 16),
        label: const Text(
          'Selesaikan Tugas',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryEmerald,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 11),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
      ),
    );
  }

  Widget _buildMyRequestsTab(
    List<ErrandModel> allErrands,
    String currentUserName, {
    String? currentUserId,
  }) {
    final myErrands = ErrandOrdersPage.filterMyRequests(
      allErrands,
      currentUserName: currentUserName,
      currentUserId: currentUserId,
    );

    final filtered = _filterErrands(myErrands);

    if (filtered.isEmpty) {
      return RefreshIndicator(
        color: _primaryEmerald,
        onRefresh: () =>
            ref.read(errandFeedNotifierProvider.notifier).loadErrands(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          children: [
            const SizedBox(height: 16),
            FadeSlideEntry(
              child: EmptyStateView(
                title: 'Belum Ada Permintaan',
                message: _selectedFilter == StatusFilter.all
                    ? 'Anda belum membuat pesanan titipan saat ini.'
                    : 'Tidak ada titipan dengan status "${_selectedFilter.label}".',
                icon: PhosphorIconsRegular.receipt,
                action: PrimaryButton(
                  label: 'Buat Titipan Baru',
                  icon: PhosphorIconsBold.plus,
                  color: _matteBlack,
                  onPressed: () {
                    Navigator.of(context).pushNamed(AppRoutes.createErrand);
                  },
                ),
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: _primaryEmerald,
      onRefresh: () =>
          ref.read(errandFeedNotifierProvider.notifier).loadErrands(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 6, bottom: 96),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final errand = filtered[index];
          return FadeSlideEntry.staggered(
            key: ValueKey('req_${errand.id}_$index'),
            index: index,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                children: [
                  ErrandCard(
                    errand: errand,
                    showAction: false,
                    onTap: () {
                      Navigator.of(context).pushNamed(
                        AppRoutes.detail,
                        arguments: errand,
                      );
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        _buildTrackingBanner(errand),
                        _buildRequesterCancelButton(errand),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRunnerTasksTab(
    List<ErrandModel> allErrands,
    String currentUserName, {
    String? currentUserId,
  }) {
    final runnerTasks = ErrandOrdersPage.filterRunnerTasks(
      allErrands,
      currentUserName: currentUserName,
      currentUserId: currentUserId,
    );

    final filtered = _filterErrands(runnerTasks);

    if (filtered.isEmpty) {
      return RefreshIndicator(
        color: _primaryEmerald,
        onRefresh: () =>
            ref.read(errandFeedNotifierProvider.notifier).loadErrands(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          children: [
            const SizedBox(height: 16),
            FadeSlideEntry(
              child: EmptyStateView(
                title: 'Belum Ada Tugas Belanja',
                message: _selectedFilter == StatusFilter.all
                    ? 'Anda belum mengambil tugas titipan sebagai Runner.'
                    : 'Tidak ada tugas dengan status "${_selectedFilter.label}".',
                icon: PhosphorIconsRegular.moped,
                action: PrimaryButton(
                  label: 'Cari Titipan Terdekat',
                  icon: PhosphorIconsBold.compass,
                  color: _matteBlack,
                  onPressed: () {
                    if (widget.onExploreFeed != null) {
                      widget.onExploreFeed!();
                    } else {
                      Navigator.of(context).pushNamed(AppRoutes.dashboard);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: _primaryEmerald,
      onRefresh: () =>
          ref.read(errandFeedNotifierProvider.notifier).loadErrands(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 6, bottom: 96),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final errand = filtered[index];
          return FadeSlideEntry.staggered(
            key: ValueKey('task_${errand.id}_$index'),
            index: index,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                children: [
                  ErrandCard(
                    errand: errand,
                    showAction: errand.status == OrderStatus.open,
                    onAccept: () {
                      ref
                          .read(errandFeedNotifierProvider.notifier)
                          .acceptErrand(errand.id);
                    },
                    onTap: () {
                      Navigator.of(context).pushNamed(
                        AppRoutes.detail,
                        arguments: errand,
                      );
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        _buildTrackingBanner(errand),
                        _buildRunnerActionButton(errand),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final errandFeedAsync = ref.watch(errandFeedNotifierProvider);
    final currentUser = AuthService.instance.currentUser;
    final currentUserName = currentUser?.name ?? 'Muhammad Naufal Fahrel';
    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // 1. Standardized Curved Emerald Atmospheric Header + Frosted Switcher
          EmeraldStageHeader(
            padding: EdgeInsets.fromLTRB(16, topInset + 12, 16, 16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 650),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.24),
                            ),
                          ),
                          child: const Icon(
                            PhosphorIconsBold.receipt,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 11),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Manajemen Pesanan',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: -0.25,
                                ),
                              ),
                              SizedBox(height: 1),
                              Text(
                                'Pantau permintaan & tugas antar komuter',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 11.5,
                                  color: Color(0xFFD1FAE5),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        FrostedCircleIcon(
                          icon: PhosphorIconsBold.arrowsClockwise,
                          tooltip: 'Muat Ulang Pesanan',
                          size: 38,
                          onPressed: () {
                            ref
                                .read(errandFeedNotifierProvider.notifier)
                                .loadErrands();
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Frosted Dual-Mode Tab Switcher (matching Homepage's stage switcher)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: SizedBox(
                        height: 40,
                        child: TabBar(
                          controller: _tabController,
                          indicatorSize: TabBarIndicatorSize.tab,
                          indicator: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          labelColor: Colors.white,
                          unselectedLabelColor:
                              Colors.white.withValues(alpha: 0.78),
                          dividerColor: Colors.transparent,
                          labelPadding:
                              const EdgeInsets.symmetric(horizontal: 6),
                          labelStyle: const TextStyle(
                            fontFamily: 'Roboto',
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                          ),
                          unselectedLabelStyle: const TextStyle(
                            fontFamily: 'Roboto',
                            fontWeight: FontWeight.w500,
                            fontSize: 11.5,
                          ),
                          tabs: const [
                            Tab(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(PhosphorIconsBold.receipt, size: 14),
                                  SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      'Permintaan Saya',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Tab(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(PhosphorIconsBold.moped, size: 14),
                                  SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      'Tugas Belanja / Antar',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 2. Clean White Lower Canvas (Status Filter Chips + Orders Feed)
          Expanded(
            child: ResponsiveContainer(
              maxWidth: 650,
              child: Column(
                children: [
                  _buildStatusFilterChips(),
                  Expanded(
                    child: errandFeedAsync.when(
                      loading: () => const LoadingStateView(
                        message: 'Memuat daftar pesanan titipan...',
                        color: _primaryEmerald,
                      ),
                      error: (err, _) => ErrorStateView(
                        title: 'Gagal Memuat Pesanan',
                        message: err.toString(),
                        onRetry: () => ref
                            .read(errandFeedNotifierProvider.notifier)
                            .loadErrands(),
                      ),
                      data: (errands) {
                        return TabBarView(
                          controller: _tabController,
                          children: [
                            _buildMyRequestsTab(
                              errands,
                              currentUserName,
                              currentUserId: currentUser?.id,
                            ),
                            _buildRunnerTasksTab(
                              errands,
                              currentUserName,
                              currentUserId: currentUser?.id,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
