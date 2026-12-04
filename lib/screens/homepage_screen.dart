import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../controllers/errand_feed_notifier.dart';
import '../models/errand_model.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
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

  static const Color _primaryEmerald = Color(0xFF059669);
  static const Color _matteBlack = Color(0xFF09090B);
  static const Color _surfaceBento = Color(0xFFF8F9FB);
  static const Color _charcoalInk = Color(0xFF111827);
  static const Color _hairlineBorder = Color(0xFFEDF0F4);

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
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Curved Emerald Atmospheric Stage (scrolls naturally, not locked)
            EmeraldStageHeader(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 650),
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
                      const SizedBox(height: 16),

                      // Frosted dual-mode segmented switcher (matching reference Income|Expenses)
                      FadeSlideEntry.staggered(
                        index: 1,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(24),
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
                      const SizedBox(height: 16),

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
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.white.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          PhosphorIconsBold.trendUp,
                                          color: Color(0xFFA7F3D0),
                                          size: 13,
                                        ),
                                        SizedBox(width: 5),
                                        Flexible(
                                          child: Text(
                                            'Kampus Nol Emisi • ~12 Mnt',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontFamily: 'Roboto',
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  KineticTextReveal(
                                    text: _activeAnalyticsMode == 0
                                        ? '${openCount > 0 ? openCount : 6} Titipan'
                                        : 'Rp ${(82 + completedCount * 6)}.000',
                                    mutedColor: const Color(0xFFA7F3D0),
                                    style: const TextStyle(
                                      fontFamily: 'Roboto',
                                      color: Colors.white,
                                      fontSize: 30,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.8,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Titip Jalur: Nol Emisi, Hemat Waktu',
                                    style: TextStyle(
                                      fontFamily: 'Roboto',
                                      color: Color(0xFFD1FAE5),
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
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
                      const SizedBox(height: 12),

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
            ),

            // 2. Clean White Lower Canvas (Cara Kerja -> Categories -> Live Stats)
            ResponsiveContainer(
              maxWidth: 650,
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 94),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section A: Cara Kerja TitipJalur (positioned ABOVE Mau Titip Apa)
                  FadeSlideEntry.staggered(
                    index: 2,
                    child: _buildTutorialSection(context),
                  ),
                  const SizedBox(height: 22),

                  // Section B: Mau Titip Apa Hari Ini? (Compact 1.5s Auto Carousel)
                  FadeSlideEntry.staggered(
                    index: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildQuickActionsHeader(context),
                        const SizedBox(height: 10),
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
                  const SizedBox(height: 22),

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
          backgroundColor: _matteBlack,
          foregroundColor: Colors.white,
          elevation: 0,
          highlightElevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          icon: const Icon(PhosphorIconsBold.plus, size: 18),
          label: const Text(
            'Titip Cepat',
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: 13,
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
            borderRadius: BorderRadius.circular(11),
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
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              KineticTextReveal(
                text: 'Halo, $userName',
                mutedColor: const Color(0xFFA7F3D0),
                style: const TextStyle(
                  fontFamily: 'Roboto',
                  color: Colors.white,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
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
                  const SizedBox(width: 6),
                  const Text(
                    'Komuter Siap Bantu',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      color: Color(0xFFD1FAE5),
                      fontSize: 11.5,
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
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? Colors.white.withValues(alpha: 0.22)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: Colors.white),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 12,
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surfaceBento,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _hairlineBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Row(
                  children: [
                    Icon(
                      PhosphorIconsBold.bookOpenText,
                      color: _primaryEmerald,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Cara Kerja TitipJalur',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _charcoalInk,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => _showP2PExplanationDialog(context),
                borderRadius: BorderRadius.circular(12),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Info P2P',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: _primaryEmerald,
                        ),
                      ),
                      SizedBox(width: 3),
                      Icon(
                        PhosphorIconsBold.arrowRight,
                        size: 13,
                        color: _primaryEmerald,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // CollectUI segmented pills with matte black active contrast
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFEDF0F4),
              borderRadius: BorderRadius.circular(12),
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
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: BoxDecoration(
                        color: isSelected ? _matteBlack : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        step.shortTab,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 11.5,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF6B7280),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 12),

          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: BentoCurves.expoOut,
            child: Column(
              key: ValueKey(activeStep.stepNumber),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activeStep.title,
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _charcoalInk,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  activeStep.description,
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 12,
                    color: Color(0xFF4B5563),
                    height: 1.45,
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
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mau Titip Apa Hari Ini?',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: _charcoalInk,
                  letterSpacing: -0.2,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Pilih kategori cepat untuk membuat permintaan titip',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 12,
                  color: Color(0xFF6B7280),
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
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            'Lihat Semua',
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF6B7280),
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
        const Text(
          'Ringkasan Ekosistem Kampus',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: _charcoalInk,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 10),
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
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricCard(
                title: 'Waktu Antar',
                value: '~12 Menit',
                icon: PhosphorIconsBold.clock,
              ),
            ),
            const SizedBox(width: 10),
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _surfaceBento,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _hairlineBorder, width: 1),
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
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF6B7280),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, size: 15, color: _primaryEmerald),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Roboto',
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: _charcoalInk,
              fontFeatures: [FontFeature.tabularFigures()],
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
        backgroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFFECEEF2)),
        ),
        title: const Row(
          children: [
            Icon(PhosphorIconsBold.sparkle, color: _primaryEmerald),
            SizedBox(width: 8),
            Text(
              'Konsep Peer-to-Peer',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        content: const Text(
          'TitipJalur bukan jasa kurir komersil, melainkan komunitas gotong royong antar sesama mahasiswa.\n\n'
          'Sambil kamu berjalan kaki atau naik motor ke kelas atau kosan, kamu bisa membantu membelikan barang pesanan teman yang searah tanpa membuang waktu tambahan.',
          style: TextStyle(
            fontSize: 13,
            height: 1.5,
            color: Color(0xFF4B5563),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Mengerti',
              style: TextStyle(
                color: _primaryEmerald,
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
  static const double _cardGap = 10.0;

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
                            horizontal: 11,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            gradient: isActive
                                ? LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: item.gradientColors,
                                  )
                                : null,
                            color: isActive ? null : const Color(0xFFF8F9FB),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isActive
                                  ? item.borderColor
                                  : const Color(0xFFEDF0F4),
                              width: isActive ? 1.3 : 1.0,
                            ),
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
                                  borderRadius: BorderRadius.circular(11),
                                  border: Border.all(
                                    color: isActive
                                        ? Colors.white
                                        : item.borderColor,
                                    width: 1,
                                  ),
                                ),
                                child: Icon(
                                  item.icon,
                                  size: 17,
                                  color: item.foregroundColor,
                                ),
                              ),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      item.quickTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: 'Roboto',
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                        color: Color(0xFF111827),
                                        letterSpacing: -0.15,
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      item.quickSubtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: 'Roboto',
                                        fontSize: 10.5,
                                        color: isActive
                                            ? const Color(0xFF374151)
                                            : const Color(0xFF6B7280),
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
        const SizedBox(height: 4),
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
                          top: 6,
                          bottom: 6,
                          right: 5,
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
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${activeItem.label} • ${_activeIndex + 1}/${actions.length}',
                style: const TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                  fontFeatures: [FontFeature.tabularFigures()],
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
