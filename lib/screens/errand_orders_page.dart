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
import '../theme/app_design_tokens.dart';
import '../widgets/errand_card.dart';
import '../widgets/location_map_picker.dart';
import '../widgets/location_verification_card.dart';
import '../widgets/motion_graphics.dart';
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
              backgroundColor: AppDesignTokens.surfaceWhite,
              elevation: 0,
              shape: const RoundedRectangleBorder(
                borderRadius: AppDesignTokens.borderRadiusCard,
              ),
              title: Row(
                children: [
                  const Icon(
                    PhosphorIconsBold.checkCircle,
                    color: AppDesignTokens.primaryEmerald,
                  ),
                  const SizedBox(width: AppDesignTokens.spaceSm),
                  Expanded(
                    child: Text(
                      'Selesaikan Tugas?',
                      style: AppDesignTokens.title(
                        color: AppDesignTokens.inkStrong,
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
                      style: AppDesignTokens.body(
                        color: AppDesignTokens.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: AppDesignTokens.cardPadding),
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
                      onOpenMapPressed: () async {
                        final geo = ref.read(geoLocationServiceProvider);
                        final picked = await showLocationMapPicker(
                          context,
                          title: 'Verifikasi Posisi di Peta',
                          initialCoordinates: LocationVerificationCard
                              .resolveInitialMapCenter(
                            errand,
                            checkedLocation,
                          ),
                          previewMarkers: LocationVerificationCard
                              .buildRoutePreviewMarkers(errand),
                          confirmLabel: 'Gunakan Posisi Ini',
                          geoService: geo,
                        );
                        if (picked == null || !context.mounted) return;
                        setDialogState(() {
                          checkedLocation = picked;
                          isCheckingLocation = false;
                          locationCheckError = null;
                        });
                      },
                    ),
                    const SizedBox(height: AppDesignTokens.cardPadding),
                    Text(
                      'Bukti Foto Serah Terima (Kamera POD):',
                      style: AppDesignTokens.sm(
                        color: AppDesignTokens.inkPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppDesignTokens.spaceSm),
                    if (permissionError != null)
                      Container(
                        padding: const EdgeInsets.all(AppDesignTokens.spaceSm),
                        margin: const EdgeInsets.only(
                          bottom: AppDesignTokens.spaceSm,
                        ),
                        decoration: const BoxDecoration(
                          color: AppDesignTokens.dangerBg,
                          borderRadius: AppDesignTokens.borderRadiusSm,
                        ),
                        child: Text(
                          permissionError!,
                          style: AppDesignTokens.xs(
                            color: AppDesignTokens.dangerText,
                          ),
                        ),
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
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
                            label: const Text(
                              'Kamera',
                              style: TextStyle(
                                fontFamily: AppDesignTokens.fontFamily,
                                fontSize: AppDesignTokens.fontSizeSm,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppDesignTokens.surfaceMuted,
                              foregroundColor: AppDesignTokens.inkPrimary,
                              elevation: 0,
                              shadowColor: Colors.transparent,
                              shape: const RoundedRectangleBorder(
                                borderRadius: AppDesignTokens.borderRadiusSm,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppDesignTokens.spaceSm),
                        Expanded(
                          child: ElevatedButton.icon(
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
                            label: const Text(
                              'Galeri',
                              style: TextStyle(
                                fontFamily: AppDesignTokens.fontFamily,
                                fontSize: AppDesignTokens.fontSizeSm,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppDesignTokens.surfaceMuted,
                              foregroundColor: AppDesignTokens.inkPrimary,
                              elevation: 0,
                              shadowColor: Colors.transparent,
                              shape: const RoundedRectangleBorder(
                                borderRadius: AppDesignTokens.borderRadiusSm,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (selectedPhotoPath != null) ...[
                      const SizedBox(height: AppDesignTokens.spaceMd),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDesignTokens.spaceMd,
                          vertical: AppDesignTokens.spaceSm,
                        ),
                        decoration: const BoxDecoration(
                          color: AppDesignTokens.emeraldSoftBg,
                          borderRadius: AppDesignTokens.borderRadiusSm,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              PhosphorIconsFill.checkCircle,
                              color: AppDesignTokens.primaryEmerald,
                              size: 16,
                            ),
                            const SizedBox(width: AppDesignTokens.spaceSm),
                            Expanded(
                              child: Text(
                                'Foto bukti terlampir: ${selectedPhotoPath!.split(RegExp(r"[/\\]")).last}',
                                style: AppDesignTokens.xs(
                                  color: AppDesignTokens.emeraldDark,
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
                    style: TextStyle(color: AppDesignTokens.inkMuted),
                  ),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppDesignTokens.primaryEmerald,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppDesignTokens.borderRadiusPill,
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
              backgroundColor: AppDesignTokens.primaryEmerald,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal menyelesaikan tugas: $e'),
              backgroundColor: AppDesignTokens.dangerText,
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
          backgroundColor: AppDesignTokens.surfaceWhite,
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: AppDesignTokens.borderRadiusCard,
          ),
          title: Row(
            children: [
              const Icon(PhosphorIconsBold.xCircle, color: AppDesignTokens.dangerText),
              const SizedBox(width: AppDesignTokens.spaceSm),
              Expanded(
                child: Text(
                  'Batalkan Pesanan Titipan?',
                  style: AppDesignTokens.subhead(
                    color: AppDesignTokens.inkStrong,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'Apakah Anda yakin ingin membatalkan titipan "${errand.item}"? Pesanan akan dihapus dari feed komuter.',
            style: AppDesignTokens.sm(color: AppDesignTokens.inkSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text(
                'Kembali',
                style: TextStyle(color: AppDesignTokens.inkMuted),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppDesignTokens.dangerText,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: const RoundedRectangleBorder(
                  borderRadius: AppDesignTokens.borderRadiusPill,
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
            backgroundColor: AppDesignTokens.primaryEmerald,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membatalkan titipan: $e'),
            backgroundColor: AppDesignTokens.dangerText,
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
      margin: const EdgeInsets.only(top: AppDesignTokens.spaceSm),
      child: ElevatedButton.icon(
        onPressed: () => _handleCancelErrand(errand),
        icon: const Icon(
          PhosphorIconsBold.trash,
          size: 15,
          color: AppDesignTokens.dangerText,
        ),
        label: Text(
          'Batalkan Titipan Ini',
          style: AppDesignTokens.sm(
            color: AppDesignTokens.dangerText,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppDesignTokens.dangerBg,
          foregroundColor: AppDesignTokens.dangerText,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: AppDesignTokens.spaceMd),
          shape: const RoundedRectangleBorder(
            borderRadius: AppDesignTokens.borderRadiusPill,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusFilterChips() {
    return Container(
      color: AppDesignTokens.scaffoldBg,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        0,
        AppDesignTokens.spaceMd,
        0,
        AppDesignTokens.spaceSm,
      ),
      child: SingleChildScrollView(
        padding: AppDesignTokens.pageHorizontalInsets,
        scrollDirection: Axis.horizontal,
        child: Row(
          children: StatusFilter.values.asMap().entries.map((entry) {
            final index = entry.key;
            final filter = entry.value;
            final isSelected = _selectedFilter == filter;
            return Padding(
              padding: EdgeInsets.only(
                right: index == StatusFilter.values.length - 1
                    ? 0
                    : AppDesignTokens.spaceSm,
              ),
              child: FilterChip(
                label: Text(filter.label),
                selected: isSelected,
                selectedColor: AppDesignTokens.primaryEmerald,
                showCheckmark: false,
                labelPadding: const EdgeInsets.symmetric(
                  horizontal: AppDesignTokens.spaceXs,
                  vertical: 0,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDesignTokens.spaceSm,
                  vertical: 2,
                ),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                labelStyle: AppDesignTokens.xs(
                  color: isSelected ? Colors.white : AppDesignTokens.inkPrimary,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                ),
                backgroundColor: AppDesignTokens.surfaceWhite,
                side: BorderSide(
                  color: isSelected
                      ? AppDesignTokens.primaryEmerald
                      : AppDesignTokens.hairlineBorder,
                ),
                shape: const RoundedRectangleBorder(
                  borderRadius: AppDesignTokens.borderRadiusPill,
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
    final bool isAccepted = errand.status == OrderStatus.accepted;
    String estimateText;
    IconData iconData;
    Color statusColor;

    switch (errand.status) {
      case OrderStatus.open:
        estimateText = 'Menunggu Runner mengambil pesanan';
        iconData = PhosphorIconsBold.hourglassMedium;
        statusColor = AppDesignTokens.secondaryTeal;
        break;
      case OrderStatus.accepted:
        final minutes = (errand.distanceKm * 15).round().clamp(5, 45);
        estimateText = 'Dalam Perjalanan • Estimasi tiba ~$minutes menit';
        iconData = PhosphorIconsBold.moped;
        statusColor = Colors.white;
        break;
      case OrderStatus.completed:
        estimateText = 'Pesanan telah selesai diantar';
        iconData = PhosphorIconsFill.checkCircle;
        statusColor = AppDesignTokens.primaryEmerald;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(
        top: AppDesignTokens.spaceSm,
        bottom: AppDesignTokens.spaceXs,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDesignTokens.spaceMd,
        vertical: AppDesignTokens.spaceSm,
      ),
      decoration: BoxDecoration(
        gradient: isAccepted ? AppDesignTokens.brandHeroGradient : null,
        color: isAccepted
            ? null
            : (errand.status == OrderStatus.open
                ? AppDesignTokens.secondarySoft
                : AppDesignTokens.emeraldSoftBg),
        borderRadius: AppDesignTokens.borderRadiusDefault,
        border: isAccepted
            ? null
            : Border.all(color: statusColor.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(iconData, size: 16, color: statusColor),
          const SizedBox(width: AppDesignTokens.spaceSm),
          Expanded(
            child: Text(
              estimateText,
              style: AppDesignTokens.sm(
                color: statusColor,
                fontWeight: FontWeight.w700,
                tabular: true,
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
      margin: const EdgeInsets.only(top: AppDesignTokens.spaceSm),
      child: ElevatedButton.icon(
        onPressed: () => _handleCompleteErrand(errand),
        icon: const Icon(PhosphorIconsBold.checkCircle, size: 16),
        label: const Text(
          'Selesaikan Tugas',
          style: TextStyle(
            fontFamily: AppDesignTokens.fontFamily,
            fontSize: AppDesignTokens.fontSizeBody,
            fontWeight: FontWeight.w700,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppDesignTokens.primaryEmerald,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: AppDesignTokens.spaceMd),
          shape: const RoundedRectangleBorder(
            borderRadius: AppDesignTokens.borderRadiusPill,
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
        color: AppDesignTokens.primaryEmerald,
        onRefresh: () =>
            ref.read(errandFeedNotifierProvider.notifier).loadErrands(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppDesignTokens.sectionSpacingLg),
          children: [
            const SizedBox(height: AppDesignTokens.cardPadding),
            KineticPopEntry(
              index: 0,
              child: EmptyStateView(
                title: 'Belum Ada Permintaan',
                message: _selectedFilter == StatusFilter.all
                    ? 'Anda belum membuat pesanan titipan saat ini.'
                    : 'Tidak ada titipan dengan status "${_selectedFilter.label}".',
                icon: PhosphorIconsRegular.receipt,
                action: PrimaryButton(
                  label: 'Buat Titipan Baru',
                  icon: PhosphorIconsBold.plus,
                  onPressed: () {
                    Navigator.of(context).pushNamed(AppRoutes.createErrand);
                  },
                ),
              ),
            ),
            const SizedBox(height: AppDesignTokens.space3xl),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppDesignTokens.primaryEmerald,
      onRefresh: () =>
          ref.read(errandFeedNotifierProvider.notifier).loadErrands(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(
          top: AppDesignTokens.spaceSm,
          bottom: AppDesignTokens.spaceDockClearance,
        ),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final errand = filtered[index];
          return KineticPopEntry(
            key: ValueKey('req_${errand.id}_$index'),
            index: index,
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppDesignTokens.spaceSm),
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
                    padding: AppDesignTokens.pageHorizontalInsets,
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
        color: AppDesignTokens.primaryEmerald,
        onRefresh: () =>
            ref.read(errandFeedNotifierProvider.notifier).loadErrands(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppDesignTokens.sectionSpacingLg),
          children: [
            const SizedBox(height: AppDesignTokens.cardPadding),
            KineticPopEntry(
              index: 0,
              child: EmptyStateView(
                title: 'Belum Ada Tugas Belanja',
                message: _selectedFilter == StatusFilter.all
                    ? 'Anda belum mengambil tugas titipan sebagai Runner.'
                    : 'Tidak ada tugas dengan status "${_selectedFilter.label}".',
                icon: PhosphorIconsRegular.moped,
                action: PrimaryButton(
                  label: 'Cari Titipan Terdekat',
                  icon: PhosphorIconsBold.compass,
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
            const SizedBox(height: AppDesignTokens.space3xl),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppDesignTokens.primaryEmerald,
      onRefresh: () =>
          ref.read(errandFeedNotifierProvider.notifier).loadErrands(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(
          top: AppDesignTokens.spaceSm,
          bottom: AppDesignTokens.spaceDockClearance,
        ),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final errand = filtered[index];
          return KineticPopEntry(
            key: ValueKey('task_${errand.id}_$index'),
            index: index,
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppDesignTokens.spaceSm),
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
                    padding: AppDesignTokens.pageHorizontalInsets,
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

    return Scaffold(
      backgroundColor: AppDesignTokens.scaffoldBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // 1. Flat Header + Pill Dual-Tab Switcher
            Container(
              color: AppDesignTokens.scaffoldBg,
              padding: const EdgeInsets.fromLTRB(
                AppDesignTokens.pageMargin,
                AppDesignTokens.spaceMd,
                AppDesignTokens.pageMargin,
                AppDesignTokens.spaceSm,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: ResponsiveContainer.standardMaxWidth,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Manajemen Pesanan',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppDesignTokens.headline(
                                  color: AppDesignTokens.inkPrimary,
                                  fontWeight: FontWeight.w700,
                                  tabular: false,
                                ),
                              ),
                              Text(
                                'Pantau permintaan & tugas antar komuter',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppDesignTokens.xs(
                                  color: AppDesignTokens.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppDesignTokens.spaceSm),
                        ElasticTapScale(
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRoutes.createErrand),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDesignTokens.spaceMd,
                              vertical: AppDesignTokens.spaceSm,
                            ),
                            decoration: const BoxDecoration(
                              color: AppDesignTokens.primaryEmerald,
                              borderRadius: AppDesignTokens.borderRadiusPill,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  PhosphorIconsBold.plus,
                                  size: 14,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: AppDesignTokens.spaceXs),
                                Text(
                                  'Baru',
                                  style: AppDesignTokens.xs(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: AppDesignTokens.spaceXs),
                        Tooltip(
                          message: 'Muat Ulang Pesanan',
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

                    // Pill Dual-Tab Switcher
                    Container(
                      padding: const EdgeInsets.all(AppDesignTokens.spaceXs),
                      decoration: BoxDecoration(
                        color: AppDesignTokens.surfaceWhite,
                        borderRadius: AppDesignTokens.borderRadiusPill,
                        border: AppDesignTokens.flatHairline(),
                      ),
                      child: SizedBox(
                        height: 40,
                        child: TabBar(
                          controller: _tabController,
                          indicatorSize: TabBarIndicatorSize.tab,
                          indicator: const BoxDecoration(
                            color: AppDesignTokens.primaryEmerald,
                            borderRadius: AppDesignTokens.borderRadiusPill,
                          ),
                          labelColor: Colors.white,
                          unselectedLabelColor: AppDesignTokens.inkMuted,
                          dividerColor: Colors.transparent,
                          labelPadding: const EdgeInsets.symmetric(
                            horizontal: AppDesignTokens.spaceSm,
                          ),
                          labelStyle: AppDesignTokens.xs(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                          unselectedLabelStyle: AppDesignTokens.xs(
                            color: AppDesignTokens.inkMuted,
                            fontWeight: FontWeight.w600,
                          ),
                          tabs: const [
                            Tab(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(PhosphorIconsBold.receipt, size: 14),
                                  SizedBox(width: AppDesignTokens.spaceXs),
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
                                  SizedBox(width: AppDesignTokens.spaceXs),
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

            // 2. Status Filter Chips + Orders Feed
            Expanded(
              child: ResponsiveContainer(
                maxWidth: ResponsiveContainer.standardMaxWidth,
                child: Column(
                  children: [
                    _buildStatusFilterChips(),
                    Expanded(
                      child: errandFeedAsync.when(
                        loading: () => const LoadingStateView(
                          message: 'Memuat daftar pesanan titipan...',
                          color: AppDesignTokens.primaryEmerald,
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
      ),
    );
  }
}
