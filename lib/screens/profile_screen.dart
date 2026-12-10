import '../models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../theme/app_design_tokens.dart';
import '../widgets/primary_button.dart';
import '../widgets/profile_form.dart';
import '../widgets/responsive_container.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  void _handleLogout(BuildContext context) async {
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

    if (confirmed == true && context.mounted) {
      await AuthService.instance.logout();
      if (!context.mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (route) => false,
      );
    }
  }

  void _openEditProfileDialog(BuildContext context, UserModel? user) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: EdgeInsets.only(
            left: AppDesignTokens.sectionSpacing,
            right: AppDesignTokens.sectionSpacing,
            top: AppDesignTokens.sectionSpacing,
            bottom: MediaQuery.of(ctx).viewInsets.bottom +
                AppDesignTokens.sectionSpacingLg,
          ),
          decoration: const BoxDecoration(
            color: AppDesignTokens.surfaceWhite,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppDesignTokens.radiusLg),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Perbarui Profil Mahasiswa',
                      style: AppDesignTokens.title(
                        color: AppDesignTokens.inkPrimary,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(PhosphorIconsBold.x),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: AppDesignTokens.spaceMd),
                ProfileForm(
                  initialUser: user,
                  onProfileSaved: (updated) {
                    setState(() {});
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Profil ${updated.name} berhasil diperbarui!'),
                        backgroundColor: AppDesignTokens.primaryEmerald,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatCard({
    required BuildContext context,
    required String value,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: AppDesignTokens.cardInsets,
        decoration: BoxDecoration(
          color: AppDesignTokens.surfaceWhite,
          borderRadius: AppDesignTokens.borderRadiusMd,
          border: AppDesignTokens.flatHairline(),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(AppDesignTokens.spaceSm),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: AppDesignTokens.borderRadiusSm,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: AppDesignTokens.spaceMd),
            Text(
              value,
              style: AppDesignTokens.title(
                color: AppDesignTokens.inkPrimary,
                tabular: true,
              ),
            ),
            const SizedBox(height: AppDesignTokens.spaceXs),
            Text(
              label,
              style: AppDesignTokens.xs(
                color: AppDesignTokens.inkMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = AuthService.instance.currentUser;
    final hasSeededActivity = AuthService.hasSeededActivity(user);
    final userName = user?.name ?? 'Muhammad Naufal Fahrel';
    final userEmail = user?.email ?? 'fahrel.hafiz@student.pradita.ac.id';
    final userRole = user?.role ?? 'Mahasiswa';
    final userInitial = userName.isNotEmpty ? userName[0].toUpperCase() : 'M';
    final userNim = (user?.nim != null && user!.nim!.isNotEmpty)
        ? user.nim!
        : (hasSeededActivity ? '22051204001' : '-');

    return Scaffold(
      backgroundColor: AppDesignTokens.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppDesignTokens.surfaceWhite,
        foregroundColor: AppDesignTokens.inkPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppDesignTokens.hairlineBorder),
        ),
        title: Text(
          'Profil Komuter',
          style: AppDesignTokens.subhead(
            fontWeight: FontWeight.w700,
            color: AppDesignTokens.inkPrimary,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Edit Profil Mahasiswa',
            icon: const Icon(
              PhosphorIconsBold.pencilSimple,
              color: AppDesignTokens.primaryEmerald,
            ),
            onPressed: () => _openEditProfileDialog(context, user),
          ),
        ],
      ),
      body: ResponsiveContainer.scrollable(
        padding: AppDesignTokens.pageInsets,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // User Header Card
            Container(
              padding: AppDesignTokens.cardInsets,
              decoration: BoxDecoration(
                color: AppDesignTokens.surfaceWhite,
                borderRadius: AppDesignTokens.borderRadiusMd,
                border: AppDesignTokens.flatHairline(),
              ),
              child: Column(
                children: [
                  // Initial Avatar
                  Container(
                    width: 76,
                    height: 76,
                    decoration: const BoxDecoration(
                      color: AppDesignTokens.primaryEmerald,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        userInitial,
                        style: AppDesignTokens.display(
                          color: Colors.white,
                          tabular: false,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDesignTokens.spaceMd),
                  Text(
                    userName,
                    style: AppDesignTokens.title(
                      color: AppDesignTokens.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: AppDesignTokens.spaceXs),
                  Text(
                    'NIM: $userNim • $userRole',
                    style: AppDesignTokens.sm(
                      fontWeight: FontWeight.w500,
                      color: AppDesignTokens.inkMuted,
                    ),
                  ),
                  const SizedBox(height: AppDesignTokens.spaceXs),
                  Text(
                    userEmail,
                    style: AppDesignTokens.sm(
                      color: AppDesignTokens.primaryEmerald,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppDesignTokens.spaceMd),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDesignTokens.spaceMd,
                      vertical: AppDesignTokens.spaceXs,
                    ),
                    decoration: const BoxDecoration(
                      color: AppDesignTokens.emeraldSoftBg,
                      borderRadius: AppDesignTokens.borderRadiusPill,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          PhosphorIconsFill.sealCheck,
                          color: AppDesignTokens.primaryEmerald,
                          size: 14,
                        ),
                        const SizedBox(width: AppDesignTokens.spaceXs),
                        Flexible(
                          child: Text(
                            'SSO Mahasiswa Terverifikasi',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppDesignTokens.xs(
                              fontWeight: FontWeight.w600,
                              color: AppDesignTokens.emeraldDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDesignTokens.spaceMd),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _openEditProfileDialog(context, user),
                      icon: const Icon(PhosphorIconsBold.pencilSimple, size: 16),
                      label: const Text('Perbarui Informasi Profil'),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppDesignTokens.emeraldSoftBg,
                        foregroundColor: AppDesignTokens.primaryEmerald,
                        side: BorderSide.none,
                        padding: const EdgeInsets.symmetric(
                          vertical: AppDesignTokens.spaceMd,
                        ),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppDesignTokens.borderRadiusPill,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDesignTokens.spaceLg),

            // Advanced Feature: Role Switcher Card (Requester vs Runner)
            Container(
              padding: AppDesignTokens.cardInsets,
              decoration: BoxDecoration(
                color: AppDesignTokens.surfaceWhite,
                borderRadius: AppDesignTokens.borderRadiusMd,
                border: AppDesignTokens.flatHairline(),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        PhosphorIconsBold.arrowsLeftRight,
                        color: AppDesignTokens.primaryEmerald,
                        size: 20,
                      ),
                      const SizedBox(width: AppDesignTokens.spaceSm),
                      Text(
                        'Mode & Peran Akun',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppDesignTokens.inkPrimary,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDesignTokens.spaceSm,
                          vertical: AppDesignTokens.spaceXs,
                        ),
                        decoration: const BoxDecoration(
                          color: AppDesignTokens.emeraldSoftBg,
                          borderRadius: AppDesignTokens.borderRadiusPill,
                        ),
                        child: Text(
                          userRole,
                          style: AppDesignTokens.xs(
                            fontWeight: FontWeight.w700,
                            color: AppDesignTokens.primaryEmerald,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDesignTokens.spaceSm),
                  Text(
                    'Ganti peran untuk mengakses aksi khusus pemohon titipan atau penolong komuter:',
                    style: AppDesignTokens.sm(color: AppDesignTokens.inkMuted),
                  ),
                  const SizedBox(height: AppDesignTokens.spaceMd),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('Mode Pemohon'),
                          selected: userRole != 'Runner',
                          selectedColor: AppDesignTokens.primaryEmerald,
                          backgroundColor: AppDesignTokens.surfaceWhite,
                          side: BorderSide(
                            color: userRole != 'Runner'
                                ? AppDesignTokens.primaryEmerald
                                : AppDesignTokens.hairlineBorder,
                          ),
                          shape: const RoundedRectangleBorder(
                            borderRadius: AppDesignTokens.borderRadiusPill,
                          ),
                          showCheckmark: false,
                          labelStyle: AppDesignTokens.sm(
                            color: userRole != 'Runner'
                                ? Colors.white
                                : AppDesignTokens.inkSecondary,
                            fontWeight: userRole != 'Runner'
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                          onSelected: (selected) async {
                            if (selected) {
                              await AuthService.instance.switchRole('Mahasiswa');
                              setState(() {});
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Beralih ke Mode Pemohon (Requester)!'),
                                    backgroundColor:
                                        AppDesignTokens.primaryEmerald,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: AppDesignTokens.spaceSm),
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('Mode Komuter'),
                          selected: userRole == 'Runner',
                          selectedColor: AppDesignTokens.primaryEmerald,
                          backgroundColor: AppDesignTokens.surfaceWhite,
                          side: BorderSide(
                            color: userRole == 'Runner'
                                ? AppDesignTokens.primaryEmerald
                                : AppDesignTokens.hairlineBorder,
                          ),
                          shape: const RoundedRectangleBorder(
                            borderRadius: AppDesignTokens.borderRadiusPill,
                          ),
                          showCheckmark: false,
                          labelStyle: AppDesignTokens.sm(
                            color: userRole == 'Runner'
                                ? Colors.white
                                : AppDesignTokens.inkSecondary,
                            fontWeight: userRole == 'Runner'
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                          onSelected: (selected) async {
                            if (selected) {
                              await AuthService.instance.switchRole('Runner');
                              setState(() {});
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Beralih ke Mode Komuter (Runner)!'),
                                    backgroundColor:
                                        AppDesignTokens.primaryEmerald,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDesignTokens.spaceLg),
            // Statistics Row
            Row(
              children: [
                _buildStatCard(
                  context: context,
                  value: hasSeededActivity ? '14' : '0',
                  label: 'Titipan Selesai',
                  icon: PhosphorIconsBold.checkCircle,
                  color: AppDesignTokens.primaryEmerald,
                ),
                const SizedBox(width: AppDesignTokens.spaceMd),
                _buildStatCard(
                  context: context,
                  value: hasSeededActivity ? 'Rp 82.000' : 'Rp 0',
                  label: 'Tip Terkumpul',
                  icon: PhosphorIconsBold.wallet,
                  color: const Color(0xFF0284C7),
                ),
              ],
            ),
            const SizedBox(height: AppDesignTokens.spaceLg),

            // Commuter Info Card
            Container(
              padding: AppDesignTokens.cardInsets,
              decoration: BoxDecoration(
                color: AppDesignTokens.surfaceWhite,
                borderRadius: AppDesignTokens.borderRadiusMd,
                border: AppDesignTokens.flatHairline(),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Informasi Komuter Kampus',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppDesignTokens.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: AppDesignTokens.spaceLg),
                  Row(
                    children: [
                      const Icon(
                        PhosphorIconsBold.path,
                        size: 20,
                        color: AppDesignTokens.inkMuted,
                      ),
                      const SizedBox(width: AppDesignTokens.spaceMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Rute Rutin Harian',
                              style: AppDesignTokens.xs(
                                color: AppDesignTokens.inkMuted,
                              ),
                            ),
                            Text(
                              'Pradita Tower 1 - Kantin Scientia / SDC',
                              style: AppDesignTokens.sm(
                                fontWeight: FontWeight.w600,
                                color: AppDesignTokens.inkPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(
                    height: AppDesignTokens.sectionSpacingLg,
                    thickness: 1,
                    color: AppDesignTokens.hairlineSubtle,
                  ),
                  Row(
                    children: [
                      const Icon(
                        PhosphorIconsBold.moped,
                        size: 20,
                        color: AppDesignTokens.inkMuted,
                      ),
                      const SizedBox(width: AppDesignTokens.spaceMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Moda Transportasi Komuter',
                              style: AppDesignTokens.xs(
                                color: AppDesignTokens.inkMuted,
                              ),
                            ),
                            Text(
                              'Sepeda Motor & Jalan Kaki Searah',
                              style: AppDesignTokens.sm(
                                fontWeight: FontWeight.w600,
                                color: AppDesignTokens.inkPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(
                    height: AppDesignTokens.sectionSpacingLg,
                    thickness: 1,
                    color: AppDesignTokens.hairlineSubtle,
                  ),
                  Row(
                    children: [
                      const Icon(
                        PhosphorIconsFill.star,
                        size: 20,
                        color: Color(0xFFF59E0B),
                      ),
                      const SizedBox(width: AppDesignTokens.spaceMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Reputasi Komuter',
                              style: AppDesignTokens.xs(
                                color: AppDesignTokens.inkMuted,
                              ),
                            ),
                            Text(
                              hasSeededActivity
                                  ? '4.9 / 5.0 (18 ulasan positif)'
                                  : 'Belum ada ulasan (Akun Baru)',
                              style: AppDesignTokens.sm(
                                fontWeight: FontWeight.w600,
                                color: AppDesignTokens.inkPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDesignTokens.sectionSpacingLg),

            // Logout Button
            PrimaryButton(
              label: 'Keluar dari Akun',
              icon: PhosphorIconsBold.signOut,
              borderRadius: AppDesignTokens.radiusPill,
              color: AppDesignTokens.dangerText,
              onPressed: () => _handleLogout(context),
            ),
            const SizedBox(height: AppDesignTokens.spaceLg),
          ],
        ),
      ),
    );
  }
}
