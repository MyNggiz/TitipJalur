import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../controllers/errand_feed_notifier.dart';
import '../models/errand_model.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/user_preferences_service.dart';
import '../theme/app_design_tokens.dart';
import '../widgets/app_text_field.dart';
import '../widgets/motion_graphics.dart';
import '../widgets/primary_button.dart';
import '../widgets/responsive_container.dart';
import '../widgets/standard_page_header.dart';

class AccountSettingsScreen extends ConsumerStatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  ConsumerState<AccountSettingsScreen> createState() =>
      _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends ConsumerState<AccountSettingsScreen> {
  double _commuterRadius = UserPreferencesService.instance.commuterRadius;
  bool _offlineFirstMode = UserPreferencesService.instance.offlineFirstMode;
  bool _nearbyNotifications =
      UserPreferencesService.instance.nearbyNotifications;
  bool _autoRunnerMode = UserPreferencesService.instance.autoRunnerMode;
  int _withdrawnAmount = 0;

  @override
  void initState() {
    super.initState();
    UserPreferencesService.instance.load().then((_) {
      if (!mounted) return;
      setState(() {
        _commuterRadius = UserPreferencesService.instance.commuterRadius;
        _offlineFirstMode = UserPreferencesService.instance.offlineFirstMode;
        _nearbyNotifications =
            UserPreferencesService.instance.nearbyNotifications;
        _autoRunnerMode = UserPreferencesService.instance.autoRunnerMode;
      });
    });
  }

  void _showHistoryDialog(bool hasSeededActivity) {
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
              PhosphorIconsBold.clockCounterClockwise,
              color: AppDesignTokens.primaryEmerald,
              size: 20,
            ),
            const SizedBox(width: AppDesignTokens.spaceSm),
            Expanded(
              child: Text(
                'Riwayat Saldo',
                style: AppDesignTokens.title(color: AppDesignTokens.inkPrimary),
              ),
            ),
          ],
        ),
        content: hasSeededActivity
            ? const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _HistoryRow(title: 'Tip Antar Kopi SDC', amount: '+Rp 7.000'),
                  Divider(height: 16, color: AppDesignTokens.hairlineBorder),
                  _HistoryRow(
                    title: 'Tip Antar ATK Tower 1',
                    amount: '+Rp 5.000',
                  ),
                  Divider(height: 16, color: AppDesignTokens.hairlineBorder),
                  _HistoryRow(
                    title: 'Antar Geprek Kantin Scientia',
                    amount: '+Rp 4.500',
                  ),
                ],
              )
            : Text(
                'Belum ada riwayat transaksi untuk akun ini.',
                style: AppDesignTokens.sm(color: AppDesignTokens.inkMuted),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showWithdrawDialog(int availableBalance) {
    String selectedEwallet = 'GoPay';
    final amountController = TextEditingController(text: '50000');
    final accountController = TextEditingController(text: '081234567890');

    showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppDesignTokens.surfaceWhite,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: AppDesignTokens.borderRadiusLg,
                side: const BorderSide(color: AppDesignTokens.hairlineBorder),
              ),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppDesignTokens.spaceSm),
                    decoration: BoxDecoration(
                      color: AppDesignTokens.emeraldSoftBg,
                      borderRadius: AppDesignTokens.borderRadiusSm,
                    ),
                    child: const Icon(
                      PhosphorIconsBold.wallet,
                      color: AppDesignTokens.primaryEmerald,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppDesignTokens.spaceMd),
                  Expanded(
                    child: Text(
                      'Tarik Saldo Tip',
                      style: AppDesignTokens.title(
                        color: AppDesignTokens.inkPrimary,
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
                      'Saldo Tersedia: Rp ${_formatRupiah(availableBalance)}',
                      style: AppDesignTokens.mono(
                        fontSize: AppDesignTokens.fontSizeBody,
                        fontWeight: FontWeight.w700,
                        color: AppDesignTokens.primaryEmerald,
                      ),
                    ),
                    const SizedBox(height: AppDesignTokens.spaceLg),
                    Text(
                      'Pilih Metode Pencairan:',
                      style: AppDesignTokens.sm(
                        fontWeight: FontWeight.w600,
                        color: AppDesignTokens.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: AppDesignTokens.spaceSm),
                    Wrap(
                      spacing: AppDesignTokens.spaceSm,
                      runSpacing: AppDesignTokens.spaceXs,
                      children: ['GoPay', 'OVO', 'ShopeePay', 'DANA', 'BCA']
                          .map((method) {
                        final isSelected = selectedEwallet == method;
                        return ChoiceChip(
                          label: Text(method),
                          selected: isSelected,
                          selectedColor: AppDesignTokens.primaryEmerald,
                          backgroundColor: AppDesignTokens.surfaceSubtle,
                          side: BorderSide(
                            color: isSelected
                                ? AppDesignTokens.primaryEmerald
                                : AppDesignTokens.hairlineBorder,
                          ),
                          shape: const RoundedRectangleBorder(
                            borderRadius: AppDesignTokens.borderRadiusPill,
                          ),
                          showCheckmark: false,
                          labelStyle: AppDesignTokens.sm(
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : AppDesignTokens.inkSecondary,
                          ),
                          onSelected: (val) {
                            if (val) {
                              setDialogState(() => selectedEwallet = method);
                            }
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppDesignTokens.spaceLg),
                    AppTextField(
                      label: 'Nomor Akun / Rekening',
                      controller: accountController,
                      borderRadius: AppDesignTokens.radiusDefault,
                    ),
                    const SizedBox(height: AppDesignTokens.spaceMd),
                    AppTextField(
                      label: 'Nominal Penarikan (Rp)',
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      borderRadius: AppDesignTokens.radiusDefault,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppDesignTokens.primaryEmerald,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppDesignTokens.borderRadiusPill,
                    ),
                  ),
                  onPressed: () {
                    final amount = int.tryParse(amountController.text) ?? 0;
                    if (amount > 0 && amount <= availableBalance) {
                      setState(() => _withdrawnAmount += amount);
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Pencairan Rp $amount ke $selectedEwallet berhasil diproses!',
                          ),
                          backgroundColor: AppDesignTokens.primaryEmerald,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  child: const Text('Tarik Sekarang'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppDesignTokens.surfaceWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppDesignTokens.borderRadiusLg,
          side: const BorderSide(color: AppDesignTokens.hairlineBorder),
        ),
        title: Text(
          'Keluar dari Akun?',
          style: AppDesignTokens.title(),
        ),
        content: Text(
          'Anda perlu masuk kembali menggunakan Email Kampus Pradita.',
          style: AppDesignTokens.body(color: AppDesignTokens.inkSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppDesignTokens.dangerText,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: const RoundedRectangleBorder(
                borderRadius: AppDesignTokens.borderRadiusPill,
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, Keluar'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await AuthService.instance.logout();
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (route) => false,
      );
    }
  }

  String _formatRupiah(int amount) {
    return amount.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
        );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    final hasSeededActivity = AuthService.hasSeededActivity(user);
    final userName = user?.name ?? 'Muhammad Naufal Fahrel';
    final userEmail = user?.email ?? AuthService.defaultTestEmail;
    final userRole = user?.role ?? 'Mahasiswa';
    final userNim = (user?.nim != null && user!.nim!.isNotEmpty)
        ? user.nim!
        : (hasSeededActivity ? '22051204001' : '-');
    final userInitial = userName.isNotEmpty ? userName[0].toUpperCase() : 'M';
    final bool isRunnerMode = userRole == 'Runner';
    final errands = ref.watch(errandFeedNotifierProvider).valueOrNull ?? const [];
    final completedErrands = errands.where((e) {
      if (e.status != OrderStatus.completed) return false;
      if (hasSeededActivity) return true;
      final uid = user?.id ?? '';
      final uname = user?.name.toLowerCase().trim() ?? '';
      return (uid.isNotEmpty && e.runnerId == uid) ||
          (uname.isNotEmpty && e.runnerName?.toLowerCase().trim() == uname);
    }).toList();
    final int liveCompleted = completedErrands.length;
    final int liveTipSum =
        completedErrands.fold<int>(0, (sum, e) => sum + e.tip);
    final int totalDoneDisplay =
        hasSeededActivity ? 28 + liveCompleted : liveCompleted;
    final String totalTipDisplay = hasSeededActivity
        ? (liveTipSum > 0
            ? 'Rp ${_formatRupiah(310000 + liveTipSum)}'
            : 'Rp 310rb')
        : 'Rp ${_formatRupiah(liveTipSum)}';
    final int baseBalance = hasSeededActivity ? 145000 : 0;
    final int availableBalance =
        (baseBalance + liveTipSum - _withdrawnAmount).clamp(0, 999999999);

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
                  child: StandardPageHeader(
                    title: 'Akun Mahasiswa',
                    subtitle: 'NIM $userNim • $userRole',
                    actions: [
                      HeaderCircleAction(
                        icon: PhosphorIconsBold.pencilSimple,
                        iconColor: AppDesignTokens.primaryEmerald,
                        tooltip: 'Edit Profil',
                        onTap: () async {
                          await Navigator.pushNamed(context, AppRoutes.profile);
                          if (mounted) setState(() {});
                        },
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: AppDesignTokens.pageHorizontalInsets,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final bool isWide = constraints.maxWidth >= 680;
                      final walletCard = KineticPopEntry(
                        index: 1,
                        child: ClipRRect(
                          borderRadius: AppDesignTokens.borderRadiusLg,
                          child: Container(
                            decoration: const BoxDecoration(
                              gradient: AppDesignTokens.brandHeroGradient,
                            ),
                            child: Stack(
                              children: [
                                Positioned(
                                  right: -12,
                                  bottom: -18,
                                  child: IgnorePointer(
                                    child: Opacity(
                                      opacity: 0.24,
                                      child: Image.asset(
                                        'assets/images/wallet_komuter_pass.png',
                                        width: 156,
                                        height: 156,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            const SizedBox.shrink(),
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(
                                    AppDesignTokens.pageMargin,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Komuter Pass • Saldo Tip',
                                                  style: AppDesignTokens.xs(
                                                    color: const Color(
                                                      0xFFD1FAE5,
                                                    ),
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                        const SizedBox(
                                          height: AppDesignTokens.spaceXs,
                                        ),
                                        Text(
                                          'Rp ${_formatRupiah(availableBalance)}',
                                          style: AppDesignTokens.display(
                                            color: Colors.white,
                                            letterSpacing: -0.8,
                                          ),
                                        ),
                                        const SizedBox(
                                          height: AppDesignTokens.spaceXs,
                                        ),
                                        Text(
                                          '$userName • $userEmail',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppDesignTokens.xs(
                                            color: const Color(0xFFA7F3D0),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppDesignTokens.spaceMd),
                                  Container(
                                    width: AppDesignTokens.controlHeightMd,
                                    height: AppDesignTokens.controlHeightMd,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.2),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        userInitial,
                                        style: AppDesignTokens.title(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppDesignTokens.spaceLg),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () =>
                                          _showWithdrawDialog(availableBalance),
                                      icon: const Icon(
                                        PhosphorIconsBold.arrowUpRight,
                                        size: 15,
                                      ),
                                      label: const Text('Tarik Saldo'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        foregroundColor:
                                            AppDesignTokens.primaryEmerald,
                                        elevation: 0,
                                        minimumSize: const Size(0, 44),
                                        shape: const RoundedRectangleBorder(
                                          borderRadius:
                                              AppDesignTokens.borderRadiusPill,
                                        ),
                                        textStyle: AppDesignTokens.sm(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppDesignTokens.spaceSm),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () =>
                                          _showHistoryDialog(hasSeededActivity),
                                      icon: const Icon(
                                        PhosphorIconsBold.clockCounterClockwise,
                                        size: 15,
                                      ),
                                      label: const Text('Riwayat'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppDesignTokens.emeraldDark,
                                        foregroundColor: const Color(0xFFD1FAE5),
                                        elevation: 0,
                                        minimumSize: const Size(0, 44),
                                        shape: const RoundedRectangleBorder(
                                          borderRadius:
                                              AppDesignTokens.borderRadiusPill,
                                        ),
                                        textStyle: AppDesignTokens.sm(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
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
                        ),
                      );

                      final roleAndStats = KineticPopEntry(
                        index: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(AppDesignTokens.spaceXs),
                              decoration: BoxDecoration(
                                color: AppDesignTokens.surfaceWhite,
                                borderRadius: AppDesignTokens.borderRadiusPill,
                                border: AppDesignTokens.flatHairline(),
                              ),
                              child: Row(
                                children: [
                                  _buildRoleTab(
                                    label: 'Mode Pemohon',
                                    isSelected: !isRunnerMode,
                                    onTap: () async {
                                      await AuthService.instance
                                          .switchRole('Mahasiswa');
                                      if (mounted) setState(() {});
                                    },
                                  ),
                                  _buildRoleTab(
                                    label: 'Mode Komuter',
                                    isSelected: isRunnerMode,
                                    onTap: () async {
                                      await AuthService.instance
                                          .switchRole('Runner');
                                      if (mounted) setState(() {});
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppDesignTokens.spaceMd),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildStatTile(
                                    value: '$totalDoneDisplay',
                                    label: 'Titipan Selesai',
                                    valueColor: AppDesignTokens.inkPrimary,
                                  ),
                                ),
                                const SizedBox(width: AppDesignTokens.spaceSm),
                                Expanded(
                                  child: _buildStatTile(
                                    value: totalTipDisplay,
                                    label: 'Tip Terkumpul',
                                    valueColor: AppDesignTokens.primaryEmerald,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (isWide)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 6, child: walletCard),
                                const SizedBox(width: AppDesignTokens.spaceLg),
                                Expanded(flex: 5, child: roleAndStats),
                              ],
                            )
                          else ...[
                            walletCard,
                            const SizedBox(height: AppDesignTokens.spaceLg),
                            roleAndStats,
                          ],
                          const SizedBox(height: AppDesignTokens.spaceLg),

                          // 4. Recent Wallet Activity
                          KineticPopEntry(
                            index: 3,
                            child: _buildRecentTransactionsSection(
                              hasSeededActivity: hasSeededActivity,
                            ),
                          ),
                          const SizedBox(height: AppDesignTokens.spaceLg),

                // 5. Preferences & Profile shortcut
                KineticPopEntry(
                  index: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Preferensi Perjalanan & Layanan',
                        style: AppDesignTokens.subhead(
                          fontWeight: FontWeight.w700,
                          color: AppDesignTokens.inkPrimary,
                        ),
                      ),
                      const SizedBox(height: AppDesignTokens.spaceMd),
                      Container(
                        decoration: BoxDecoration(
                          color: AppDesignTokens.surfaceWhite,
                          borderRadius: AppDesignTokens.borderRadiusMd,
                          border: AppDesignTokens.flatHairline(),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: AppDesignTokens.borderRadiusMd,
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: AppDesignTokens.cardPadding,
                                  vertical: AppDesignTokens.spaceXs,
                                ),
                                visualDensity: VisualDensity.compact,
                                leading: const Icon(
                                  PhosphorIconsBold.userCircleGear,
                                  color: AppDesignTokens.primaryEmerald,
                                  size: 21,
                                ),
                                title: Text(
                                  'Perbarui Informasi Profil',
                                  style: AppDesignTokens.sm(
                                    fontWeight: FontWeight.w600,
                                    color: AppDesignTokens.inkPrimary,
                                  ),
                                ),
                                subtitle: Text(
                                  'Ubah nama, NIM, email kampus & peran aktif',
                                  style: AppDesignTokens.xs(
                                    color: AppDesignTokens.inkMuted,
                                  ),
                                ),
                                trailing: const Icon(
                                  PhosphorIconsBold.caretRight,
                                  size: 16,
                                ),
                                onTap: () async {
                                  await Navigator.pushNamed(
                                    context,
                                    AppRoutes.profile,
                                  );
                                  if (mounted) setState(() {});
                                },
                              ),
                              const Divider(
                                height: 1,
                                indent: AppDesignTokens.cardPadding,
                                endIndent: AppDesignTokens.cardPadding,
                                color: AppDesignTokens.hairlineBorder,
                              ),
                              ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: AppDesignTokens.cardPadding,
                                  vertical: AppDesignTokens.spaceXs,
                                ),
                                visualDensity: VisualDensity.compact,
                                leading: const Icon(
                                  PhosphorIconsBold.compass,
                                  color: AppDesignTokens.primaryEmerald,
                                  size: 21,
                                ),
                                title: Text(
                                  'Radius Komuter Default',
                                  style: AppDesignTokens.sm(
                                    fontWeight: FontWeight.w600,
                                    color: AppDesignTokens.inkPrimary,
                                  ),
                                ),
                                subtitle: Text(
                                  '${_commuterRadius.toStringAsFixed(1)} km dari posisi rute',
                                  style: AppDesignTokens.xs(
                                    color: AppDesignTokens.inkMuted,
                                  ),
                                ),
                                trailing: SizedBox(
                                  width: 110,
                                  child: Slider(
                                    value: _commuterRadius,
                                    min: 0.5,
                                    max: 5.0,
                                    divisions: 9,
                                    activeColor: AppDesignTokens.primaryEmerald,
                                    onChanged: (val) {
                                      setState(() => _commuterRadius = val);
                                      UserPreferencesService.instance
                                          .setCommuterRadius(val);
                                    },
                                  ),
                                ),
                              ),
                              const Divider(
                                height: 1,
                                indent: AppDesignTokens.cardPadding,
                                endIndent: AppDesignTokens.cardPadding,
                                color: AppDesignTokens.hairlineBorder,
                              ),
                              SwitchListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: AppDesignTokens.cardPadding,
                                  vertical: AppDesignTokens.spaceXs,
                                ),
                                visualDensity: VisualDensity.compact,
                                activeThumbColor: AppDesignTokens.primaryEmerald,
                                secondary: const Icon(
                                  PhosphorIconsBold.wifiSlash,
                                  color: AppDesignTokens.primaryEmerald,
                                  size: 21,
                                ),
                                title: Text(
                                  'Mode Offline-First (Hemat Sinyal)',
                                  style: AppDesignTokens.sm(
                                    fontWeight: FontWeight.w600,
                                    color: AppDesignTokens.inkPrimary,
                                  ),
                                ),
                                subtitle: Text(
                                  'Otomatis simpan antrean saat koneksi kampus terputus',
                                  style: AppDesignTokens.xs(
                                    color: AppDesignTokens.inkMuted,
                                  ),
                                ),
                                value: _offlineFirstMode,
                                onChanged: (val) {
                                  setState(() => _offlineFirstMode = val);
                                  UserPreferencesService.instance
                                      .setOfflineFirstMode(val);
                                },
                              ),
                              const Divider(
                                height: 1,
                                indent: AppDesignTokens.cardPadding,
                                endIndent: AppDesignTokens.cardPadding,
                                color: AppDesignTokens.hairlineBorder,
                              ),
                              SwitchListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: AppDesignTokens.cardPadding,
                                  vertical: AppDesignTokens.spaceXs,
                                ),
                                visualDensity: VisualDensity.compact,
                                activeThumbColor: AppDesignTokens.primaryEmerald,
                                secondary: const Icon(
                                  PhosphorIconsBold.bell,
                                  color: AppDesignTokens.primaryEmerald,
                                  size: 21,
                                ),
                                title: Text(
                                  'Notifikasi Titipan Searah',
                                  style: AppDesignTokens.sm(
                                    fontWeight: FontWeight.w600,
                                    color: AppDesignTokens.inkPrimary,
                                  ),
                                ),
                                subtitle: Text(
                                  'Kirim alarm lokal saat ada pesanan di sekitar Scientia',
                                  style: AppDesignTokens.xs(
                                    color: AppDesignTokens.inkMuted,
                                  ),
                                ),
                                value: _nearbyNotifications,
                                onChanged: (val) {
                                  setState(() => _nearbyNotifications = val);
                                  UserPreferencesService.instance
                                      .setNearbyNotifications(val);
                                },
                              ),
                              const Divider(
                                height: 1,
                                indent: AppDesignTokens.cardPadding,
                                endIndent: AppDesignTokens.cardPadding,
                                color: AppDesignTokens.hairlineBorder,
                              ),
                              SwitchListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: AppDesignTokens.cardPadding,
                                  vertical: AppDesignTokens.spaceXs,
                                ),
                                visualDensity: VisualDensity.compact,
                                activeThumbColor: AppDesignTokens.primaryEmerald,
                                secondary: const Icon(
                                  PhosphorIconsBold.moped,
                                  color: AppDesignTokens.primaryEmerald,
                                  size: 21,
                                ),
                                title: Text(
                                  'Status Runner Otomatis',
                                  style: AppDesignTokens.sm(
                                    fontWeight: FontWeight.w600,
                                    color: AppDesignTokens.inkPrimary,
                                  ),
                                ),
                                subtitle: Text(
                                  'Tampilkan status aktif di rute perjalanan menuju gedung',
                                  style: AppDesignTokens.xs(
                                    color: AppDesignTokens.inkMuted,
                                  ),
                                ),
                                value: _autoRunnerMode,
                                onChanged: (val) async {
                                  setState(() => _autoRunnerMode = val);
                                  await UserPreferencesService.instance
                                      .setAutoRunnerMode(val);
                                  if (mounted) setState(() {});
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDesignTokens.spaceLg),

                // 6. Informasi & Bantuan
                Container(
                  decoration: BoxDecoration(
                    color: AppDesignTokens.surfaceWhite,
                    borderRadius: AppDesignTokens.borderRadiusMd,
                    border: AppDesignTokens.flatHairline(),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: AppDesignTokens.borderRadiusMd,
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppDesignTokens.cardPadding,
                            vertical: AppDesignTokens.spaceXs,
                          ),
                          leading: const Icon(
                            PhosphorIconsBold.bookOpenText,
                            color: AppDesignTokens.inkMuted,
                          ),
                          title: Text(
                            'Panduan Komuter & Etika Titip',
                            style: AppDesignTokens.sm(
                              fontWeight: FontWeight.w600,
                              color: AppDesignTokens.inkPrimary,
                            ),
                          ),
                          trailing: const Icon(
                            PhosphorIconsBold.caretRight,
                            size: 16,
                          ),
                          onTap: () {
                            showDialog<void>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                backgroundColor: AppDesignTokens.surfaceWhite,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: AppDesignTokens.borderRadiusLg,
                                  side: const BorderSide(
                                    color: AppDesignTokens.hairlineBorder,
                                  ),
                                ),
                                title: const Text('Etika Penitipan Kampus'),
                                content: const Text(
                                  '1. Kompensasi tip minimal Rp 2.000 untuk menghargai rute teman.\n'
                                  '2. Pastikan titik penjemputan dan pengantaran jelas.\n'
                                  '3. Segera konfirmasi dan selesaikan pesanan setelah barang tiba.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx),
                                    child: const Text('Tutup'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const Divider(
                          height: 1,
                          indent: AppDesignTokens.cardPadding,
                          endIndent: AppDesignTokens.cardPadding,
                          color: AppDesignTokens.hairlineBorder,
                        ),
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppDesignTokens.cardPadding,
                            vertical: AppDesignTokens.spaceXs,
                          ),
                          leading: const Icon(
                            PhosphorIconsBold.info,
                            color: AppDesignTokens.inkMuted,
                          ),
                          title: Text(
                            'Versi Aplikasi',
                            style: AppDesignTokens.sm(
                              fontWeight: FontWeight.w600,
                              color: AppDesignTokens.inkPrimary,
                            ),
                          ),
                          trailing: Text(
                            'v1.1.0+2',
                            style: AppDesignTokens.mono(
                              fontSize: AppDesignTokens.fontSizeSm,
                              color: AppDesignTokens.inkMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppDesignTokens.spaceLg),

                // 7. Logout CTA
                PrimaryButton(
                  label: 'Keluar dari Akun',
                  icon: PhosphorIconsBold.signOut,
                  borderRadius: AppDesignTokens.radiusPill,
                  color: AppDesignTokens.dangerText,
                  isOutlined: true,
                  height: 48,
                  onPressed: _handleLogout,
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

  Widget _buildRoleTab({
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
          padding: const EdgeInsets.symmetric(vertical: AppDesignTokens.spaceSm),
          decoration: BoxDecoration(
            color: isSelected
                ? AppDesignTokens.secondaryTeal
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

  Widget _buildStatTile({
    required String value,
    required String label,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppDesignTokens.pageMargin),
      decoration: BoxDecoration(
        color: AppDesignTokens.surfaceWhite,
        borderRadius: AppDesignTokens.borderRadiusMd,
        border: AppDesignTokens.flatHairline(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: AppDesignTokens.mono(
              fontSize: AppDesignTokens.fontSizeTitle,
              color: valueColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppDesignTokens.spaceXs),
          Text(
            label,
            style: AppDesignTokens.sm(
              color: AppDesignTokens.inkMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTransactionsSection({
    required bool hasSeededActivity,
  }) {
    const items = [
      (
        title: 'Antar Kopi · Summarecon Digital Center',
        time: 'Hari ini, 09:15',
        amount: '+Rp 7.000',
        category: 'Kopi',
      ),
      (
        title: 'Cetak Laporan · Pradita Tower 1',
        time: 'Kemarin, 15:40',
        amount: '+Rp 5.000',
        category: 'ATK',
      ),
      (
        title: 'Nasi Geprek · Kantin Scientia',
        time: '2 hari lalu, 11:20',
        amount: '+Rp 4.500',
        category: 'Makanan',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Aktivitas Dompet Terbaru',
          style: AppDesignTokens.subhead(
            fontWeight: FontWeight.w700,
            color: AppDesignTokens.inkPrimary,
          ),
        ),
        const SizedBox(height: AppDesignTokens.spaceMd),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppDesignTokens.surfaceWhite,
            borderRadius: AppDesignTokens.borderRadiusMd,
            border: AppDesignTokens.flatHairline(),
          ),
          child: !hasSeededActivity
              ? Padding(
                  padding: const EdgeInsets.all(AppDesignTokens.pageMargin),
                  child: Row(
                    children: [
                      const Icon(
                        PhosphorIconsRegular.receipt,
                        size: AppDesignTokens.iconMd,
                        color: AppDesignTokens.inkMuted,
                      ),
                      const SizedBox(width: AppDesignTokens.spaceMd),
                      Expanded(
                        child: Text(
                          'Belum ada aktivitas dompet atau log penggunaan.',
                          style: AppDesignTokens.sm(
                            color: AppDesignTokens.inkMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
            children: List.generate(items.length, (i) {
              final entry = items[i];
              final spec = ErrandCategorySpec.resolve(entry.category);
              return Column(
                children: [
                  Padding(
                    padding: AppDesignTokens.cardCompactInsets,
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: spec.backgroundColor,
                          child: Icon(
                            spec.icon,
                            size: 17,
                            color: spec.foregroundColor,
                          ),
                        ),
                        const SizedBox(width: AppDesignTokens.spaceMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppDesignTokens.sm(
                                  fontWeight: FontWeight.w600,
                                  color: AppDesignTokens.inkPrimary,
                                ),
                              ),
                              const SizedBox(height: AppDesignTokens.spaceXs),
                              Text(
                                entry.time,
                                style: AppDesignTokens.xs(
                                  color: AppDesignTokens.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppDesignTokens.spaceSm),
                        Text(
                          entry.amount,
                          style: AppDesignTokens.mono(
                            fontSize: AppDesignTokens.fontSizeBody,
                            fontWeight: FontWeight.w700,
                            color: AppDesignTokens.primaryEmerald,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (i < items.length - 1)
                    const Divider(
                      height: 1,
                      indent: AppDesignTokens.space3xl +
                          AppDesignTokens.sectionSpacing,
                      endIndent: AppDesignTokens.cardPadding,
                      color: AppDesignTokens.hairlineBorder,
                    ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _HistoryRow extends StatelessWidget {
  final String title;
  final String amount;

  const _HistoryRow({required this.title, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: AppDesignTokens.sm(color: AppDesignTokens.inkPrimary),
          ),
        ),
        Text(
          amount,
          style: AppDesignTokens.mono(
            fontSize: AppDesignTokens.fontSizeSm,
            color: AppDesignTokens.primaryEmerald,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
