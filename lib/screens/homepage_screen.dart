import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/errand_feed_notifier.dart';
import '../models/errand_model.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../widgets/bento_motion.dart';
import '../widgets/fade_slide_entry.dart';
import '../widgets/primary_button.dart';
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

  static const Color _primaryEmerald = Color(0xFF059669);
  static const Color _tonalMint = Color(0xFFECFDF5);
  static const Color _darkEmerald = Color(0xFF065F46);
  static const Color _charcoalInk = Color(0xFF111827);
  static const Color _hairlineBorder = Color(0xFFECEEF2);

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
    final userName = (user?.name != null && user!.name.isNotEmpty) ? user.name : 'Mahasiswa';
    final userInitial = userName.isNotEmpty ? userName[0].toUpperCase() : 'M';
    final feedState = ref.watch(errandFeedNotifierProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 16,
        shape: const Border(
          bottom: BorderSide(color: _hairlineBorder, width: 1),
        ),
        title: FadeSlideEntry.staggered(
          index: 0,
          child: Row(
            children: [
              Hero(
                tag: 'titipjalur_logo',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: Image.asset(
                      'assets/images/logo_titipjalur.png',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => CircleAvatar(
                        radius: 18,
                        backgroundColor: _tonalMint,
                        child: Text(
                          userInitial,
                          style: const TextStyle(
                            fontFamily: 'Roboto',
                            color: _primaryEmerald,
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
                      style: const TextStyle(
                        fontFamily: 'Roboto',
                        color: _charcoalInk,
                        fontSize: 15,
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
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: _primaryEmerald,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'Komuter Siap Bantu',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            color: Color(0xFF6B7280),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          FadeSlideEntry.staggered(
            index: 0,
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: CircleAvatar(
                radius: 19,
                backgroundColor: const Color(0xFFF3F4F6),
                child: IconButton(
                  tooltip: 'Notifikasi',
                  padding: EdgeInsets.zero,
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    color: _charcoalInk,
                    size: 20,
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Belum ada notifikasi baru.'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ResponsiveContainer(
          maxWidth: 650,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Seamless Hero Banner (Same-hue tonal fade, no harsh seam)
              FadeSlideEntry.staggered(
                index: 1,
                child: _buildHeroBanner(),
              ),
              const SizedBox(height: 18),

              // 2. Quick Actions (Consistent Emerald Tonal Circles + Rounded Icons)
              FadeSlideEntry.staggered(
                index: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildQuickActionsHeader(),
                    const SizedBox(height: 10),
                    _buildQuickActionsGrid(context),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 3. Compact Segmented Guide (CollectUI clean pill switcher)
              FadeSlideEntry.staggered(
                index: 3,
                child: _buildTutorialSection(context),
              ),
              const SizedBox(height: 18),

              // 4. Live Stats Kampus
              FadeSlideEntry.staggered(
                index: 4,
                child: _buildLiveStatsSection(feedState),
              ),
              const SizedBox(height: 18),

              // 5. Primary CTA
              FadeSlideEntry.staggered(
                index: 5,
                child: _buildPrimaryCTAs(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- 1. SEAMLESS HERO BANNER ---
  Widget _buildHeroBanner() {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _darkEmerald,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 215,
            child: Image.asset(
              'assets/images/hero_commuter.png',
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
          // Same-hue tonal scrim so text remains legible without a hard vertical border
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _darkEmerald,
                    _darkEmerald.withValues(alpha: 0.94),
                    _darkEmerald.withValues(alpha: 0.55),
                    _darkEmerald.withValues(alpha: 0.0),
                  ],
                  stops: const [0.0, 0.42, 0.68, 1.0],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 132, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.eco_rounded, color: Color(0xFFA7F3D0), size: 12),
                      SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          'Kampus Nol Emisi',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                const KineticTextReveal(
                  text: 'Titip Jalur: Nol Emisi, Hemat Waktu',
                  mutedColor: Color(0xFFA7F3D0),
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    color: Colors.white,
                    fontSize: 17.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Hubungkan kebutuhan titipan dengan rute komuter kampus yang searah.',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- 2. QUICK ACTIONS ---
  Widget _buildQuickActionsHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mau Titip Apa Hari Ini?',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 16.5,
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
            fontSize: 12.5,
            color: Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionsGrid(BuildContext context) {
    final actions = [
      _QuickActionItem(
        title: 'Titip Makanan',
        subtitle: 'Kantin & Warung',
        icon: Icons.restaurant_rounded,
      ),
      _QuickActionItem(
        title: 'Titip ATK/Print',
        subtitle: 'Fotokopi Kampus',
        icon: Icons.description_rounded,
      ),
      _QuickActionItem(
        title: 'Kopi/Minuman',
        subtitle: 'Kedai & Kafe',
        icon: Icons.local_cafe_rounded,
      ),
      _QuickActionItem(
        title: 'Bantuan Obat',
        subtitle: 'Apotek & Darurat',
        icon: Icons.medical_services_rounded,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 2.7,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final item = actions[index];
        return BentoPressScale(
          pressedScale: 0.96,
          onTap: () => Navigator.of(context).pushNamed(AppRoutes.createErrand),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _hairlineBorder, width: 1),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: _tonalMint,
                  child: Icon(
                    item.icon,
                    size: 18,
                    color: _primaryEmerald,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontFamily: 'Roboto',
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                          color: _charcoalInk,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 1),
                      Text(
                        item.subtitle,
                        style: const TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 10.5,
                          color: Color(0xFF6B7280),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- 3. COMPACT SEGMENTED TUTORIAL ---
  Widget _buildTutorialSection(BuildContext context) {
    final activeStep = _tutorialSteps[_activeStepIndex];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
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
                  Icon(Icons.auto_stories_rounded, color: _primaryEmerald, size: 18),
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

          // CollectUI-style segmented step pills
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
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
                        color: isSelected ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        step.shortTab,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 11.5,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? _primaryEmerald : const Color(0xFF6B7280),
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

  // --- 4. LIVE STATS KAMPUS ---
  Widget _buildLiveStatsSection(AsyncValue<List<ErrandModel>> feedState) {
    final errands = feedState.valueOrNull ?? [];
    final activeCount = errands.where((e) => e.status == OrderStatus.open).length;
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
              child: _buildMetricCard(
                title: 'Titipan Aktif',
                value: displayActive,
                icon: Icons.inventory_2_outlined,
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _hairlineBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: _tonalMint,
            child: Icon(icon, size: 16, color: _primaryEmerald),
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
          const SizedBox(height: 2),
          Text(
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
        ],
      ),
    );
  }

  // --- 5. PRIMARY CTA BUTTONS ---
  Widget _buildPrimaryCTAs(BuildContext context) {
    return Column(
      children: [
        PrimaryButton(
          label: 'Buat Permintaan Titip Baru',
          icon: Icons.add_rounded,
          color: _primaryEmerald,
          borderRadius: 14,
          width: double.infinity,
          height: 48,
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.createErrand),
        ),
        const SizedBox(height: 10),
        PrimaryButton(
          label: 'Jelajahi Feed Komuter Sekarang',
          icon: Icons.explore_outlined,
          isOutlined: true,
          color: _primaryEmerald,
          borderRadius: 14,
          width: double.infinity,
          height: 48,
          onPressed: () {
            if (widget.onExploreFeed != null) {
              widget.onExploreFeed!();
            } else {
              Navigator.of(context).pushNamed(AppRoutes.dashboard);
            }
          },
        ),
      ],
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
          side: const BorderSide(color: _hairlineBorder),
        ),
        title: const Row(
          children: [
            Icon(Icons.hub_outlined, color: _primaryEmerald),
            SizedBox(width: 8),
            Text('Konsep Peer-to-Peer', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ],
        ),
        content: const Text(
          'TitipJalur bukan jasa kurir komersil, melainkan komunitas gotong royong antar sesama mahasiswa.\n\n'
          'Sambil kamu berjalan kaki atau naik motor ke kelas atau kosan, kamu bisa membantu membelikan barang pesanan teman yang searah tanpa membuang waktu tambahan.',
          style: TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF4B5563)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Mengerti', style: TextStyle(color: _primaryEmerald, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _QuickActionItem {
  _QuickActionItem({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;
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
