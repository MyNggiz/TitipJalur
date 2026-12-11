import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../controllers/errand_feed_notifier.dart';
import '../models/errand_model.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../theme/app_design_tokens.dart';
import '../widgets/motion_graphics.dart';
import '../widgets/responsive_container.dart';
import '../widgets/standard_page_header.dart';

class HomepageScreen extends ConsumerStatefulWidget {
  const HomepageScreen({
    super.key,
    this.onExploreFeed,
    this.isActive = true,
  });

  /// Optional callback to switch to feed tab in bottom navigation.
  final VoidCallback? onExploreFeed;

  /// Whether Home is currently the active tab inside [MainShellScreen].
  final bool isActive;

  @override
  ConsumerState<HomepageScreen> createState() => _HomepageScreenState();
}

class _HomepageScreenState extends ConsumerState<HomepageScreen> {
  int _activeStepIndex = 0;
  int _activeAnalyticsMode = 0; // 0 = Aktivitas Titipan, 1 = Tip Komuter
  int _selectedBarIndex = 3; // Kamis (index 3)
  final ScrollController _categoryScrollController = ScrollController();
  Timer? _carouselTimer;
  int _carouselIndex = 0;

  @override
  void initState() {
    super.initState();
    final isTestBinding = WidgetsBinding.instance.runtimeType
        .toString()
        .contains('Test');
    if (!isTestBinding) {
      _carouselTimer = Timer.periodic(
        const Duration(milliseconds: 2200),
        (_) => _advanceCategoryCarousel(),
      );
    }
  }

  @override
  void dispose() {
    _carouselTimer?.cancel();
    _categoryScrollController.dispose();
    super.dispose();
  }

