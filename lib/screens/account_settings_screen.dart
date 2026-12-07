import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../models/errand_model.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../theme/app_design_tokens.dart';
import '../widgets/app_text_field.dart';
import '../widgets/emerald_stage_header.dart';
import '../widgets/fade_slide_entry.dart';
import '../widgets/primary_button.dart';
import '../widgets/responsive_container.dart';
class AccountSettingsScreen extends ConsumerStatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  ConsumerState<AccountSettingsScreen> createState() =>
      _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends ConsumerState<AccountSettingsScreen> {
  double _commuterRadius = 2.0;
  bool _offlineFirstMode = true;
  bool _nearbyNotifications = true;
  bool _autoRunnerMode = false;
  int _walletBalance = 82000;

  void _showWithdrawDialog() {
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
              shape: const RoundedRectangleBorder(
                borderRadius: AppDesignTokens.borderRadiusCard,
              ),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppDesignTokens.spaceSm),
                    decoration: BoxDecoration(
                      color: AppDesignTokens.primaryEmerald
                          .withValues(alpha: 0.1),
                      borderRadius: AppDesignTokens.borderRadiusSm,
                    ),
                    child: const Icon(
                      PhosphorIconsBold.wallet,
                      color: AppDesignTokens.primaryEmerald,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: AppDesignTokens.spaceMd),
                  Text(
                    'Tarik Saldo Tip',
                    style: AppDesignTokens.title(
                      color: AppDesignTokens.inkPrimary,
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
                      'Saldo Tersedia: Rp ${_walletBalance.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                      style: AppDesignTokens.sm(
                        fontWeight: FontWeight.w600,
                        color: AppDesignTokens.primaryEmerald,
                        tabular: true,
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
                      children: ['GoPay', 'OVO', 'ShopeePay', 'DANA', 'BCA']
                          .map((method) {
                        final isSelected = selectedEwallet == method;
                        return ChoiceChip(
                          label: Text(method),
                          selected: isSelected,
                          selectedColor: AppDesignTokens.primaryEmerald,
                          backgroundColor: AppDesignTokens.surfaceMuted,
                          side: BorderSide.none,
                          shape: const RoundedRectangleBorder(
                            borderRadius: AppDesignTokens.borderRadiusSm,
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
                      borderRadius: AppDesignTokens.radiusSm,
                    ),
                    const SizedBox(height: AppDesignTokens.spaceMd),
                    AppTextField(
                      label: 'Nominal Penarikan (Rp)',
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      borderRadius: AppDesignTokens.radiusSm,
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
                      borderRadius: AppDesignTokens.borderRadiusSm,
                    ),
                  ),
                  onPressed: () {
                    final amount = int.tryParse(amountController.text) ?? 0;
                    if (amount > 0 && amount <= _walletBalance) {
                      setState(() => _walletBalance -= amount);
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Pencairan Rp $amount ke $selectedEwallet berhasil diproses!',
                          ),
                          backgroundColor: AppDesignTokens.primaryEmerald,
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
        shape: const RoundedRectangleBorder(
          borderRadius: AppDesignTokens.borderRadiusCard,
        ),
        title: Text(
          'Konfirmasi Keluar',
          style: AppDesignTokens.title(),
        ),
        content: Text(
          'Apakah Anda yakin ingin keluar dari akun TitipJalur?',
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
                borderRadius: AppDesignTokens.borderRadiusSm,
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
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
    final theme = Theme.of(context);
    final user = AuthService.instance.currentUser;
    final userName = user?.name ?? 'Muhammad Naufal Fahrel';
    final userEmail = user?.email ?? 'mhs@kampus.ac.id';
    final userRole = user?.role ?? 'Mahasiswa Komuter';
    final userNim = (user?.nim != null && user!.nim!.isNotEmpty)
        ? user.nim!
        : '22051204001';
    final userInitial = userName.isNotEmpty ? userName[0].toUpperCase() : 'M';

    return Scaffold(
      backgroundColor: AppDesignTokens.surfaceWhite,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Curved Emerald Atmospheric Wallet Header (Reference Screen 1 & 4)
            EmeraldStageHeader(
              child: ResponsiveContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Profile Row + Frosted Edit Profile Action
                    FadeSlideEntry.staggered(
                      index: 0,
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 21,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.2),
                            child: Text(
                              userInitial,
                              style: AppDesignTokens.subhead(
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppDesignTokens.spaceMd),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  userName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppDesignTokens.subhead(
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: AppDesignTokens.spaceXs),
                                Text(
                                  '$userEmail • $userRole',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppDesignTokens.xs(
                                    color: const Color(0xFFD1FAE5),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppDesignTokens.spaceSm),
                          FrostedCircleIcon(
                            icon: PhosphorIconsBold.pencilSimple,
                            tooltip: 'Edit Profil',
                            onPressed: () {
                              Navigator.pushNamed(context, AppRoutes.profile);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDesignTokens.sectionSpacing),

                    // Balance Readout
                    FadeSlideEntry.staggered(
                      index: 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'Dompet Komuter Kampus',
                            style: AppDesignTokens.sm(
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFFD1FAE5),
                            ),
                          ),
                          const SizedBox(height: AppDesignTokens.spaceXs),
                          Text(
                            'Rp ${_formatRupiah(_walletBalance)}',
                            style: AppDesignTokens.display(
                              color: Colors.white,
                              letterSpacing: -0.8,
                            ),
                          ),
                          const SizedBox(height: AppDesignTokens.spaceSm),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDesignTokens.spaceMd,
                              vertical: AppDesignTokens.spaceXs,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: AppDesignTokens.borderRadiusPill,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  PhosphorIconsBold.trendUp,
                                  color: Color(0xFFA7F3D0),
                                  size: 13,
                                ),
                                const SizedBox(width: AppDesignTokens.spaceXs),
                                Flexible(
                                  child: Text(
                                    '+Rp 12.500 minggu ini • P2P Terjamin',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppDesignTokens.xs(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDesignTokens.sectionSpacing),

                    // Sleek Matte Obsidian & Emerald Metallic Commuter Card
                    FadeSlideEntry.staggered(
                      index: 1,
                      child: _buildCommuterPassCard(
                        userName: userName,
                        userNim: userNim,
                        userRole: userRole,
                      ),
                    ),
                    const SizedBox(height: AppDesignTokens.spaceLg),

                    // Two Frosted Pill Actions inside base of curved header
                    FadeSlideEntry.staggered(
                      index: 2,
                      child: Row(
                        children: [
                          Expanded(
                            child: FrostedPillButton(
                              icon: PhosphorIconsBold.arrowUpRight,
                              label: 'Tarik Saldo',
                              onPressed: _showWithdrawDialog,
                            ),
                          ),
                          const SizedBox(width: AppDesignTokens.spaceMd),
                          Expanded(
                            child: FrostedPillButton(
                              icon: PhosphorIconsBold.arrowDownLeft,
                              label: 'Riwayat',
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Riwayat tip: 14 titipan berhasil diselesaikan.',
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 2. Clean White Lower Body (Recent Wallet Activity + Preferences + Logout)
            ResponsiveContainer(
              padding: const EdgeInsets.fromLTRB(
                AppDesignTokens.pageMargin,
                AppDesignTokens.sectionSpacing,
                AppDesignTokens.pageMargin,
                AppDesignTokens.space3xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Recent Wallet Transactions (Reference Screen 4)
                  FadeSlideEntry.staggered(
                    index: 2,
                    child: _buildRecentTransactionsSection(),
                  ),
                  const SizedBox(height: AppDesignTokens.sectionSpacingLg),

                  // 3. Preferensi Perjalanan & Aplikasi
                  FadeSlideEntry.staggered(
                    index: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Preferensi Perjalanan & Layanan',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontSize: AppDesignTokens.fontSizeSubhead,
                            fontWeight: FontWeight.w700,
                            color: AppDesignTokens.inkPrimary,
                          ),
                        ),
                        const SizedBox(height: AppDesignTokens.spaceMd),
                        Container(
                          decoration: const BoxDecoration(
                            color: AppDesignTokens.surfaceSubtle,
                            borderRadius: AppDesignTokens.borderRadiusCard,
                            boxShadow: AppDesignTokens.shadowCard,
                          ),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: AppDesignTokens.borderRadiusCard,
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
                                      onChanged: (val) =>
                                          setState(() => _commuterRadius = val),
                                    ),
                                  ),
                                ),
                                const Divider(
                                  height: 1,
                                  indent: AppDesignTokens.cardPadding,
                                  endIndent: AppDesignTokens.cardPadding,
                                  color: AppDesignTokens.hairlineSubtle,
                                ),
                                SwitchListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: AppDesignTokens.cardPadding,
                                    vertical: AppDesignTokens.spaceXs,
                                  ),
                                  visualDensity: VisualDensity.compact,
                                  activeColor: AppDesignTokens.primaryEmerald,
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
                                    'Otomatis simpan antrean ke basis data lokal saat koneksi kampus terputus',
                                    style: AppDesignTokens.xs(
                                      color: AppDesignTokens.inkMuted,
                                    ),
                                  ),
                                  value: _offlineFirstMode,
                                  onChanged: (val) =>
                                      setState(() => _offlineFirstMode = val),
                                ),
                                const Divider(
                                  height: 1,
                                  indent: AppDesignTokens.cardPadding,
                                  endIndent: AppDesignTokens.cardPadding,
                                  color: AppDesignTokens.hairlineSubtle,
                                ),
                                SwitchListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: AppDesignTokens.cardPadding,
                                    vertical: AppDesignTokens.spaceXs,
                                  ),
                                  visualDensity: VisualDensity.compact,
                                  activeColor: AppDesignTokens.primaryEmerald,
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
                                    'Kirim alarm lokal saat ada pesanan baru di kantin/titik yang Anda lewati',
                                    style: AppDesignTokens.xs(
                                      color: AppDesignTokens.inkMuted,
                                    ),
                                  ),
                                  value: _nearbyNotifications,
                                  onChanged: (val) => setState(
                                    () => _nearbyNotifications = val,
                                  ),
                                ),
                                const Divider(
                                  height: 1,
                                  indent: AppDesignTokens.cardPadding,
                                  endIndent: AppDesignTokens.cardPadding,
                                  color: AppDesignTokens.hairlineSubtle,
                                ),
                                SwitchListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: AppDesignTokens.cardPadding,
                                    vertical: AppDesignTokens.spaceXs,
                                  ),
                                  visualDensity: VisualDensity.compact,
                                  activeColor: AppDesignTokens.primaryEmerald,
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
                                    'Tampilkan status aktif di rute perjalanan menuju kelas/gedung',
                                    style: AppDesignTokens.xs(
                                      color: AppDesignTokens.inkMuted,
                                    ),
                                  ),
                                  value: _autoRunnerMode,
                                  onChanged: (val) =>
                                      setState(() => _autoRunnerMode = val),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDesignTokens.sectionSpacingLg),

                  // 4. Informasi & Bantuan
                  FadeSlideEntry.staggered(
                    index: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Informasi & Bantuan',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontSize: AppDesignTokens.fontSizeSubhead,
                            fontWeight: FontWeight.w700,
                            color: AppDesignTokens.inkPrimary,
                          ),
                        ),
                        const SizedBox(height: AppDesignTokens.spaceMd),
                        Container(
                          decoration: const BoxDecoration(
                            color: AppDesignTokens.surfaceSubtle,
                            borderRadius: AppDesignTokens.borderRadiusCard,
                            boxShadow: AppDesignTokens.shadowCard,
                          ),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: AppDesignTokens.borderRadiusCard,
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
                                        backgroundColor:
                                            AppDesignTokens.surfaceWhite,
                                        elevation: 0,
                                        shape: const RoundedRectangleBorder(
                                          borderRadius:
                                              AppDesignTokens.borderRadiusCard,
                                        ),
                                        title: const Text(
                                          'Etika Penitipan Kampus',
                                        ),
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
                                  color: AppDesignTokens.hairlineSubtle,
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
                                    style: AppDesignTokens.xs(
                                      color: AppDesignTokens.inkSubtle,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDesignTokens.sectionSpacingLg),

                  // 5. Tombol Keluar Akun
                  FadeSlideEntry.staggered(
                    index: 4,
                    child: PrimaryButton(
                      label: 'Keluar dari Akun',
                      icon: PhosphorIconsBold.signOut,
                      color: AppDesignTokens.dangerText,
                      isOutlined: true,
                      height: 48,
                      onPressed: _handleLogout,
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

  Widget _buildCommuterPassCard({
    required String userName,
    required String userNim,
    required String userRole,
  }) {
    return Container(
      height: 146,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppDesignTokens.inkStrong,
            Color(0xFF18181B),
            AppDesignTokens.emeraldDark,
          ],
        ),
        borderRadius: AppDesignTokens.borderRadiusCard,
        boxShadow: AppDesignTokens.shadowElevated,
      ),
      child: Stack(
        children: [
          Positioned(
            right: -24,
            bottom: -24,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppDesignTokens.emeraldBright.withValues(alpha: 0.16),
              ),
            ),
          ),
          Padding(
            padding: AppDesignTokens.cardInsets,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Metallic EMV-like chip accent
                    Container(
                      width: 34,
                      height: 24,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD97706).withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(
                          AppDesignTokens.spaceSm,
                        ),
                      ),
                      child: const Icon(
                        PhosphorIconsBold.cpu,
                        size: 15,
                        color: Color(0xFF451A03),
                      ),
                    ),
                    Text(
                      'TITIPJALUR PASS',
                      style: AppDesignTokens.xs(
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFFA7F3D0),
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            userName.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppDesignTokens.sm(
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.4,
                            ),
                          ),
                          const SizedBox(height: AppDesignTokens.spaceXs),
                          Text(
                            'NIM $userNim',
                            style: AppDesignTokens.xs(
                              color: Colors.white.withValues(alpha: 0.65),
                              tabular: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      userRole,
                      style: AppDesignTokens.xs(
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF6EE7B7),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTransactionsSection() {
    const items = [
      (
        title: 'Antar Ayam Geprek · Lab RPL',
        time: 'Hari ini, 09:15',
        amount: '+Rp 5.000',
        category: 'Kantin',
        isPositive: true,
      ),
      (
        title: 'Cetak Laporan & Jilid · Ged. B',
        time: 'Kemarin, 15:40',
        amount: '+Rp 7.500',
        category: 'ATK',
        isPositive: true,
      ),
      (
        title: 'Kopi Caramel · Coworking Space',
        time: '2 hari lalu, 11:20',
        amount: '+Rp 4.000',
        category: 'Kafe',
        isPositive: true,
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
          decoration: const BoxDecoration(
            color: AppDesignTokens.surfaceSubtle,
            borderRadius: AppDesignTokens.borderRadiusCard,
            boxShadow: AppDesignTokens.shadowCard,
          ),
          child: Column(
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
                          style: AppDesignTokens.sm(
                            fontWeight: FontWeight.w700,
                            color: AppDesignTokens.primaryEmerald,
                            tabular: true,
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
                      color: AppDesignTokens.hairlineSubtle,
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
