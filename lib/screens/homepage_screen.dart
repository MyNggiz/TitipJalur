import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/errand_feed_notifier.dart';
import '../models/errand_model.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../widgets/bento_icons.dart';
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
  static const Color _darkEmerald = Color(0xFF064E3B);
  static const Color _inkBlack = Color(0xFF09090B);
  static const Color _hairlineBorder = Color(0xFFE4E4E7);

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    final userName = (user?.name != null && user!.name.isNotEmpty) ? user.name : 'Mahasiswa';
    final userInitial = userName.isNotEmpty ? userName[0].toUpperCase() : 'M';
    final feedState = ref.watch(errandFeedNotifierProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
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
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _hairlineBorder, width: 1),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: Image.asset(
                      'assets/images/logo_titipjalur.png',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => CircleAvatar(
                        radius: 19,
                        backgroundColor: const Color(0xFFF4F4F5),
                        child: Text(
                          userInitial,
                          style: const TextStyle(
                            fontFamily: 'Roboto',
                            color: _inkBlack,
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
                        color: _inkBlack,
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
                            color: Color(0xFF71717A),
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
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _hairlineBorder),
              ),
              child: IconButton(
                tooltip: 'Notifikasi',
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: Color(0xFF18181B),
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
        ],
      ),
      body: SingleChildScrollView(
        child: ResponsiveContainer(
          maxWidth: 650,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Hairline Bento Hero Banner (Flat Solid Surface, Zero Gradient, Zero Shadow)
              FadeSlideEntry.staggered(
                index: 1,
                child: _buildHeroBanner(),
              ),
              const SizedBox(height: 20),

              // 2. Quick Actions Bento Grid
              FadeSlideEntry.staggered(
                index: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildQuickActionsHeader(),
                    const SizedBox(height: 12),
                    _buildQuickActionsGrid(context),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 3. Interactive Step-by-Step Tutorial
              FadeSlideEntry.staggered(
                index: 3,
                child: _buildTutorialSection(context),
              ),
              const SizedBox(height: 20),

              // 4. Live Stats Kampus Bento Row
              FadeSlideEntry.staggered(
                index: 4,
                child: _buildLiveStatsSection(feedState),
              ),
              const SizedBox(height: 20),

              // 5. CTA Buttons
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

  // --- 1. HAIRLINE BENTO HERO BANNER ---
  Widget _buildHeroBanner() {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _darkEmerald,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF047857), width: 1),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -6,
            top: 0,
            bottom: 0,
            width: 195,
            child: Image.asset(
              'assets/images/hero_commuter.png',
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
          // Flat tonal panel on left so headline stays crisp without color gradient
          Container(
            margin: const EdgeInsets.only(right: 122),
            padding: const EdgeInsets.fromLTRB(18, 18, 12, 18),
            decoration: const BoxDecoration(
              color: _darkEmerald,
              border: Border(
                right: BorderSide(color: Color(0xFF065F46), width: 1),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF065F46),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.45)),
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
                const SizedBox(height: 11),
                const KineticTextReveal(
                  text: 'Titip Jalur: Nol Emisi, Hemat Waktu',
                  mutedColor: Color(0xFF6EE7B7),
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    color: Colors.white,
                    fontSize: 17.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.35,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Hubungkan kebutuhan titipan dengan rute komuter kampus yang searah.',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    color: Color(0xFFD1FAE5),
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
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: _inkBlack,
            letterSpacing: -0.3,
          ),
        ),
        SizedBox(height: 3),
        Text(
          'Pilih kategori cepat untuk membuat permintaan titip',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 12.5,
            color: Color(0xFF71717A),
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
        glyph: BentoGlyphKind.food,
      ),
      _QuickActionItem(
        title: 'Titip ATK/Print',
        subtitle: 'Fotokopi Kampus',
        glyph: BentoGlyphKind.document,
      ),
      _QuickActionItem(
        title: 'Kopi/Minuman',
        subtitle: 'Kedai & Kafe',
        glyph: BentoGlyphKind.coffee,
      ),
      _QuickActionItem(
        title: 'Bantuan Obat',
        subtitle: 'Apotek & Darurat',
        glyph: BentoGlyphKind.medicine,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 2.75,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final item = actions[index];
        return BentoPressScale(
          pressedScale: 0.96,
          onTap: () {
            Navigator.of(context).pushNamed(AppRoutes.createErrand);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _hairlineBorder, width: 1),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAFAFA),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: _hairlineBorder, width: 1),
                  ),
                  child: Center(
                    child: BentoGlyphIcon(
                      kind: item.glyph,
                      size: 17,
                      color: const Color(0xFF18181B),
                      strokeWidth: 1.6,
                    ),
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
                          color: _inkBlack,
                          letterSpacing: -0.15,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 1.5),
                      Text(
                        item.subtitle,
                        style: const TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 10.5,
                          color: Color(0xFF71717A),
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

  // --- 3. TUTORIAL SECTION ---
  Widget _buildTutorialSection(BuildContext context) {
    final tutorialSteps = [
      _TutorialStepData(
        stepNumber: 1,
        title: 'Ketik Pesanan Anda',
        summary: 'Tulis barang & lokasi jemput',
        description:
            'Tentukan barang yang kamu butuhkan, mulai dari kantin, tempat print, atau apotek. Masukkan tip sukarela untuk teman komutermu.',
        tag: 'Mudah & Cepat',
      ),
      _TutorialStepData(
        stepNumber: 2,
        title: 'Temukan Komuter Searah',
        summary: 'Cocokkan radius rute jalan',
        description:
            'TitipJalur menampilkan permintaanmu kepada teman kampus yang melintasi lokasi jemput menuju tujuanmu.',
        tag: 'P2P Matching',
      ),
      _TutorialStepData(
        stepNumber: 3,
        title: 'Terima Barang & Serahkan Tip',
        summary: 'Verifikasi & serah terima aman',
        description:
            'Komuter menyerahkan pesanan di titik temu yang disepakati. Cek kelengkapan barang dan selesaikan pesanan.',
        tag: 'Aman & Terpercaya',
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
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
                  Icon(Icons.auto_stories_outlined, color: _inkBlack, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Cara Kerja TitipJalur',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _inkBlack,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAFAFA),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: _hairlineBorder),
                ),
                child: const Text(
                  '3 Langkah',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF52525B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Stepper Tabs Indicator
          Row(
            children: List.generate(tutorialSteps.length, (index) {
              final isSelected = index == _activeStepIndex;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _activeStepIndex = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: BentoCurves.expoOut,
                    margin: EdgeInsets.only(right: index < tutorialSteps.length - 1 ? 6 : 0),
                    height: 3,
                    decoration: BoxDecoration(
                      color: isSelected ? _primaryEmerald : _hairlineBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 14),

          Column(
            children: List.generate(tutorialSteps.length, (index) {
              final step = tutorialSteps[index];
              final isExpanded = index == _activeStepIndex;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: BentoCurves.expoOut,
                margin: EdgeInsets.only(bottom: index < tutorialSteps.length - 1 ? 8 : 0),
                decoration: BoxDecoration(
                  color: isExpanded ? const Color(0xFFFAFAFA) : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isExpanded ? const Color(0xFF18181B) : _hairlineBorder,
                    width: 1,
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => setState(() => _activeStepIndex = index),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: isExpanded ? const Color(0xFF18181B) : const Color(0xFFF4F4F5),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isExpanded ? const Color(0xFF18181B) : _hairlineBorder,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  '${step.stepNumber}',
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11.5,
                                    color: isExpanded ? Colors.white : const Color(0xFF52525B),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    step.title,
                                    style: const TextStyle(
                                      fontFamily: 'Roboto',
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                      color: _inkBlack,
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    step.summary,
                                    style: const TextStyle(
                                      fontFamily: 'Roboto',
                                      fontSize: 11.5,
                                      color: Color(0xFF71717A),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              isExpanded
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              size: 19,
                              color: isExpanded ? _inkBlack : const Color(0xFFA1A1AA),
                            ),
                          ],
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 220),
                          curve: BentoCurves.expoOut,
                          alignment: Alignment.topCenter,
                          child: isExpanded
                              ? Padding(
                                  padding: const EdgeInsets.only(left: 34, top: 8),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        step.description,
                                        style: const TextStyle(
                                          fontFamily: 'Roboto',
                                          fontSize: 12,
                                          color: Color(0xFF3F3F46),
                                          height: 1.45,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFECFDF5),
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(
                                            color: _primaryEmerald.withValues(alpha: 0.25),
                                          ),
                                        ),
                                        child: Text(
                                          step.tag,
                                          style: const TextStyle(
                                            fontFamily: 'Roboto',
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF065F46),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showP2PExplanationDialog(context),
              icon: const Icon(Icons.info_outline_rounded, size: 15, color: _inkBlack),
              label: const Text(
                'Pelajari Sistem P2P TitipJalur',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _inkBlack,
                ),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: _hairlineBorder),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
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
        const Row(
          children: [
            Icon(Icons.insights_rounded, color: _inkBlack, size: 18),
            SizedBox(width: 8),
            Text(
              'Ringkasan Ekosistem Kampus',
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                color: _inkBlack,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                title: 'Titipan Aktif',
                value: displayActive,
                subtext: 'Siap dibantu',
                glyph: BentoGlyphKind.package,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricCard(
                title: 'Waktu Antar',
                value: '~12 Menit',
                subtext: 'Rute searah',
                glyph: BentoGlyphKind.route,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricCard(
                title: 'Emisi Karbon',
                value: '0 kg CO2',
                subtext: 'Tanpa armada baru',
                glyph: BentoGlyphKind.leaf,
                isHighlight: true,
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
    required String subtext,
    required BentoGlyphKind glyph,
    bool isHighlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isHighlight ? const Color(0xFFECFDF5) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isHighlight
              ? _primaryEmerald.withValues(alpha: 0.35)
              : _hairlineBorder,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: isHighlight ? Colors.white : const Color(0xFFFAFAFA),
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: _hairlineBorder),
            ),
            child: Center(
              child: BentoGlyphIcon(
                kind: glyph,
                size: 14,
                color: isHighlight ? _primaryEmerald : _inkBlack,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: isHighlight ? const Color(0xFF065F46) : _inkBlack,
              letterSpacing: -0.2,
              fontFeatures: const [FontFeature.tabularFigures()],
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
              fontWeight: FontWeight.w600,
              color: Color(0xFF52525B),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 1),
          Text(
            subtext,
            style: const TextStyle(
              fontFamily: 'Roboto',
              fontSize: 9.5,
              color: Color(0xFF71717A),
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
          width: double.infinity,
          height: 48,
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.createErrand),
        ),
        const SizedBox(height: 10),
        PrimaryButton(
          label: 'Jelajahi Feed Komuter Sekarang',
          icon: Icons.explore_outlined,
          isOutlined: true,
          color: _inkBlack,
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
          borderRadius: BorderRadius.circular(16),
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
          style: TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF3F3F46)),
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
    required this.glyph,
  });

  final String title;
  final String subtitle;
  final BentoGlyphKind glyph;
}

class _TutorialStepData {
  _TutorialStepData({
    required this.stepNumber,
    required this.title,
    required this.summary,
    required this.description,
    required this.tag,
  });

  final int stepNumber;
  final String title;
  final String summary;
  final String description;
  final String tag;
}