  void _advanceCategoryCarousel() {
    if (!mounted || !_categoryScrollController.hasClients) return;
    final pos = _categoryScrollController.position;
    if (pos.maxScrollExtent <= 0) return;
    _carouselIndex = (_carouselIndex + 1) % 8;
    const double itemStride = 112.0 + AppDesignTokens.spaceSm;
    final double target = (_carouselIndex * itemStride) > pos.maxScrollExtent
        ? 0.0
        : (_carouselIndex * itemStride);
    if (target == 0.0) _carouselIndex = 0;
    _categoryScrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
    );
  }

  static const List<_TutorialStepData> _tutorialSteps = [
    _TutorialStepData(
      stepNumber: 1,
      shortTab: '1. Pesan',
      title: 'Ketik Pesanan Anda',
      description:
          'Pilih barang & tentukan titik ambil-antar di sekitar Pradita atau Scientia, lalu beri tip sukarela.',
    ),
    _TutorialStepData(
      stepNumber: 2,
      shortTab: '2. Rute',
      title: 'Temukan Komuter Searah',
      description:
          'Permintaan tampil kepada mahasiswa yang melintasi lokasi jemput menuju gedung atau asrama tujuanmu.',
    ),
    _TutorialStepData(
      stepNumber: 3,
      shortTab: '3. Terima',
      title: 'Terima Barang & Serahkan Tip',
      description:
          'Runner menyerahkan barang sesuai titik temu beserta bukti antar, lalu pesanan ditandai selesai.',
    ),
  ];

  void _openFeed() {
    if (widget.onExploreFeed != null) {
      widget.onExploreFeed!();
    } else {
      Navigator.of(context).pushNamed(AppRoutes.dashboard);
    }
  }

  void _openCreateErrand([String? categoryKey]) {
    Navigator.of(context).pushNamed(
      AppRoutes.createErrand,
      arguments: categoryKey,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    final hasSeededActivity = AuthService.hasSeededActivity(user);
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

    final userOrders = hasSeededActivity
        ? errands
        : errands.where((e) {
            final uid = user?.id ?? '';
            final uname = user?.name.toLowerCase().trim() ?? '';
            final byId = uid.isNotEmpty &&
                (e.requesterId == uid || e.runnerId == uid);
            final byName = uname.isNotEmpty &&
                (e.requester.toLowerCase().trim() == uname ||
                    (e.runnerName?.toLowerCase().trim() == uname));
            return byId || byName;
          }).toList();
    final int userOrderCount = userOrders.length;
    final int userTipTotal = userOrders
        .where((e) => e.status == OrderStatus.completed)
        .fold<int>(0, (sum, e) => sum + e.tip);

    final List<_WeeklyBarPoint> chartBars = !hasSeededActivity
        ? (_activeAnalyticsMode == 0
            ? [
                for (final day in const [
                  ('Sen', 'Senin'),
                  ('Sel', 'Selasa'),
                  ('Rab', 'Rabu'),
                  ('Kam', 'Kamis'),
                  ('Jum', 'Jumat'),
                  ('Sab', 'Sabtu'),
                  ('Min', 'Minggu'),
                ])
                  _WeeklyBarPoint(
                    dayShort: day.$1,
                    dayFull: day.$2,
                    value: day.$1 == 'Kam' ? userOrderCount.toDouble() : 0,
                    metric: day.$1 == 'Kam'
                        ? '$userOrderCount Titipan'
                        : '0 Titipan',
                    badge: userOrderCount > 0 && day.$1 == 'Kam' ? 'Baru' : '0%',
                  ),
              ]
            : [
                for (final day in const [
                  ('Sen', 'Senin'),
                  ('Sel', 'Selasa'),
                  ('Rab', 'Rabu'),
                  ('Kam', 'Kamis'),
                  ('Jum', 'Jumat'),
                  ('Sab', 'Sabtu'),
                  ('Min', 'Minggu'),
                ])
                  _WeeklyBarPoint(
                    dayShort: day.$1,
                    dayFull: day.$2,
                    value: day.$1 == 'Kam'
                        ? (userTipTotal / 1000.0)
                        : 0,
                    metric: day.$1 == 'Kam' && userTipTotal > 0
                        ? 'Rp ${(userTipTotal / 1000).round()}.000'
                        : 'Rp 0',
                    badge: userTipTotal > 0 && day.$1 == 'Kam' ? 'Aktif' : '0%',
                  ),
              ])
        : (_activeAnalyticsMode == 0
        ? [
            const _WeeklyBarPoint(
              dayShort: 'Sen',
              dayFull: 'Senin',
              value: 4,
              metric: '4 Titipan',
              badge: '+8%',
            ),
            const _WeeklyBarPoint(
              dayShort: 'Sel',
              dayFull: 'Selasa',
              value: 7,
              metric: '7 Titipan',
              badge: '+14%',
            ),
            const _WeeklyBarPoint(
              dayShort: 'Rab',
              dayFull: 'Rabu',
              value: 6,
              metric: '6 Titipan',
              badge: '+11%',
            ),
            _WeeklyBarPoint(
              dayShort: 'Kam',
              dayFull: 'Kamis',
              value: (openCount > 0 ? openCount + 12 : 18).toDouble(),
              metric: '${openCount > 0 ? openCount + 12 : 18} Titipan',
              badge: '+24%',
            ),
            const _WeeklyBarPoint(
              dayShort: 'Jum',
              dayFull: 'Jumat',
              value: 14,
              metric: '14 Titipan',
              badge: '+19%',
            ),
            const _WeeklyBarPoint(
              dayShort: 'Sab',
              dayFull: 'Sabtu',
              value: 8,
              metric: '8 Titipan',
              badge: '+12%',
            ),
            const _WeeklyBarPoint(
              dayShort: 'Min',
              dayFull: 'Minggu',
              value: 11,
              metric: '11 Titipan',
              badge: '+16%',
            ),
          ]
        : [
            const _WeeklyBarPoint(
              dayShort: 'Sen',
              dayFull: 'Senin',
              value: 18,
              metric: 'Rp 18.000',
              badge: '3 Antar',
            ),
            const _WeeklyBarPoint(
              dayShort: 'Sel',
              dayFull: 'Selasa',
              value: 24,
              metric: 'Rp 24.000',
              badge: '4 Antar',
            ),
            const _WeeklyBarPoint(
              dayShort: 'Rab',
              dayFull: 'Rabu',
              value: 21,
              metric: 'Rp 21.000',
              badge: '3 Antar',
            ),
            _WeeklyBarPoint(
              dayShort: 'Kam',
              dayFull: 'Kamis',
              value: (42 + acceptedCount * 5 + completedCount * 4).toDouble(),
              metric: 'Rp ${85 + completedCount * 6}.000',
              badge: '+22%',
            ),
            const _WeeklyBarPoint(
              dayShort: 'Jum',
              dayFull: 'Jumat',
              value: 34,
              metric: 'Rp 34.000',
              badge: '5 Antar',
            ),
            const _WeeklyBarPoint(
              dayShort: 'Sab',
              dayFull: 'Sabtu',
              value: 28,
              metric: 'Rp 28.000',
              badge: '4 Antar',
            ),
            const _WeeklyBarPoint(
              dayShort: 'Min',
              dayFull: 'Minggu',
              value: 31,
              metric: 'Rp 31.000',
              badge: '5 Antar',
            ),
          ]);

    final double maxChartValue = chartBars.fold<double>(
      1.0,
      (prev, item) => item.value > prev ? item.value : prev,
    );
    final selectedBar = chartBars[_selectedBarIndex.clamp(0, chartBars.length - 1)];

    return Scaffold(
      backgroundColor: AppDesignTokens.scaffoldBg,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(
            bottom: AppDesignTokens.spaceDockClearance,
          ),
          child: ResponsiveContainer(
            maxWidth: 960,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Standardized Top Page Header
                KineticPopEntry(
                  index: 0,
                  child: _buildGreetingHeader(context, userName, userInitial),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDesignTokens.pageMargin,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final bool isWide = constraints.maxWidth >= 680;
                      final analyticsWidget = KineticPopEntry(
                        index: 1,
                        child: _buildAnalyticsCard(
                          context,
                          chartBars: chartBars,
                          maxChartValue: maxChartValue,
                          selectedBar: selectedBar,
                        ),
                      );
                      final tutorialWidget = KineticPopEntry(
                        index: 2,
                        child: _buildTutorialSection(context),
                      );

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (isWide)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 6, child: analyticsWidget),
                                const SizedBox(width: AppDesignTokens.spaceLg),
                                Expanded(flex: 5, child: tutorialWidget),
                              ],
                            )
                          else ...[
                            analyticsWidget,
                            const SizedBox(height: AppDesignTokens.spaceLg),
                            tutorialWidget,
                          ],
                          const SizedBox(height: AppDesignTokens.spaceLg),

                          // 4. Mau Titip Apa Hari Ini? (Dynamic 4x2 mobile / 8-col wide)
                          KineticPopEntry(
                            index: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildQuickActionsHeader(context),
                                const SizedBox(height: AppDesignTokens.spaceMd),
                                _buildQuickCategoryGrid(context, isWide: isWide),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppDesignTokens.spaceLg),

                          // 5. Ringkasan Ekosistem Kampus (Gradient Card)
                          KineticPopEntry(
                            index: 4,
                            child: _buildEcosystemSummaryCard(
                              context,
                              openCount: openCount,
                            ),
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
      ),
    );
  }

  Widget _buildGreetingHeader(
    BuildContext context,
    String userName,
    String userInitial,
  ) {
    return StandardPageHeader(
      title: 'Halo, $userName',
      subtitle: 'Komuter Pradita • Scientia',
      leading: Container(
        width: AppDesignTokens.iconButtonSize,
        height: AppDesignTokens.iconButtonSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppDesignTokens.emeraldSoftBg,
          border: Border.all(
            color: AppDesignTokens.primaryEmerald,
            width: 2,
          ),
        ),
        child: ClipOval(
          child: Image.asset(
            'assets/images/logo_titipjalur.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Center(
              child: Text(
                userInitial,
                style: AppDesignTokens.subhead(
                  color: AppDesignTokens.primaryEmerald,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
      actions: [
        HeaderPillAction(
          label: 'Titip Cepat',
          icon: PhosphorIconsBold.plus,
          onTap: () => _openCreateErrand(),
        ),
        HeaderCircleAction(
          icon: PhosphorIconsRegular.bell,
          tooltip: 'Notifikasi',
          showBadgeDot: true,
          onTap: () {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text('Belum ada notifikasi baru.'),
                  duration: Duration(seconds: 2),
                  behavior: SnackBarBehavior.floating,
                ),
              );
          },
        ),
      ],
    );
  }

  Widget _buildAnalyticsCard(
    BuildContext context, {
    required List<_WeeklyBarPoint> chartBars,
    required double maxChartValue,
    required _WeeklyBarPoint selectedBar,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppDesignTokens.pageMargin),
      decoration: BoxDecoration(
        color: AppDesignTokens.surfaceWhite,
        borderRadius: AppDesignTokens.borderRadiusMd,
        border: AppDesignTokens.flatHairline(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppDesignTokens.spaceXs),
            decoration: const BoxDecoration(
              color: AppDesignTokens.surfaceSubtle,
              borderRadius: AppDesignTokens.borderRadiusPill,
            ),
            child: Row(
              children: [
                _buildAnalyticsTab(
                  label: 'Aktivitas Titipan',
                  isSelected: _activeAnalyticsMode == 0,
                  onTap: () => setState(() => _activeAnalyticsMode = 0),
                ),
                _buildAnalyticsTab(
                  label: 'Tip Komuter',
                  isSelected: _activeAnalyticsMode == 1,
                  onTap: () => setState(() => _activeAnalyticsMode = 1),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDesignTokens.spaceMd),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Puncak Hari ${selectedBar.dayFull} • Rata-rata antar 12 mnt',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppDesignTokens.xs(
                        color: AppDesignTokens.inkMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppDesignTokens.spaceXs),
                    AnimatedMetricSwitcher(
                      child: Text(
                        selectedBar.metric,
                        key: ValueKey(
                          'metric_${_activeAnalyticsMode}_${_selectedBarIndex}_${selectedBar.metric}',
                        ),
                        style: AppDesignTokens.display(
                          color: AppDesignTokens.inkPrimary,
                          letterSpacing: -0.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppDesignTokens.spaceSm),
              AnimatedMetricSwitcher(
                child: Container(
                  key: ValueKey(
                    'badge_${_activeAnalyticsMode}_${_selectedBarIndex}_${selectedBar.badge}',
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDesignTokens.spaceSm,
                    vertical: AppDesignTokens.spaceXs,
                  ),
                  decoration: const BoxDecoration(
                    color: AppDesignTokens.successBg,
                    borderRadius: AppDesignTokens.borderRadiusPill,
                  ),
                  child: Text(
                    selectedBar.badge,
                    style: AppDesignTokens.mono(
                      fontSize: AppDesignTokens.fontSizeSm,
                      color: AppDesignTokens.successText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDesignTokens.spaceMd),
          Container(
            padding: const EdgeInsets.only(top: AppDesignTokens.spaceMd),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppDesignTokens.hairlineBorder),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(chartBars.length, (index) {
                final bar = chartBars[index];
                final isSelected = index == _selectedBarIndex;
                final double fraction =
                    (bar.value / maxChartValue).clamp(0.22, 1.0);
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: index == chartBars.length - 1
                          ? 0
                          : AppDesignTokens.spaceSm,
                    ),
                    child: InkWell(
                      onTap: () => setState(() => _selectedBarIndex = index),
                      borderRadius: AppDesignTokens.borderRadiusSm,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: AppDesignTokens.chartBarAreaHeight,
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: KineticBarGrow(
                                animationKey: _activeAnalyticsMode,
                                index: index,
                                heightFraction: fraction,
                                maxHeight: AppDesignTokens.chartBarAreaHeight,
                                color: isSelected
                                    ? AppDesignTokens.primaryEmerald
                                    : AppDesignTokens.emeraldSoftBg,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppDesignTokens.spaceXs),
                          AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 180),
                            style: AppDesignTokens.mono(
                              fontSize: AppDesignTokens.fontSizeXs,
                              color: isSelected
                                  ? AppDesignTokens.primaryEmerald
                                  : AppDesignTokens.inkMuted,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                            child: Text(bar.dayShort),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsTab({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppDesignTokens.motionElasticBounce,
          curve: AppDesignTokens.curveElasticBounce,
          padding: const EdgeInsets.symmetric(
            vertical: AppDesignTokens.spaceSm,
            horizontal: AppDesignTokens.spaceXs,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? AppDesignTokens.primaryEmerald
                : Colors.transparent,
            borderRadius: AppDesignTokens.borderRadiusPill,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppDesignTokens.xs(
              fontWeight: FontWeight.w700,
              color: isSelected ? Colors.white : AppDesignTokens.inkMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTutorialSection(BuildContext context) {
    final activeStep = _tutorialSteps[_activeStepIndex];

    return ClipRRect(
      borderRadius: AppDesignTokens.borderRadiusMd,
      child: Container(
        decoration: BoxDecoration(
          color: AppDesignTokens.secondarySoft,
          borderRadius: AppDesignTokens.borderRadiusMd,
          border: Border.all(color: AppDesignTokens.secondaryTeal),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.14,
                  child: Image.asset(
                    'assets/images/banner_cara_kerja.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppDesignTokens.pageMargin),
              child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Cara Kerja TitipJalur',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppDesignTokens.title(
                    color: AppDesignTokens.onSecondarySoft,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppDesignTokens.spaceSm),
              InkWell(
                onTap: () => _showP2PExplanationDialog(context),
                borderRadius: AppDesignTokens.borderRadiusPill,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDesignTokens.spaceSm,
                    vertical: AppDesignTokens.spaceXs,
                  ),
                  decoration: const BoxDecoration(
                    color: AppDesignTokens.surfaceWhite,
                    borderRadius: AppDesignTokens.borderRadiusPill,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        PhosphorIconsBold.info,
                        size: 13,
                        color: AppDesignTokens.secondaryTeal,
                      ),
                      const SizedBox(width: AppDesignTokens.spaceXs),
                      Text(
                        'Info P2P',
                        style: AppDesignTokens.xs(
                          fontWeight: FontWeight.w700,
                          color: AppDesignTokens.secondaryTeal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDesignTokens.spaceMd),
          Row(
            children: List.generate(_tutorialSteps.length, (index) {
              final step = _tutorialSteps[index];
              final isSelected = index == _activeStepIndex;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index == _tutorialSteps.length - 1
                        ? 0
                        : AppDesignTokens.spaceXs,
                  ),
                  child: GestureDetector(
                    onTap: () => setState(() => _activeStepIndex = index),
                    child: AnimatedContainer(
                      duration: AppDesignTokens.motionElasticBounce,
                      curve: AppDesignTokens.curveElasticBounce,
                      padding: const EdgeInsets.symmetric(
                        vertical: AppDesignTokens.spaceSm,
                        horizontal: AppDesignTokens.spaceXs,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppDesignTokens.secondaryTeal
                            : AppDesignTokens.surfaceWhite,
                        borderRadius: AppDesignTokens.borderRadiusPill,
                      ),
                      child: Text(
                        step.shortTab,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppDesignTokens.xs(
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? Colors.white
                              : AppDesignTokens.onSecondarySoft,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppDesignTokens.spaceMd),
          AnimatedMetricSwitcher(
            child: Column(
              key: ValueKey(activeStep.stepNumber),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activeStep.title,
                  style: AppDesignTokens.subhead(
                    fontWeight: FontWeight.w700,
                    color: AppDesignTokens.onSecondarySoft,
                  ),
                ),
                const SizedBox(height: AppDesignTokens.spaceXs),
                Text(
                  activeStep.description,
                  style: AppDesignTokens.body(
                    color: AppDesignTokens.onSecondarySoft,
                    height: AppDesignTokens.lineHeightBody,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionsHeader(BuildContext context) {
    return StandardSectionHeader(
      title: 'Mau Titip Apa Hari Ini?',
      trailing: TextButton(
        onPressed: _openFeed,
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
            fontWeight: FontWeight.w700,
            color: AppDesignTokens.primaryEmerald,
          ),
        ),
      ),
    );
  }

  Widget _buildQuickCategoryGrid(
    BuildContext context, {
    bool isWide = false,
  }) {
    final items = ErrandCategorySpec.presets.take(8).toList();
    return SizedBox(
      height: 112,
      child: SingleChildScrollView(
        controller: _categoryScrollController,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: List.generate(items.length, (idx) {
            final spec = items[idx];
            return Padding(
              padding: EdgeInsets.only(
                right: idx == items.length - 1 ? 0 : AppDesignTokens.spaceSm,
              ),
              child: SizedBox(
                width: 112,
                child: Semantics(
                  button: true,
                  label: '${spec.quickTitle}, ${spec.quickSubtitle}',
                  child: ElasticTapScale(
                    onTap: () => _openCreateErrand(spec.key),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDesignTokens.spaceSm,
                        vertical: AppDesignTokens.spaceSm,
                      ),
                      decoration: BoxDecoration(
                        color: AppDesignTokens.surfaceWhite,
                        borderRadius: AppDesignTokens.borderRadiusDefault,
                        border: AppDesignTokens.flatHairline(),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: spec.backgroundColor,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              spec.icon,
                              size: 20,
                              color: spec.foregroundColor,
                            ),
                          ),
                          const SizedBox(height: AppDesignTokens.spaceXs),
                          Text(
                            spec.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: AppDesignTokens.xs(
                              color: AppDesignTokens.inkPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            spec.quickSubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: AppDesignTokens.xs(
                              color: AppDesignTokens.inkMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildEcosystemSummaryCard(
    BuildContext context, {
    required int openCount,
  }) {
    final displayCount = openCount > 0 ? '$openCount' : '24';

    return ElasticTapScale(
      onTap: _openFeed,
      child: Container(
        padding: const EdgeInsets.all(AppDesignTokens.pageMargin),
        decoration: const BoxDecoration(
          gradient: AppDesignTokens.brandHeroGradient,
          borderRadius: AppDesignTokens.borderRadiusMd,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Ringkasan Ekosistem Kampus',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppDesignTokens.title(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: AppDesignTokens.spaceSm),
                const Icon(
                  PhosphorIconsFill.leaf,
                  size: 19,
                  color: Color(0xFFD1FAE5),
                ),
              ],
            ),
            const SizedBox(height: AppDesignTokens.spaceMd),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryStatTile(
                    value: displayCount,
                    label: 'Titipan Aktif',
                  ),
                ),
                const SizedBox(width: AppDesignTokens.spaceSm),
                Expanded(
                  child: _buildSummaryStatTile(
                    value: '11 mnt',
                    label: 'Waktu Antar',
                  ),
                ),
                const SizedBox(width: AppDesignTokens.spaceSm),
                Expanded(
                  child: _buildSummaryStatTile(
                    value: '0 kg CO2',
                    label: 'Emisi Karbon',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryStatTile({
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppDesignTokens.spaceSm),
      decoration: const BoxDecoration(
        color: AppDesignTokens.emeraldDark,
        borderRadius: AppDesignTokens.borderRadiusSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppDesignTokens.mono(
              fontSize: AppDesignTokens.fontSizeBody,
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppDesignTokens.space2xs),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppDesignTokens.xs(
              color: const Color(0xFFD1FAE5),
              fontWeight: FontWeight.w500,
            ),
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
        shape: RoundedRectangleBorder(
          borderRadius: AppDesignTokens.borderRadiusLg,
          side: const BorderSide(color: AppDesignTokens.hairlineBorder),
        ),
        title: Row(
          children: [
            const Icon(
              PhosphorIconsBold.sparkle,
              color: AppDesignTokens.primaryEmerald,
            ),
            const SizedBox(width: AppDesignTokens.spaceSm),
            Text(
              'Tentang TitipJalur P2P',
              style: AppDesignTokens.subhead(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        content: Text(
          'TitipJalur menghubungkan mahasiswa Universitas Pradita yang sedang menuju kampus atau Scientia Business Park dengan teman yang butuh titip beli/antar barang searah — hemat ongkos dan nol emisi tambahan.',
          style: AppDesignTokens.sm(
            height: AppDesignTokens.lineHeightBody,
            color: AppDesignTokens.inkTertiary,
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: FilledButton.styleFrom(
              backgroundColor: AppDesignTokens.primaryEmerald,
              shape: const RoundedRectangleBorder(
                borderRadius: AppDesignTokens.borderRadiusPill,
              ),
            ),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }
}

class _TutorialStepData {
  final int stepNumber;
  final String shortTab;
  final String title;
  final String description;

  const _TutorialStepData({
    required this.stepNumber,
    required this.shortTab,
    required this.title,
    required this.description,
  });
}

class _WeeklyBarPoint {
  final String dayShort;
  final String dayFull;
  final double value;
  final String metric;
  final String badge;

  const _WeeklyBarPoint({
    required this.dayShort,
    required this.dayFull,
    required this.value,
    required this.metric,
    required this.badge,
  });
}
