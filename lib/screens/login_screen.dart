import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/profile_validator.dart';
import '../theme/app_design_tokens.dart';
import '../widgets/app_text_field.dart';
import '../widgets/motion_graphics.dart';
import '../widgets/primary_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nimController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isRegisterMode = false;
  String _selectedRole = 'Mahasiswa';
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  bool _isQuickLoginLoading = false;
  String? _authErrorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _nimController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _switchAuthMode(bool registerMode) {
    if (_isRegisterMode == registerMode) return;
    setState(() {
      _isRegisterMode = registerMode;
      _authErrorMessage = null;
      _formKey.currentState?.reset();
    });
  }

  Future<void> _handleSubmit() async {
    setState(() => _authErrorMessage = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      if (_isRegisterMode) {
        await AuthService.instance.registerAccount(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
          nim: _nimController.text.trim(),
          role: _selectedRole,
        );
      } else {
        await AuthService.instance.loginWithCredentials(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );
      }
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _authErrorMessage = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _authErrorMessage =
            'Terjadi kesalahan saat memproses akun: ${e.toString()}';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleQuickAccess() async {
    setState(() {
      _authErrorMessage = null;
      _isQuickLoginLoading = true;
    });
    try {
      await AuthService.instance.loginAsGuest();
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } finally {
      if (mounted) setState(() => _isQuickLoginLoading = false);
    }
  }

  Future<void> _openForgotPasswordDialog() async {
    final resetEmail = await showDialog<String>(
      context: context,
      builder: (_) => _ForgotPasswordDialog(
        initialEmail: _emailController.text.trim(),
      ),
    );

    if (!mounted || resetEmail == null || resetEmail.isEmpty) return;

    setState(() {
      _isRegisterMode = false;
      _authErrorMessage = null;
      _emailController.text = resetEmail;
      _passwordController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(PhosphorIconsBold.checkCircle, color: Colors.white, size: 18),
            SizedBox(width: AppDesignTokens.spaceSm),
            Expanded(
              child: Text(
                'Kata sandi berhasil diperbarui. Silakan masuk dengan sandi baru.',
              ),
            ),
          ],
        ),
        backgroundColor: AppDesignTokens.primaryEmerald,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: AppDesignTokens.borderRadiusSm,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppDesignTokens.scaffoldBg,
      body: SafeArea(
        top: false,
        left: false,
        right: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final isWide = width >= 720;
            final isTablet = width >= 540 && width < 720;
            final isCompactMobile = width < 380;
            final horizontalPad = isCompactMobile
                ? AppDesignTokens.spaceMd
                : AppDesignTokens.pageMargin;
            final double wideTopPad =
                ((constraints.maxHeight - 600) / 2).clamp(24.0, 140.0);

            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Form(
                key: _formKey,
                child: isWide
                    ? Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1080),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              width >= 1024
                                  ? AppDesignTokens.sectionSpacing
                                  : AppDesignTokens.spaceMd,
                              wideTopPad,
                              width >= 1024
                                  ? AppDesignTokens.sectionSpacing
                                  : AppDesignTokens.spaceMd,
                              AppDesignTokens.sectionSpacing,
                            ),
                            child: Container(
                                decoration: BoxDecoration(
                                  color: AppDesignTokens.surfaceWhite,
                                  borderRadius: AppDesignTokens.borderRadiusLg,
                                  border: AppDesignTokens.flatHairline(),
                                ),
                                child: IntrinsicHeight(
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Expanded(
                                        flex: 11,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius: const BorderRadius.only(
                                              topLeft: Radius.circular(
                                                AppDesignTokens.radiusLg,
                                              ),
                                              bottomLeft: Radius.circular(
                                                AppDesignTokens.radiusLg,
                                              ),
                                            ),
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                AppDesignTokens.surfaceWhite,
                                                AppDesignTokens.emeraldSoftBg
                                                    .withValues(alpha: 0.45),
                                              ],
                                            ),
                                          ),
                                          padding: EdgeInsets.fromLTRB(
                                            width >= 960
                                                ? AppDesignTokens.sectionSpacing
                                                : AppDesignTokens.spaceLg,
                                            AppDesignTokens.spaceLg,
                                            width >= 960
                                                ? AppDesignTokens.sectionSpacing
                                                : AppDesignTokens.spaceLg,
                                            AppDesignTokens.spaceLg,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal:
                                                          AppDesignTokens
                                                              .spaceMd,
                                                      vertical: 6,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: AppDesignTokens
                                                          .surfaceWhite,
                                                      borderRadius:
                                                          AppDesignTokens
                                                              .borderRadiusPill,
                                                      border: AppDesignTokens
                                                          .flatHairline(),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        const Icon(
                                                          PhosphorIconsFill
                                                              .moped,
                                                          size: 16,
                                                          color: AppDesignTokens
                                                              .primaryEmerald,
                                                        ),
                                                        const SizedBox(
                                                          width: AppDesignTokens
                                                              .spaceXs,
                                                        ),
                                                        Text(
                                                          'Portal Mahasiswa',
                                                          style: AppDesignTokens
                                                              .sm(
                                                            color:
                                                                AppDesignTokens
                                                                    .inkPrimary,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(
                                                height: AppDesignTokens.spaceLg,
                                              ),
                                              _buildAuthSwitcher(),
                                              const SizedBox(
                                                height: AppDesignTokens.spaceLg,
                                              ),
                                              _buildAuthFormCard(
                                                useTwoColumnRegister:
                                                    width >= 920,
                                                embedded: true,
                                              ),
                                              const SizedBox(
                                                height: AppDesignTokens.spaceMd,
                                              ),
                                              Row(
                                                children: [
                                                  const Expanded(
                                                    child: Divider(
                                                      color: AppDesignTokens
                                                          .hairlineBorder,
                                                      height: 1,
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal:
                                                          AppDesignTokens
                                                              .spaceMd,
                                                    ),
                                                    child: Text(
                                                      'atau akses cepat',
                                                      style: AppDesignTokens.xs(
                                                        color: AppDesignTokens
                                                            .inkMuted,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                  const Expanded(
                                                    child: Divider(
                                                      color: AppDesignTokens
                                                          .hairlineBorder,
                                                      height: 1,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(
                                                height: AppDesignTokens.spaceMd,
                                              ),
                                              PrimaryButton(
                                                label:
                                                    'Masuk Instan (Akses Mahasiswa)',
                                                height: 46,
                                                borderRadius:
                                                    AppDesignTokens.radiusPill,
                                                icon:
                                                    PhosphorIconsBold.sealCheck,
                                                isLoading:
                                                    _isQuickLoginLoading,
                                                color: AppDesignTokens
                                                    .secondaryTeal,
                                                onPressed: _handleQuickAccess,
                                              ),
                                              const SizedBox(
                                                height: AppDesignTokens.spaceLg,
                                              ),
                                              _buildFooter(),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 10,
                                        child: Padding(
                                          padding: const EdgeInsets.all(14),
                                          child: _buildWideHeroShowcase(
                                            theme: theme,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        )
                    : SizedBox(
                        width: double.infinity,
                        child: Stack(
                          children: [
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              child: ClipPath(
                                clipper: const WavyBottomClipper(
                                  waveHeight: 22,
                                ),
                                child: Container(
                                  height: isCompactMobile ? 236 : 252,
                                  decoration: const BoxDecoration(
                                    gradient:
                                        AppDesignTokens.brandHeroGradient,
                                  ),
                                  child: const Stack(
                                    children: [
                                      Positioned(
                                        right: -24,
                                        top: -16,
                                        child: OrganicFloatingBlob(
                                          size: 144,
                                          color: AppDesignTokens.emeraldDark,
                                          opacity: 0.72,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SafeArea(
                              bottom: false,
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: isTablet ? 600 : double.infinity,
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.fromLTRB(
                                      horizontalPad,
                                      AppDesignTokens.spaceLg,
                                      horizontalPad,
                                      AppDesignTokens.sectionSpacingLg,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        _buildCompactHeroContent(theme: theme),
                                        const SizedBox(
                                          height: AppDesignTokens.spaceLg,
                                        ),
                                        _buildAuthSwitcher(),
                                        const SizedBox(
                                          height: AppDesignTokens.spaceMd,
                                        ),
                                        _buildAuthFormCard(
                                          useTwoColumnRegister: isTablet,
                                          stackRoleChips: width < 340,
                                        ),
                                        const SizedBox(
                                          height: AppDesignTokens.spaceLg,
                                        ),
                                        _buildInstantAccessCard(),
                                        const SizedBox(
                                          height: AppDesignTokens.sectionSpacing,
                                        ),
                                        _buildFooter(),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCompactHeroContent({required ThemeData theme}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDesignTokens.spaceMd,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppDesignTokens.emeraldDark,
                  borderRadius: AppDesignTokens.borderRadiusPill,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      PhosphorIconsFill.moped,
                      size: 16,
                      color: Color(0xFFD1FAE5),
                    ),
                    const SizedBox(width: AppDesignTokens.spaceSm),
                    Flexible(
                      child: Text(
                        'Universitas Pradita',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppDesignTokens.xs(
                          color: const Color(0xFFD1FAE5),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppDesignTokens.spaceSm),
            Text(
              '0 kg CO2',
              style: AppDesignTokens.mono(
                fontSize: AppDesignTokens.fontSizeSm,
                color: const Color(0xFFD1FAE5),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDesignTokens.spaceMd),
        Text(
          'TitipJalur',
          style: theme.textTheme.headlineMedium?.copyWith(
                fontFamily: AppDesignTokens.displayFontFamily,
                fontSize: AppDesignTokens.fontSizeDisplay,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: -0.8,
                height: 1.05,
              ) ??
              AppDesignTokens.display(
                color: Colors.white,
                letterSpacing: -0.8,
                tabular: false,
              ),
        ),
        const SizedBox(height: AppDesignTokens.spaceXs),
        Text(
          'Titip barang & jajanan searah rute komuter mahasiswa di Scientia & Gading Serpong.',
          style: AppDesignTokens.sm(
            color: const Color(0xFFD1FAE5),
            fontWeight: FontWeight.w500,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildWideHeroShowcase({required ThemeData theme}) {
    return ClipRRect(
      borderRadius: AppDesignTokens.borderRadiusLg,
      child: Container(
        decoration: const BoxDecoration(
          gradient: AppDesignTokens.brandHeroGradient,
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: 0.34,
                child: Image.asset(
                  'assets/images/hero_campus_delivery.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppDesignTokens.emeraldDark.withValues(alpha: 0.82),
                      AppDesignTokens.primaryEmerald.withValues(alpha: 0.56),
                      AppDesignTokens.emeraldDark.withValues(alpha: 0.92),
                    ],
                  ),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
          ClipPath(
            clipper: const WavyBottomClipper(waveHeight: 20),
            child: Container(
              color: AppDesignTokens.emeraldDark.withValues(alpha: 0.28),
              child: Stack(
                children: [
                  const Positioned(
                    right: -24,
                    top: -16,
                    child: OrganicFloatingBlob(
                      size: 144,
                      color: AppDesignTokens.emeraldDark,
                      opacity: 0.72,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppDesignTokens.sectionSpacing,
                      AppDesignTokens.sectionSpacing,
                      AppDesignTokens.sectionSpacing,
                      40,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppDesignTokens.spaceMd,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppDesignTokens.emeraldDark,
                                  borderRadius:
                                      AppDesignTokens.borderRadiusPill,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      PhosphorIconsFill.moped,
                                      size: 16,
                                      color: Color(0xFFD1FAE5),
                                    ),
                                    const SizedBox(
                                      width: AppDesignTokens.spaceSm,
                                    ),
                                    Flexible(
                                      child: Text(
                                        'Universitas Pradita',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppDesignTokens.xs(
                                          color: const Color(0xFFD1FAE5),
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: AppDesignTokens.spaceSm),
                            Text(
                              '0 kg CO2',
                              style: AppDesignTokens.mono(
                                fontSize: AppDesignTokens.fontSizeSm,
                                color: const Color(0xFFD1FAE5),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDesignTokens.spaceLg),
                        Text(
                          'TitipJalur',
                          style: theme.textTheme.headlineMedium?.copyWith(
                                fontFamily: AppDesignTokens.displayFontFamily,
                                fontSize: AppDesignTokens.fontSizeDisplay,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.8,
                                height: 1.05,
                              ) ??
                              AppDesignTokens.display(
                                color: Colors.white,
                                letterSpacing: -0.8,
                                tabular: false,
                              ),
                        ),
                        const SizedBox(height: AppDesignTokens.spaceSm),
                        Text(
                          'Titip barang & jajanan searah rute komuter mahasiswa di Scientia & Gading Serpong.',
                          style: AppDesignTokens.body(
                            color: const Color(0xFFD1FAE5),
                            fontWeight: FontWeight.w500,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDesignTokens.sectionSpacing,
              AppDesignTokens.spaceLg,
              AppDesignTokens.sectionSpacing,
              AppDesignTokens.sectionSpacing,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHeroHighlight(
                  PhosphorIconsBold.mapPinArea,
                  'Koordinat jemput & antar presisi area kampus Pradita',
                ),
                const SizedBox(height: AppDesignTokens.spaceMd),
                _buildHeroHighlight(
                  PhosphorIconsBold.shieldCheck,
                  'Akun mahasiswa persisten dengan riwayat dompet terisolasi',
                ),
                const SizedBox(height: AppDesignTokens.spaceMd),
                _buildHeroHighlight(
                  PhosphorIconsBold.leaf,
                  'Hemat ongkos & kurangi emisi perjalanan harian kampus',
                ),
                const SizedBox(height: AppDesignTokens.sectionSpacing),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDesignTokens.spaceMd,
                    vertical: AppDesignTokens.spaceSm,
                  ),
                  decoration: BoxDecoration(
                    color: AppDesignTokens.emeraldDark.withValues(alpha: 0.45),
                    borderRadius: AppDesignTokens.borderRadiusMd,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        PhosphorIconsFill.navigationArrow,
                        size: 16,
                        color: Color(0xFFD1FAE5),
                      ),
                      const SizedBox(width: AppDesignTokens.spaceSm),
                      Expanded(
                        child: Text(
                          'Rute Aktif: Scientia ↔ Kampus Pradita ↔ Gading Serpong',
                          style: AppDesignTokens.xs(
                            color: const Color(0xFFD1FAE5),
                            fontWeight: FontWeight.w600,
                          ),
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
          ],
        ),
      ),
    );
  }

  Widget _buildHeroHighlight(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: const Color(0xFFD1FAE5)),
        const SizedBox(width: AppDesignTokens.spaceSm),
        Expanded(
          child: Text(
            text,
            style: AppDesignTokens.sm(
              color: const Color(0xFFD1FAE5),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAuthSwitcher() {
    return Container(
      padding: const EdgeInsets.all(AppDesignTokens.spaceXs),
      decoration: BoxDecoration(
        color: AppDesignTokens.surfaceSubtle,
        borderRadius: AppDesignTokens.borderRadiusPill,
        border: AppDesignTokens.flatHairline(),
      ),
      child: Row(
        children: [
          _buildModeTab(
            label: 'Masuk Akun',
            isSelected: !_isRegisterMode,
            onTap: () => _switchAuthMode(false),
          ),
          _buildModeTab(
            label: 'Daftar Akun',
            isSelected: _isRegisterMode,
            onTap: () => _switchAuthMode(true),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthFormCard({
    required bool useTwoColumnRegister,
    bool embedded = false,
    bool stackRoleChips = false,
  }) {
    final nameField = AppTextField(
      label: 'Nama Lengkap',
      hint: 'Contoh: Nadia Putri Ramadhani',
      controller: _nameController,
      prefixIcon: PhosphorIconsRegular.user,
      textInputAction: TextInputAction.next,
      borderRadius: AppDesignTokens.radiusDefault,
      fillColor: AppDesignTokens.scaffoldBg,
      validator: ProfileValidator.validateName,
      onChanged: (_) {
        if (_authErrorMessage != null) {
          setState(() => _authErrorMessage = null);
        }
      },
    );

    final nimField = AppTextField(
      label: 'NIM',
      hint: '8-15 digit NIM (contoh: 2210104012)',
      controller: _nimController,
      keyboardType: TextInputType.number,
      prefixIcon: PhosphorIconsRegular.identificationCard,
      textInputAction: TextInputAction.next,
      borderRadius: AppDesignTokens.radiusDefault,
      fillColor: AppDesignTokens.scaffoldBg,
      validator: ProfileValidator.validateNim,
      onChanged: (_) {
        if (_authErrorMessage != null) {
          setState(() => _authErrorMessage = null);
        }
      },
    );

    final emailField = AppTextField(
      label: 'Email Kampus',
      hint: 'nama@student.pradita.ac.id',
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      prefixIcon: PhosphorIconsRegular.graduationCap,
      textInputAction: TextInputAction.next,
      borderRadius: AppDesignTokens.radiusDefault,
      fillColor: AppDesignTokens.scaffoldBg,
      validator: ProfileValidator.validateEmail,
      onChanged: (_) {
        if (_authErrorMessage != null) {
          setState(() => _authErrorMessage = null);
        }
      },
    );

    final passwordField = AppTextField(
      label: 'Kata Sandi',
      hint: 'Minimal 6 karakter',
      controller: _passwordController,
      obscureText: _obscurePassword,
      textInputAction:
          _isRegisterMode ? TextInputAction.next : TextInputAction.done,
      onFieldSubmitted: _isRegisterMode ? null : (_) => _handleSubmit(),
      prefixIcon: PhosphorIconsRegular.lock,
      borderRadius: AppDesignTokens.radiusDefault,
      fillColor: AppDesignTokens.scaffoldBg,
      onChanged: (_) {
        if (_authErrorMessage != null) {
          setState(() => _authErrorMessage = null);
        }
      },
      suffixIcon: IconButton(
        tooltip: _obscurePassword
            ? 'Tampilkan kata sandi'
            : 'Sembunyikan kata sandi',
        icon: Icon(
          _obscurePassword
              ? PhosphorIconsRegular.eyeSlash
              : PhosphorIconsRegular.eye,
          color: AppDesignTokens.inkMuted,
          size: 20,
        ),
        onPressed: () {
          setState(() => _obscurePassword = !_obscurePassword);
        },
      ),
      validator: (val) {
        if (val == null || val.trim().isEmpty) {
          return 'Kata sandi wajib diisi';
        }
        if (val.trim().length < 6) {
          return 'Kata sandi minimal 6 karakter';
        }
        return null;
      },
    );

    final confirmPasswordField = AppTextField(
      label: 'Konfirmasi Kata Sandi',
      hint: 'Ulangi kata sandi',
      controller: _confirmPasswordController,
      obscureText: _obscureConfirmPassword,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _handleSubmit(),
      prefixIcon: PhosphorIconsRegular.shieldCheck,
      borderRadius: AppDesignTokens.radiusDefault,
      fillColor: AppDesignTokens.scaffoldBg,
      suffixIcon: IconButton(
        tooltip: _obscureConfirmPassword
            ? 'Tampilkan konfirmasi sandi'
            : 'Sembunyikan konfirmasi sandi',
        icon: Icon(
          _obscureConfirmPassword
              ? PhosphorIconsRegular.eyeSlash
              : PhosphorIconsRegular.eye,
          color: AppDesignTokens.inkMuted,
          size: 20,
        ),
        onPressed: () {
          setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
        },
      ),
      validator: (val) {
        if (val == null || val.trim().isEmpty) {
          return 'Konfirmasi kata sandi wajib diisi';
        }
        if (val.trim() != _passwordController.text.trim()) {
          return 'Konfirmasi kata sandi tidak cocok';
        }
        return null;
      },
    );

    final formBody = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
              Text(
                _isRegisterMode ? 'Buat Akun Mahasiswa' : 'Masuk ke Akun Anda',
                style: AppDesignTokens.title(
                  fontWeight: FontWeight.w700,
                  color: AppDesignTokens.inkPrimary,
                ),
              ),
              const SizedBox(height: AppDesignTokens.spaceXs),
              Text(
                _isRegisterMode
                    ? 'Lengkapi data mahasiswa Pradita agar akun tersimpan persisten.'
                    : 'Masukkan email kampus dan kata sandi akun terdaftar.',
                style: AppDesignTokens.sm(
                  color: AppDesignTokens.inkMuted,
                ),
              ),
              const SizedBox(height: AppDesignTokens.spaceLg),
              if (_authErrorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(AppDesignTokens.spaceMd),
                  decoration: const BoxDecoration(
                    color: AppDesignTokens.dangerBg,
                    borderRadius: AppDesignTokens.borderRadiusSm,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        PhosphorIconsBold.warningCircle,
                        size: 18,
                        color: AppDesignTokens.dangerText,
                      ),
                      const SizedBox(width: AppDesignTokens.spaceSm),
                      Expanded(
                        child: Text(
                          _authErrorMessage!,
                          style: AppDesignTokens.sm(
                            color: AppDesignTokens.dangerText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDesignTokens.spaceMd),
              ],
              if (_isRegisterMode) ...[
                if (useTwoColumnRegister)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: nameField),
                      const SizedBox(width: AppDesignTokens.spaceMd),
                      Expanded(flex: 2, child: nimField),
                    ],
                  )
                else ...[
                  nameField,
                  const SizedBox(height: AppDesignTokens.spaceMd),
                  nimField,
                ],
                const SizedBox(height: AppDesignTokens.spaceMd),
              ],
              emailField,
              const SizedBox(height: AppDesignTokens.spaceMd),
              if (_isRegisterMode && useTwoColumnRegister)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: passwordField),
                    const SizedBox(width: AppDesignTokens.spaceMd),
                    Expanded(child: confirmPasswordField),
                  ],
                )
              else ...[
                passwordField,
                if (_isRegisterMode) ...[
                  const SizedBox(height: AppDesignTokens.spaceMd),
                  confirmPasswordField,
                ],
              ],
              if (_isRegisterMode) ...[
                const SizedBox(height: AppDesignTokens.spaceMd),
                Text(
                  'Pilih Peran Utama',
                  style: AppDesignTokens.sm(
                    fontWeight: FontWeight.w700,
                    color: AppDesignTokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: AppDesignTokens.spaceSm),
                if (stackRoleChips)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildRoleChip(
                        'Mahasiswa',
                        'Pemohon Titipan',
                        expand: false,
                      ),
                      const SizedBox(height: AppDesignTokens.spaceSm),
                      _buildRoleChip(
                        'Runner',
                        'Komuter Pengantar',
                        expand: false,
                      ),
                    ],
                  )
                else
                  Row(
                    children: [
                      _buildRoleChip('Mahasiswa', 'Pemohon Titipan'),
                      const SizedBox(width: AppDesignTokens.spaceSm),
                      _buildRoleChip('Runner', 'Komuter Pengantar'),
                    ],
                  ),
              ] else ...[
                const SizedBox(height: AppDesignTokens.spaceXs),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _isLoading ? null : _openForgotPasswordDialog,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDesignTokens.spaceSm,
                        vertical: AppDesignTokens.spaceXs,
                      ),
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Lupa Password?',
                      style: AppDesignTokens.sm(
                        color: AppDesignTokens.primaryEmerald,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppDesignTokens.spaceLg),
              PrimaryButton(
                label: _isRegisterMode ? 'Buat Akun' : 'Masuk',
                height: 50,
                borderRadius: AppDesignTokens.radiusPill,
                color: AppDesignTokens.primaryEmerald,
                icon: _isRegisterMode
                    ? PhosphorIconsBold.userPlus
                    : PhosphorIconsBold.arrowRight,
                isLoading: _isLoading,
                onPressed: _handleSubmit,
              ),
      ],
    );

    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: KineticPopEntry(
        index: 0,
        child: embedded
            ? formBody
            : Container(
                padding: const EdgeInsets.all(AppDesignTokens.pageMargin),
                decoration: BoxDecoration(
                  color: AppDesignTokens.surfaceWhite,
                  borderRadius: AppDesignTokens.borderRadiusMd,
                  border: AppDesignTokens.flatHairline(),
                ),
                child: formBody,
              ),
      ),
    );
  }

  Widget _buildInstantAccessCard() {
    return KineticPopEntry(
      index: 1,
      child: Container(
        padding: const EdgeInsets.all(AppDesignTokens.pageMargin),
        decoration: BoxDecoration(
          color: AppDesignTokens.secondarySoft,
          borderRadius: AppDesignTokens.borderRadiusMd,
          border: Border.all(
            color: AppDesignTokens.secondaryTeal,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  PhosphorIconsFill.lightning,
                  size: 18,
                  color: AppDesignTokens.secondaryTeal,
                ),
                const SizedBox(width: AppDesignTokens.spaceSm),
                Expanded(
                  child: Text(
                    'Coba Tanpa Ribet',
                    style: AppDesignTokens.subhead(
                      color: AppDesignTokens.onSecondarySoft,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDesignTokens.spaceXs),
            Text(
              'Masuk langsung dengan akun demo mahasiswa Pradita untuk melihat rute aktif di Scientia.',
              style: AppDesignTokens.sm(
                color: AppDesignTokens.onSecondarySoft,
              ),
            ),
            const SizedBox(height: AppDesignTokens.spaceMd),
            PrimaryButton(
              label: 'Masuk Instan (Akses Mahasiswa)',
              height: 48,
              borderRadius: AppDesignTokens.radiusPill,
              icon: PhosphorIconsBold.sealCheck,
              isLoading: _isQuickLoginLoading,
              color: AppDesignTokens.secondaryTeal,
              onPressed: _handleQuickAccess,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Text(
      'Ekosistem Komuter Rendah Emisi • Scientia Business Park, Gading Serpong',
      textAlign: TextAlign.center,
      style: AppDesignTokens.sm(
        color: AppDesignTokens.inkMuted,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildModeTab({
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
                ? AppDesignTokens.primaryEmerald
                : Colors.transparent,
            borderRadius: AppDesignTokens.borderRadiusPill,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppDesignTokens.sm(
              fontWeight: FontWeight.w700,
              color: isSelected ? Colors.white : AppDesignTokens.inkMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleChip(
    String role,
    String subtitle, {
    bool expand = true,
  }) {
    final isSelected = _selectedRole == role;
    final card = InkWell(
      onTap: () => setState(() => _selectedRole = role),
      borderRadius: AppDesignTokens.borderRadiusSm,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDesignTokens.spaceMd,
          vertical: AppDesignTokens.spaceSm,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppDesignTokens.emeraldSoftBg
              : AppDesignTokens.surfaceWhite,
          borderRadius: AppDesignTokens.borderRadiusMd,
          border: Border.all(
            color: isSelected
                ? AppDesignTokens.primaryEmerald
                : AppDesignTokens.hairlineBorder,
            width: isSelected ? 1.8 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              role,
              style: AppDesignTokens.sm(
                fontWeight: FontWeight.w700,
                color: isSelected
                    ? AppDesignTokens.primaryEmerald
                    : AppDesignTokens.inkPrimary,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppDesignTokens.xs(
                color: AppDesignTokens.inkMuted,
              ),
            ),
          ],
        ),
      ),
    );
    return expand ? Expanded(child: card) : card;
  }
}

class _ForgotPasswordDialog extends StatefulWidget {
  final String initialEmail;

  const _ForgotPasswordDialog({required this.initialEmail});

  @override
  State<_ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<_ForgotPasswordDialog> {
  final _dialogFormKey = GlobalKey<FormState>();
  late final TextEditingController _emailCtrl;
  final _nimCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  bool _obscureNewPass = true;
  bool _isSubmitting = false;
  String? _dialogError;

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _nimCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitReset() async {
    setState(() => _dialogError = null);
    if (!_dialogFormKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      await AuthService.instance.resetPassword(
        email: _emailCtrl.text.trim(),
        nim: _nimCtrl.text.trim(),
        newPassword: _newPassCtrl.text.trim(),
      );
      if (!mounted) return;
      Navigator.of(context).pop(_emailCtrl.text.trim().toLowerCase());
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _dialogError = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _dialogError = 'Gagal mereset kata sandi: $e');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppDesignTokens.surfaceWhite,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: AppDesignTokens.borderRadiusCard,
      ),
      title: Row(
        children: [
          const Icon(
            PhosphorIconsBold.key,
            color: AppDesignTokens.primaryEmerald,
          ),
          const SizedBox(width: AppDesignTokens.spaceSm),
          Expanded(
            child: Text(
              'Reset Kata Sandi',
              style: AppDesignTokens.title(
                color: AppDesignTokens.inkPrimary,
              ),
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
          child: Form(
            key: _dialogFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Verifikasi email kampus dan NIM terdaftar untuk mengganti kata sandi Anda.',
                  style: AppDesignTokens.sm(
                    color: AppDesignTokens.inkMuted,
                    height: AppDesignTokens.lineHeightMeta,
                  ),
                ),
                const SizedBox(height: AppDesignTokens.spaceMd),
                if (_dialogError != null) ...[
                  Container(
                    padding: const EdgeInsets.all(AppDesignTokens.spaceMd),
                    decoration: const BoxDecoration(
                      color: AppDesignTokens.dangerBg,
                      borderRadius: AppDesignTokens.borderRadiusSm,
                    ),
                    child: Text(
                      _dialogError!,
                      style: AppDesignTokens.sm(
                        color: AppDesignTokens.dangerText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDesignTokens.spaceMd),
                ],
                AppTextField(
                  label: 'Email Kampus Terdaftar',
                  hint: 'nama@student.pradita.ac.id',
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: PhosphorIconsRegular.envelopeSimple,
                  borderRadius: AppDesignTokens.radiusSm,
                  validator: ProfileValidator.validateEmail,
                ),
                const SizedBox(height: AppDesignTokens.spaceMd),
                AppTextField(
                  label: 'NIM Terdaftar',
                  hint: '8-15 digit NIM Anda',
                  controller: _nimCtrl,
                  keyboardType: TextInputType.number,
                  prefixIcon: PhosphorIconsRegular.identificationCard,
                  borderRadius: AppDesignTokens.radiusSm,
                  validator: ProfileValidator.validateNim,
                ),
                const SizedBox(height: AppDesignTokens.spaceMd),
                AppTextField(
                  label: 'Kata Sandi Baru',
                  hint: 'Minimal 6 karakter',
                  controller: _newPassCtrl,
                  obscureText: _obscureNewPass,
                  prefixIcon: PhosphorIconsRegular.lock,
                  borderRadius: AppDesignTokens.radiusSm,
                  suffixIcon: IconButton(
                    tooltip: _obscureNewPass
                        ? 'Tampilkan sandi baru'
                        : 'Sembunyikan sandi baru',
                    icon: Icon(
                      _obscureNewPass
                          ? PhosphorIconsRegular.eyeSlash
                          : PhosphorIconsRegular.eye,
                      size: 19,
                      color: AppDesignTokens.inkMuted,
                    ),
                    onPressed: () {
                      setState(() => _obscureNewPass = !_obscureNewPass);
                    },
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Kata sandi baru wajib diisi';
                    }
                    if (val.trim().length < 6) {
                      return 'Kata sandi minimal 6 karakter';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppDesignTokens.spaceMd),
                AppTextField(
                  label: 'Konfirmasi Sandi Baru',
                  hint: 'Ulangi kata sandi baru',
                  controller: _confirmPassCtrl,
                  obscureText: _obscureNewPass,
                  prefixIcon: PhosphorIconsRegular.shieldCheck,
                  borderRadius: AppDesignTokens.radiusSm,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Konfirmasi kata sandi wajib diisi';
                    }
                    if (val.trim() != _newPassCtrl.text.trim()) {
                      return 'Konfirmasi kata sandi tidak cocok';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: Text(
            'Batal',
            style: AppDesignTokens.sm(color: AppDesignTokens.inkMuted),
          ),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submitReset,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppDesignTokens.primaryEmerald,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: const RoundedRectangleBorder(
              borderRadius: AppDesignTokens.borderRadiusSm,
            ),
          ),
          child: _isSubmitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(
                  'Simpan Sandi',
                  style: AppDesignTokens.body(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ],
    );
  }
}
