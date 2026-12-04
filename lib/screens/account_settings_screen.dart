import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../models/errand_model.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../widgets/emerald_stage_header.dart';
import '../widgets/fade_slide_entry.dart';
import '../widgets/responsive_container.dart';
import '../widgets/primary_button.dart';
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
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF059669).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      PhosphorIconsBold.wallet,
                      color: Color(0xFF059669),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Tarik Saldo Tip',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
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
                      style: const TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF059669),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Pilih Metode Pencairan:',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ['GoPay', 'OVO', 'ShopeePay', 'DANA', 'BCA']
                          .map((method) {
                        final isSelected = selectedEwallet == method;
                        return ChoiceChip(
                          label: Text(method),
                          selected: isSelected,
                          selectedColor: const Color(0xFF059669),
                          showCheckmark: false,
                          labelStyle: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : const Color(0xFF334155),
                          ),
                          onSelected: (val) {
                            if (val) {
                              setDialogState(() => selectedEwallet = method);
                            }
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: accountController,
                      decoration: const InputDecoration(
                        labelText: 'Nomor Akun / Rekening',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Nominal Penarikan (Rp)',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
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
                    backgroundColor: const Color(0xFF059669),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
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
                          backgroundColor: const Color(0xFF059669),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Konfirmasi Keluar',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: const Text('Apakah Anda yakin ingin keluar dari akun TitipJalur?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Curved Emerald Atmospheric Wallet Header (Reference Screen 1 & 4)
            EmeraldStageHeader(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 650),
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
                                style: const TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    userName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'Roboto',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '$userEmail • $userRole',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'Roboto',
                                      fontSize: 11.5,
                                      color: Color(0xFFD1FAE5),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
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
                      const SizedBox(height: 20),

                      // Balance Readout
                      FadeSlideEntry.staggered(
                        index: 1,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Text(
                              'Dompet Komuter Kampus',
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFFD1FAE5),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Rp ${_formatRupiah(_walletBalance)}',
                              style: const TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.8,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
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
                                      '+Rp 12.500 minggu ini • P2P Terjamin',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: 'Roboto',
                                        fontSize: 11,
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
                      const SizedBox(height: 18),

                      // Sleek Matte Obsidian & Emerald Metallic Commuter Card
                      FadeSlideEntry.staggered(
                        index: 1,
                        child: _buildCommuterPassCard(
                          userName: userName,
                          userNim: userNim,
                          userRole: userRole,
                        ),
                      ),
                      const SizedBox(height: 14),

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
                            const SizedBox(width: 10),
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
            ),

            // 2. Clean White Lower Body (Recent Wallet Activity + Preferences + Logout)
            ResponsiveContainer(
              maxWidth: 650,
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Recent Wallet Transactions (Reference Screen 4)
                  FadeSlideEntry.staggered(
                    index: 2,
                    child: _buildRecentTransactionsSection(),
                  ),
                  const SizedBox(height: 24),

                  // 3. Preferensi Perjalanan & Aplikasi
                  FadeSlideEntry.staggered(
                    index: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Preferensi Perjalanan & Layanan',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontFamily: 'Roboto',
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Material(
                          color: const Color(0xFFF8F9FB),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: const BorderSide(color: Color(0xFFEDF0F4)),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 2,
                                ),
                                visualDensity: VisualDensity.compact,
                                leading: const Icon(
                                  PhosphorIconsBold.compass,
                                  color: Color(0xFF059669),
                                  size: 21,
                                ),
                                title: const Text(
                                  'Radius Komuter Default',
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  '${_commuterRadius.toStringAsFixed(1)} km dari posisi rute',
                                  style: const TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: 11,
                                  ),
                                ),
                                trailing: SizedBox(
                                  width: 110,
                                  child: Slider(
                                    value: _commuterRadius,
                                    min: 0.5,
                                    max: 5.0,
                                    divisions: 9,
                                    activeColor: const Color(0xFF059669),
                                    onChanged: (val) =>
                                        setState(() => _commuterRadius = val),
                                  ),
                                ),
                              ),
                              const Divider(height: 1, indent: 14, endIndent: 14),
                              SwitchListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 2,
                                ),
                                visualDensity: VisualDensity.compact,
                                activeColor: const Color(0xFF059669),
                                secondary: const Icon(
                                  PhosphorIconsBold.wifiSlash,
                                  color: Color(0xFF059669),
                                  size: 21,
                                ),
                                title: const Text(
                                  'Mode Offline-First (Hemat Sinyal)',
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: const Text(
                                  'Otomatis simpan antrean ke basis data lokal saat koneksi kampus terputus',
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: 11,
                                  ),
                                ),
                                value: _offlineFirstMode,
                                onChanged: (val) =>
                                    setState(() => _offlineFirstMode = val),
                              ),
                              const Divider(height: 1, indent: 14, endIndent: 14),
                              SwitchListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 2,
                                ),
                                visualDensity: VisualDensity.compact,
                                activeColor: const Color(0xFF059669),
                                secondary: const Icon(
                                  PhosphorIconsBold.bell,
                                  color: Color(0xFF059669),
                                  size: 21,
                                ),
                                title: const Text(
                                  'Notifikasi Titipan Searah',
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: const Text(
                                  'Kirim alarm lokal saat ada pesanan baru di kantin/titik yang Anda lewati',
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: 11,
                                  ),
                                ),
                                value: _nearbyNotifications,
                                onChanged: (val) =>
                                    setState(() => _nearbyNotifications = val),
                              ),
                              const Divider(height: 1, indent: 14, endIndent: 14),
                              SwitchListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 2,
                                ),
                                visualDensity: VisualDensity.compact,
                                activeColor: const Color(0xFF059669),
                                secondary: const Icon(
                                  PhosphorIconsBold.moped,
                                  color: Color(0xFF059669),
                                  size: 21,
                                ),
                                title: const Text(
                                  'Status Runner Otomatis',
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: const Text(
                                  'Tampilkan status aktif di rute perjalanan menuju kelas/gedung',
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: 11,
                                  ),
                                ),
                                value: _autoRunnerMode,
                                onChanged: (val) =>
                                    setState(() => _autoRunnerMode = val),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 4. Informasi & Bantuan
                  FadeSlideEntry.staggered(
                    index: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Informasi & Bantuan',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontFamily: 'Roboto',
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Material(
                          color: const Color(0xFFF8F9FB),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: const BorderSide(color: Color(0xFFEDF0F4)),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              ListTile(
                                leading: const Icon(
                                  PhosphorIconsBold.bookOpenText,
                                  color: Color(0xFF64748B),
                                ),
                                title: const Text(
                                  'Panduan Komuter & Etika Titip',
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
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
                                      title:
                                          const Text('Etika Penitipan Kampus'),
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
                              const Divider(height: 1, indent: 16, endIndent: 16),
                              const ListTile(
                                leading: Icon(
                                  PhosphorIconsBold.info,
                                  color: Color(0xFF64748B),
                                ),
                                title: Text(
                                  'Versi Aplikasi',
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                trailing: Text(
                                  'v1.1.0+2',
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: 12,
                                    color: Color(0xFF94A3B8),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),

                  // 5. Tombol Keluar Akun
                  FadeSlideEntry.staggered(
                    index: 4,
                    child: PrimaryButton(
                      label: 'Keluar dari Akun',
                      icon: PhosphorIconsBold.signOut,
                      color: const Color(0xFFEF4444),
                      isOutlined: true,
                      height: 46,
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
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF09090B),
            Color(0xFF18181B),
            Color(0xFF064E3B),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
          width: 1,
        ),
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
                color: const Color(0xFF10B981).withValues(alpha: 0.16),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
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
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: const Color(0xFFFDE68A),
                          width: 0.8,
                        ),
                      ),
                      child: const Icon(
                        PhosphorIconsBold.cpu,
                        size: 15,
                        color: Color(0xFF451A03),
                      ),
                    ),
                    const Text(
                      'TITIPJALUR PASS',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFA7F3D0),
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
                            style: const TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.4,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'NIM $userNim',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 11.5,
                              color: Colors.white.withValues(alpha: 0.65),
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      userRole,
                      style: const TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6EE7B7),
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
        const Text(
          'Aktivitas Dompet Terbaru',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FB),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFEDF0F4)),
          ),
          child: Column(
            children: List.generate(items.length, (i) {
              final entry = items[i];
              final spec = ErrandCategorySpec.resolve(entry.category);
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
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
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF111827),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                entry.time,
                                style: const TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 11,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          entry.amount,
                          style: const TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF059669),
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (i < items.length - 1)
                    const Divider(height: 1, indent: 52, endIndent: 14),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}
