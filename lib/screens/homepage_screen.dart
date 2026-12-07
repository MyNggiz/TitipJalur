import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../controllers/errand_feed_notifier.dart';
import '../models/errand_model.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../theme/app_design_tokens.dart';
import '../widgets/bento_motion.dart';
import '../widgets/emerald_stage_header.dart';
import '../widgets/fade_slide_entry.dart';
import '../widgets/responsive_container.dart';

class HomepageScreen extends ConsumerStatefulWidget {
  const HomepageScreen({
    super.key,
    this.onExploreFeed,
    this.isActive = true,
  });

  /// Optional callback to switch to feed tab in bottom navigation
  final VoidCallback? onExploreFeed;

  /// Whether Home is currently the active tab inside [MainShellScreen]
  final bool isActive;

  @override
  ConsumerState<HomepageScreen> createState() => _HomepageScreenState();
}

class _HomepageScreenState extends ConsumerState<HomepageScreen> {
  int _activeStepIndex = 0;
  int _activeAnalyticsMode = 0; // 0 = Pemohon, 1 = Runner

  static const List<_TutorialStepData> _tutorialSteps = [
    _TutorialStepData(
      stepNumber: 1,
      shortTab: '1. Pesan',
      title: 'Ketik Pesanan Anda',
      summary: 'Tulis barang, lokasi jemput & tip sukarela.',
      description:
          'Pilih kategori cepat dari kantin, fotokopi, kafe, atau apotek lalu tentukan tip untuk teman komutermu.',
    ),
    _TutorialStepData(
      stepNumber: 2,
      shortTab: '2. Rute',
      title: 'Temukan Komuter Searah',
      summary: 'Cocokkan radius pengantaran di feed.',
      description:
          'Permintaan tampil kepada mahasiswa yang melintasi lokasi jemput menuju gedung atau asrama tujuanmu.',
    ),
    _TutorialStepData(
      stepNumber: 3,
      shortTab: '3. Terima',
      title: 'Terima Barang & Serahkan Tip',
      summary: 'Verifikasi aman di titik temu.',
      description:
          'Runner menyerahkan barang sesuai titik temu beserta bukti antar, lalu pesanan ditandai selesai.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    final userName =
        (user?.name != null && user!.name.isNotEmpty) ? user.name : 'Mahasiswa';
    final userInitial = userName.isNotEmpty ? userName[0].toUpperCase() : 'M';
    final feedState = ref.watch(errandFeedNotifierProvider);
    final errands = feedState.valueOrNull ?? [];
    final openCount =
        errands.where((e) => e.status == OrderStatus.open).length;
    final acceptedCount =
        errands.where((e) => e.status == OrderStatus.accepted).length;
    final completedCount =
        errands.where((e) => e.status == OrderStatus.completed).length;

    final chartPoints = _activeAnalyticsMode == 0
        ? [
            SparklineDataPoint(
              label: 'Sen',
              value: 4,
              headline: '4 Titipan',
              badgeText: '+8%',
            ),
            SparklineDataPoint(
              label: 'Sel',
              value: 7,
              headline: '7 Titipan',
              badgeText: '+14%',
            ),
            SparklineDataPoint(
              label: 'Rab',
              value: 6,
              headline: '6 Titipan',
              badgeText: '+11%',
            ),
            SparklineDataPoint(
              label: 'Kam',
              value: (openCount > 0 ? openCount + 4 : 9).toDouble(),
              headline: '${openCount > 0 ? openCount + 4 : 9} Titipan',
              badgeText: '+24%',
            ),
            SparklineDataPoint(
              label: 'Jum',
              value: 8,
              headline: '8 Titipan',
              badgeText: '+19%',
            ),
            SparklineDataPoint(
              label: 'Sab',
              value: 11,
              headline: '11 Titipan',
              badgeText: '+31%',
            ),
          ]
        : [
            SparklineDataPoint(
              label: 'Sen',
              value: 18,
              headline: 'Rp 18.000',
              badgeText: '3 Antar',
            ),
            SparklineDataPoint(
              label: 'Sel',
              value: 24,
              headline: 'Rp 24.000',
              badgeText: '4 Antar',
            ),
            SparklineDataPoint(
              label: 'Rab',
              value: 21,
              headline: 'Rp 21.000',
              badgeText: '3 Antar',
            ),
            SparklineDataPoint(
              label: 'Kam',
              value: (32 + acceptedCount * 5 + completedCount * 4).toDouble(),
              headline: 'Rp ${32 + acceptedCount * 5 + completedCount * 4}.000',
              badgeText: '+22%',
            ),
            SparklineDataPoint(
              label: 'Jum',
              value: 29,
              headline: 'Rp 29.000',
              badgeText: '5 Antar',
            ),
            SparklineDataPoint(
              label: 'Sab',
              value: 38,
              headline: 'Rp 38.000',
              badgeText: '6 Antar',
            ),
          ];

    return Scaffold(
      backgroundColor: AppDesignTokens.surfaceWhite,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Curved Emerald Atmospheric Stage (scrolls naturally, not locked)
            EmeraldStageHeader(
              child: ResponsiveContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Inline user greeting & frosted notification button
                    FadeSlideEntry.staggered(
                      index: 0,
                      child: _buildStageHeaderBar(
                        context,
                        userName,
                        userInitial,
                      ),
                    ),
                    const SizedBox(height: AppDesignTokens.spaceLg),

                    // Frosted dual-mode segmented switcher (matching reference Income|Expenses)
                    FadeSlideEntry.staggered(
                      index: 1,
                      child: Container(
                        padding: const EdgeInsets.all(AppDesignTokens.spaceXs),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: AppDesignTokens.borderRadiusPill,
                        ),
                        child: Row(
                          children: [
                            _buildStageToggleChip(
                              label: 'Aktivitas Titipan',
                              icon: PhosphorIconsBold.shoppingBagOpen,
                              isSelected: _activeAnalyticsMode == 0,
                              onTap: () =>
                                  setState(() => _activeAnalyticsMode = 0),
                            ),
                            _buildStageToggleChip(
                              label: 'Tip Komuter',
                              icon: PhosphorIconsBold.moped,
                              isSelected: _activeAnalyticsMode == 1,
                              onTap: () =>
                                  setState(() => _activeAnalyticsMode = 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDesignTokens.spaceLg),

                    // Growth pill + Hero Title + Large Tabular Readout + Feed shortcut
                    FadeSlideEntry.staggered(
                      index: 1,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppDesignTokens.spaceMd,
                                    vertical: AppDesignTokens.spaceXs,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        Colors.white.withValues(alpha: 0.16),
                                    borderRadius:
                                        AppDesignTokens.borderRadiusPill,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        PhosphorIconsBold.trendUp,
                                        color: Color(0xFFA7F3D0),
                                        size: 13,
                                      ),
                                      const SizedBox(
                                        width: AppDesignTokens.spaceXs,
                                      ),
                                      Flexible(
                                        child: Text(
                                          'Kampus Nol Emisi • ~12 Mnt',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppDesignTokens.xs(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(
                                  height: AppDesignTokens.spaceSm,
                                ),
                                KineticTextReveal(
                                  text: _activeAnalyticsMode == 0
                                      ? '${openCount > 0 ? openCount : 6} Titipan'
                                      : 'Rp ${(82 + completedCount * 6)}.000',
                                  mutedColor: const Color(0xFFA7F3D0),
                                  style: AppDesignTokens.display(
                                    color: Colors.white,
                                    letterSpacing: -0.8,
                                  ),
                                ),
                                const SizedBox(height: AppDesignTokens.spaceXs),
                                Text(
                                  'Titip Jalur: Nol Emisi, Hemat Waktu',
                                  style: AppDesignTokens.sm(
                                    color: const Color(0xFFD1FAE5),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppDesignTokens.spaceMd),
                          FrostedCircleIcon(
                            icon: PhosphorIconsBold.compass,
                            tooltip: 'Buka Feed Rute',
                            size: 40,
                            onPressed: () {
                              if (widget.onExploreFeed != null) {
                                widget.onExploreFeed!();
                              } else {
                                Navigator.of(context)
                                    .pushNamed(AppRoutes.dashboard);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDesignTokens.spaceMd),

                    // Interactive Area Sparkline Chart + Matte Black Floating Tooltip
                    FadeSlideEntry.staggered(
                      index: 2,
                      child: ActivitySparklineChart(
                        key: ValueKey('chart_$_activeAnalyticsMode'),
                        points: chartPoints,
                        initialSelectedIndex: 3,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 2. Clean White Lower Canvas (Cara Kerja -> Categories -> Live Stats)
            ResponsiveContainer(
              padding: const EdgeInsets.fromLTRB(
                AppDesignTokens.pageMargin,
                AppDesignTokens.sectionSpacing,
                AppDesignTokens.pageMargin,
                AppDesignTokens.space3xl * 3,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section A: Cara Kerja TitipJalur (positioned ABOVE Mau Titip Apa)
                  FadeSlideEntry.staggered(
                    index: 2,
                    child: _buildTutorialSection(context),
                  ),
                  const SizedBox(height: AppDesignTokens.sectionSpacingLg),

                  // Section B: Mau Titip Apa Hari Ini? (Compact 1.5s Auto Carousel)
                  FadeSlideEntry.staggered(
                    index: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildQuickActionsHeader(context),
                        const SizedBox(height: AppDesignTokens.spaceMd),
                        _QuickCategoryCarousel(
                          isActive: widget.isActive,
                          onSelectCategory: (categoryKey) {
                            Navigator.of(context).pushNamed(
                              AppRoutes.createErrand,
                              arguments: categoryKey,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDesignTokens.sectionSpacingLg),

                  // Section C: Ringkasan Ekosistem Kampus
                  FadeSlideEntry.staggered(
                    index: 4,
                    child: _buildLiveStatsSection(context, feedState),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: BentoPressScale(
        pressedScale: 0.96,
        child: FloatingActionButton.extended(
          heroTag: 'homepage_create_errand_fab',
          tooltip: 'Buat pesanan titipan baru',
          onPressed: () =>
              Navigator.of(context).pushNamed(AppRoutes.createErrand),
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
            style: AppDesignTokens.sm(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStageHeaderBar(
    BuildContext context,
    String userName,
    String userInitial,
  ) {
    return Row(
      children: [
        Hero(
          tag: 'titipjalur_logo',
          child: ClipRRect(
            borderRadius: AppDesignTokens.borderRadiusSm,
            child: SizedBox(
              width: 36,
              height: 36,
              child: Image.asset(
                'assets/images/logo_titipjalur.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.white.withValues(alpha: 0.18),
                  child: Text(
                    userInitial,
                    style: AppDesignTokens.subhead(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppDesignTokens.spaceMd),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              KineticTextReveal(
                text: 'Halo, $userName',
                mutedColor: const Color(0xFFA7F3D0),
                style: AppDesignTokens.subhead(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppDesignTokens.spaceXs),
              Row(
                children: [
                  Container(
                    width: 6.5,
                    height: 6.5,
                    decoration: const BoxDecoration(
                      color: Color(0xFF6EE7B7),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppDesignTokens.spaceSm),
                  Text(
                    'Komuter Siap Bantu',
                    style: AppDesignTokens.xs(
                      color: const Color(0xFFD1FAE5),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        FrostedCircleIcon(
          icon: PhosphorIconsRegular.bell,
          tooltip: 'Notifikasi',
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Belum ada notifikasi baru.'),
                duration: Duration(seconds: 2),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildStageToggleChip({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: BentoCurves.expoOut,
          padding: const EdgeInsets.symmetric(
            vertical: AppDesignTokens.spaceSm,
            horizontal: AppDesignTokens.spaceMd,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? Colors.white.withValues(alpha: 0.22)
                : Colors.transparent,
            borderRadius: AppDesignTokens.borderRadiusPill,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: Colors.white),
              const SizedBox(width: AppDesignTokens.spaceSm),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppDesignTokens.sm(
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: Colors.white.withValues(alpha: isSelected ? 1.0 : 0.8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- SECTION A: COMPACT SEGMENTED TUTORIAL ---
  Widget _buildTutorialSection(BuildContext context) {
    final activeStep = _tutorialSteps[_activeStepIndex];

    return Container(
      padding: AppDesignTokens.cardInsets,
      decoration: const BoxDecoration(
        color: AppDesignTokens.surfaceSubtle,
        borderRadius: AppDesignTokens.borderRadiusCard,
        boxShadow: AppDesignTokens.shadowCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      PhosphorIconsBold.bookOpenText,
                      color: AppDesignTokens.primaryEmerald,
                      size: 18,
                    ),
                    const SizedBox(width: AppDesignTokens.spaceSm),
                    Flexible(
                      child: Text(
                        'Cara Kerja TitipJalur',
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
              InkWell(
                onTap: () => _showP2PExplanationDialog(context),
                borderRadius: AppDesignTokens.borderRadiusSm,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDesignTokens.spaceSm,
                    vertical: AppDesignTokens.spaceXs,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Info P2P',
                        style: AppDesignTokens.xs(
                          fontWeight: FontWeight.w600,
                          color: AppDesignTokens.primaryEmerald,
                        ),
                      ),
                      const SizedBox(width: AppDesignTokens.spaceXs),
                      const Icon(
                        PhosphorIconsBold.arrowRight,
                        size: 13,
                        color: AppDesignTokens.primaryEmerald,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDesignTokens.spaceMd),

          // CollectUI segmented pills with emerald active contrast
          Container(
            padding: const EdgeInsets.all(AppDesignTokens.spaceXs),
            decoration: const BoxDecoration(
              color: AppDesignTokens.surfaceMuted,
              borderRadius: AppDesignTokens.borderRadiusSm,
            ),
            child: Row(
              children: List.generate(_tutorialSteps.length, (index) {
                final step = _tutorialSteps[index];
                final isSelected = index == _activeStepIndex;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _activeStepIndex = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: BentoCurves.expoOut,
                      padding: const EdgeInsets.symmetric(
                        vertical: AppDesignTokens.spaceSm,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppDesignTokens.primaryEmerald
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(
                          AppDesignTokens.spaceSm,
                        ),
                      ),
                      child: Text(
                        step.shortTab,
                        textAlign: TextAlign.center,
                        style: AppDesignTokens.xs(
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : AppDesignTokens.inkMuted,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: AppDesignTokens.spaceMd),

          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: BentoCurves.expoOut,
            child: Column(
              key: ValueKey(activeStep.stepNumber),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activeStep.title,
                  style: AppDesignTokens.body(
                    fontWeight: FontWeight.w700,
                    color: AppDesignTokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: AppDesignTokens.spaceXs),
                Text(
                  activeStep.description,
                  style: AppDesignTokens.sm(
                    color: AppDesignTokens.inkTertiary,
                    height: AppDesignTokens.lineHeightBody,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- SECTION B: COMPACT MOVING CATEGORY CAROUSEL ---
  Widget _buildQuickActionsHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mau Titip Apa Hari Ini?',
                style: AppDesignTokens.title(
                  color: AppDesignTokens.inkPrimary,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: AppDesignTokens.spaceXs),
              Text(
                'Pilih kategori cepat untuk membuat permintaan titip',
                style: AppDesignTokens.sm(
                  color: AppDesignTokens.inkMuted,
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: () {
            if (widget.onExploreFeed != null) {
              widget.onExploreFeed!();
            } else {
              Navigator.of(context).pushNamed(AppRoutes.dashboard);
            }
          },
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDesignTokens.spaceSm,
              vertical: AppDesignTokens.spaceXs,
            ),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            'Lihat Semua',
            style: AppDesignTokens.sm(
              fontWeight: FontWeight.w600,
              color: AppDesignTokens.inkMuted,
            ),
          ),
        ),
      ],
    );
  }

  // --- SECTION C: LIVE STATS KAMPUS ---
  Widget _buildLiveStatsSection(
    BuildContext context,
    AsyncValue<List<ErrandModel>> feedState,
  ) {
    final errands = feedState.valueOrNull ?? [];
    final activeCount =
        errands.where((e) => e.status == OrderStatus.open).length;
    final displayActive = activeCount > 0 ? '$activeCount Titipan' : '5 Titipan';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ringkasan Ekosistem Kampus',
          style: AppDesignTokens.subhead(
            fontWeight: FontWeight.w700,
            color: AppDesignTokens.inkPrimary,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: AppDesignTokens.spaceMd),
        Row(
          children: [
            Expanded(
              child: BentoPressScale(
                pressedScale: 0.96,
                onTap: () {
                  if (widget.onExploreFeed != null) {
                    widget.onExploreFeed!();
                  } else {
                    Navigator.of(context).pushNamed(AppRoutes.dashboard);
                  }
                },
                child: _buildMetricCard(
                  title: 'Titipan Aktif',
                  value: displayActive,
                  icon: PhosphorIconsBold.package,
                ),
              ),
            ),
            const SizedBox(width: AppDesignTokens.spaceSm),
            Expanded(
              child: _buildMetricCard(
                title: 'Waktu Antar',
                value: '~12 Menit',
                icon: PhosphorIconsBold.clock,
              ),
            ),
            const SizedBox(width: AppDesignTokens.spaceSm),
            Expanded(
              child: _buildMetricCard(
                title: 'Emisi Karbon',
                value: '0 kg CO2',
                icon: PhosphorIconsBold.leaf,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppDesignTokens.spaceMd),
      decoration: const BoxDecoration(
        color: AppDesignTokens.surfaceSubtle,
        borderRadius: AppDesignTokens.borderRadiusMd,
        boxShadow: AppDesignTokens.shadowAmbientSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppDesignTokens.xs(
                    fontWeight: FontWeight.w500,
                    color: AppDesignTokens.inkMuted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, size: 15, color: AppDesignTokens.primaryEmerald),
            ],
          ),
          const SizedBox(height: AppDesignTokens.spaceSm),
          Text(
            value,
            style: AppDesignTokens.body(
              fontWeight: FontWeight.w800,
              color: AppDesignTokens.inkPrimary,
              tabular: true,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  void _showP2PExplanationDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppDesignTokens.surfaceWhite,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: AppDesignTokens.borderRadiusCard,
        ),
        title: Row(
          children: [
            const Icon(
              PhosphorIconsBold.sparkle,
              color: AppDesignTokens.primaryEmerald,
            ),
            const SizedBox(width: AppDesignTokens.spaceSm),
            Text(
              'Konsep Peer-to-Peer',
              style: AppDesignTokens.subhead(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        content: Text(
          'TitipJalur bukan jasa kurir komersil, melainkan komunitas gotong royong antar sesama mahasiswa.\n\n'
          'Sambil kamu berjalan kaki atau naik motor ke kelas atau kosan, kamu bisa membantu membelikan barang pesanan teman yang searah tanpa membuang waktu tambahan.',
          style: AppDesignTokens.sm(
            height: AppDesignTokens.lineHeightBody,
            color: AppDesignTokens.inkTertiary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Mengerti',
              style: AppDesignTokens.sm(
                color: AppDesignTokens.primaryEmerald,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickCategoryCarousel extends StatefulWidget {
  final ValueChanged<String> onSelectCategory;
  final bool isActive;

  const _QuickCategoryCarousel({
    required this.onSelectCategory,
    this.isActive = true,
  });

  @override
  State<_QuickCategoryCarousel> createState() => _QuickCategoryCarouselState();
}

class _QuickCategoryCarouselState extends State<_QuickCategoryCarousel> {
  static const Duration _interval = Duration(milliseconds: 1500);
  static const Duration _pauseCooldown = Duration(milliseconds: 3000);
  static const double _cardWidth = 170.0;
  static const double _cardGap = AppDesignTokens.spaceMd;

  late final ScrollController _scrollController;
  Timer? _autoTimer;
  Timer? _resumeTimer;
  int _activeIndex = 0;
  bool _isPaused = false;
  bool _isManualScrolling = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _syncAutoTimer();
  }

  @override
  void didUpdateWidget(covariant _QuickCategoryCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive != widget.isActive) {
      _syncAutoTimer();
    }
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _resumeTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _syncAutoTimer() {
    if (widget.isActive) {
      if (_autoTimer == null || !_autoTimer!.isActive) {
        _autoTimer = Timer.periodic(_interval, (_) => _advanceCategory());
      }
    } else {
      _autoTimer?.cancel();
      _autoTimer = null;
    }
  }

  void _pauseAutoAdvance() {
    _isPaused = true;
    _resumeTimer?.cancel();
    _resumeTimer = Timer(_pauseCooldown, () {
      if (!mounted) return;
      _isPaused = false;
    });
  }

  void _syncIndexFromScrollOffset() {
    if (!_scrollController.hasClients) return;
    const actions = ErrandCategorySpec.presets;
    final rawIndex = (_scrollController.offset / (_cardWidth + _cardGap)).round();
    final clampedIndex = rawIndex.clamp(0, actions.length - 1);
    if (clampedIndex != _activeIndex) {
      setState(() => _activeIndex = clampedIndex);
    }
  }

  void _advanceCategory() {
    if (!mounted || !widget.isActive || _isPaused || _isManualScrolling) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;

    const actions = ErrandCategorySpec.presets;
    final nextIndex = (_activeIndex + 1) % actions.length;
    _focusIndex(nextIndex);
  }

  void _focusIndex(int targetIndex) {
    setState(() => _activeIndex = targetIndex);
    if (!_scrollController.hasClients) return;
    final maxExtent = _scrollController.position.maxScrollExtent;
    if (maxExtent <= 0) return;

    final rawOffset = targetIndex * (_cardWidth + _cardGap);
    final clampedOffset = rawOffset.clamp(0.0, maxExtent);
    _scrollController.animateTo(
      clampedOffset,
      duration: const Duration(milliseconds: 360),
      curve: BentoCurves.expoOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    const actions = ErrandCategorySpec.presets;
    final activeItem = actions[_activeIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification is ScrollStartNotification &&
                notification.dragDetails != null) {
              _isManualScrolling = true;
              _isPaused = true;
              _resumeTimer?.cancel();
            } else if (notification is ScrollUpdateNotification &&
                _isManualScrolling) {
              _syncIndexFromScrollOffset();
            } else if (notification is ScrollEndNotification &&
                _isManualScrolling) {
              _isManualScrolling = false;
              _syncIndexFromScrollOffset();
              _pauseAutoAdvance();
            }
            return false;
          },
          child: SingleChildScrollView(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: List.generate(actions.length, (index) {
                  final item = actions[index];
                  final isActive = index == _activeIndex;
                  return Padding(
                    padding: EdgeInsets.only(
                      right: index == actions.length - 1 ? 0 : _cardGap,
                    ),
                    child: Semantics(
                      button: true,
                      label: '${item.quickTitle}, ${item.quickSubtitle}',
                      child: BentoPressScale(
                        pressedScale: 0.96,
                        onTap: () => widget.onSelectCategory(item.key),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          curve: BentoCurves.expoOut,
                          width: _cardWidth,
                          constraints: const BoxConstraints(minHeight: 62),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDesignTokens.spaceMd,
                            vertical: AppDesignTokens.spaceSm,
                          ),
                          decoration: BoxDecoration(
                            gradient: isActive
                                ? LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: item.gradientColors,
                                  )
                                : null,
                            color: isActive
                                ? null
                                : AppDesignTokens.surfaceSubtle,
                            borderRadius: AppDesignTokens.borderRadiusMd,
                            boxShadow: isActive
                                ? AppDesignTokens.shadowCard
                                : AppDesignTokens.shadowAmbientSm,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? Colors.white.withValues(alpha: 0.88)
                                      : item.backgroundColor,
                                  borderRadius: AppDesignTokens.borderRadiusSm,
                                ),
                                child: Icon(
                                  item.icon,
                                  size: 17,
                                  color: item.foregroundColor,
                                ),
                              ),
                              const SizedBox(width: AppDesignTokens.spaceSm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      item.quickTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppDesignTokens.sm(
                                        fontWeight: FontWeight.w700,
                                        color: AppDesignTokens.inkPrimary,
                                        letterSpacing: -0.15,
                                      ),
                                    ),
                                    const SizedBox(
                                      height: AppDesignTokens.spaceXs,
                                    ),
                                    Text(
                                      item.quickSubtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppDesignTokens.xs(
                                        color: isActive
                                            ? AppDesignTokens.inkSecondary
                                            : AppDesignTokens.inkMuted,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppDesignTokens.spaceSm),
        Row(
          children: [
            Expanded(
              child: Row(
                children: List.generate(actions.length, (index) {
                  final isActive = index == _activeIndex;
                  return Semantics(
                    button: true,
                    selected: isActive,
                    label: 'Kategori ${actions[index].label}',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        _pauseAutoAdvance();
                        _focusIndex(index);
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(
                          top: AppDesignTokens.spaceXs,
                          bottom: AppDesignTokens.spaceXs,
                          right: AppDesignTokens.spaceXs,
                        ),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: BentoCurves.expoOut,
                          width: isActive ? 18 : 6,
                          height: 5,
                          decoration: BoxDecoration(
                            color: isActive
                                ? activeItem.foregroundColor
                                : const Color(0xFFD1D5DB),
                            borderRadius: AppDesignTokens.borderRadiusPill,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDesignTokens.spaceSm,
                vertical: AppDesignTokens.spaceXs,
              ),
              decoration: const BoxDecoration(
                color: AppDesignTokens.surfaceMuted,
                borderRadius: AppDesignTokens.borderRadiusPill,
              ),
              child: Text(
                '${activeItem.label} • ${_activeIndex + 1}/${actions.length}',
                style: AppDesignTokens.xs(
                  fontWeight: FontWeight.w600,
                  color: AppDesignTokens.inkSecondary,
                  tabular: true,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TutorialStepData {
  const _TutorialStepData({
    required this.stepNumber,
    required this.shortTab,
    required this.title,
    required this.summary,
    required this.description,
  });

  final int stepNumber;
  final String shortTab;
  final String title;
  final String summary;
  final String description;
}
