import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  });

  /// Optional callback to switch to feed tab in bottom navigation
  final VoidCallback? onExploreFeed;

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
                                icon: Icons.shopping_bag_outlined,
                                isSelected: _activeAnalyticsMode == 0,
                                onTap: () =>
                                    setState(() => _activeAnalyticsMode = 0),
                              ),
                              _buildStageToggleChip(
                                label: 'Tip Komuter',
                                icon: Icons.two_wheeler_rounded,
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
                                          Icons.trending_up_rounded,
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
                              icon: Icons.radar_rounded,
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

                  // Section B: Mau Titip Apa Hari Ini? (Reference Categories Bento Grid)
                  FadeSlideEntry.staggered(
                    index: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildQuickActionsHeader(context),
                        const SizedBox(height: 12),
                        _buildQuickActionsGrid(context),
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
          icon: const Icon(Icons.add_rounded, size: 19),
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
          icon: Icons.notifications_none_rounded,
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
              const Row(
                children: [
                  Icon(
                    Icons.auto_stories_rounded,
                    color: _primaryEmerald,
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Cara Kerja TitipJalur',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _charcoalInk,
                    ),
                  ),
                ],
              ),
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
                        Icons.arrow_forward_rounded,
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

  // --- SECTION B: CATEGORIES BENTO GRID ---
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

  Widget _buildQuickActionsGrid(BuildContext context) {
    const actions = ErrandCategorySpec.presets;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 2.35,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final item = actions[index];
        return BentoPressScale(
          pressedScale: 0.96,
          onTap: () => Navigator.of(context).pushNamed(
            AppRoutes.createErrand,
            arguments: item.key,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            decoration: BoxDecoration(
              color: _surfaceBento,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _hairlineBorder, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.quickTitle,
                        style: const TextStyle(
                          fontFamily: 'Roboto',
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                          color: _charcoalInk,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: item.backgroundColor,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: item.borderColor, width: 1),
                      ),
                      child: Icon(
                        item.icon,
                        size: 15,
                        color: item.foregroundColor,
                      ),
                    ),
                  ],
                ),
                Text(
                  item.quickSubtitle,
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 11,
                    color: Color(0xFF6B7280),
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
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
                  icon: Icons.inventory_2_outlined,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricCard(
                title: 'Waktu Antar',
                value: '~12 Menit',
                icon: Icons.schedule_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricCard(
                title: 'Emisi Karbon',
                value: '0 kg CO2',
                icon: Icons.eco_outlined,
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
            Icon(Icons.hub_outlined, color: _primaryEmerald),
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
