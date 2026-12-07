import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/profile_validator.dart';
import '../theme/app_design_tokens.dart';
import '../widgets/app_text_field.dart';
import '../widgets/bento_motion.dart';
import '../widgets/fade_slide_entry.dart';
import '../widgets/primary_button.dart';
import '../widgets/responsive_container.dart';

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
      backgroundColor: AppDesignTokens.surfaceWhite,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDesignTokens.pageMargin,
              vertical: AppDesignTokens.sectionSpacingLg,
            ),
            child: ResponsiveContainer(
              maxWidth: 420,
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BentoLaunchStage(
                      size: 82,
                      logo: Hero(
                        tag: 'titipjalur_logo',
                        child: ClipRRect(
                          borderRadius: AppDesignTokens.borderRadiusCard,
                          child: Image.asset(
                            'assets/images/logo_titipjalur.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: AppDesignTokens.emeraldDark,
                              child: const Icon(
                                PhosphorIconsBold.moped,
                                size: 38,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDesignTokens.spaceLg),
                    Center(
                      child: KineticTextReveal(
                        text: 'TitipJalur',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium?.copyWith(
                              fontSize: AppDesignTokens.fontSizeDisplay,
                              fontWeight: FontWeight.w800,
                              color: AppDesignTokens.inkPrimary,
                              letterSpacing: -0.6,
                            ) ??
                            AppDesignTokens.display(
                              color: AppDesignTokens.inkPrimary,
                              letterSpacing: -0.6,
                              tabular: false,
                            ),
                      ),
                    ),
                    const SizedBox(height: AppDesignTokens.spaceXs),
                    FadeSlideEntry.staggered(
                      index: 1,
                      child: Text(
                        'P2P Micro-Errand & Commuter Delivery Kampus',
                        textAlign: TextAlign.center,
                        style: AppDesignTokens.sm(
                          color: AppDesignTokens.inkMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDesignTokens.sectionSpacingLg),

                    // CollectUI-style segmented Login / Register card
                    FadeSlideEntry.staggered(
                      index: 2,
                      child: Container(
                        padding: const EdgeInsets.all(
                          AppDesignTokens.sectionSpacing,
                        ),
                        decoration: const BoxDecoration(
                          color: AppDesignTokens.surfaceSubtle,
                          borderRadius: AppDesignTokens.borderRadiusCard,
                          boxShadow: AppDesignTokens.shadowCard,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Segmented Mode Toggle
                            Container(
                              padding: const EdgeInsets.all(
                                AppDesignTokens.spaceXs,
                              ),
                              decoration: const BoxDecoration(
                                color: AppDesignTokens.surfaceMuted,
                                borderRadius: AppDesignTokens.borderRadiusSm,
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
                            ),
                            const SizedBox(height: AppDesignTokens.spaceLg),

                            Text(
                              _isRegisterMode
                                  ? 'Buat Akun Mahasiswa'
                                  : 'Masuk ke Akun Anda',
                              style: AppDesignTokens.subhead(
                                fontWeight: FontWeight.w700,
                                color: AppDesignTokens.inkPrimary,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: AppDesignTokens.spaceXs),
                            Text(
                              _isRegisterMode
                                  ? 'Lengkapi data mahasiswa agar akun tersimpan persisten.'
                                  : 'Masukkan email kampus dan kata sandi akun terdaftar.',
                              style: AppDesignTokens.sm(
                                color: AppDesignTokens.inkMuted,
                              ),
                            ),
                            const SizedBox(height: AppDesignTokens.spaceLg),

                            if (_authErrorMessage != null) ...[
                              Container(
                                padding: const EdgeInsets.all(
                                  AppDesignTokens.spaceMd,
                                ),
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
                                    const SizedBox(
                                      width: AppDesignTokens.spaceSm,
                                    ),
                                    Expanded(
                                      child: Text(
                                        _authErrorMessage!,
                                        style: AppDesignTokens.sm(
                                          color: AppDesignTokens.dangerText,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppDesignTokens.spaceMd),
                            ],

                            if (_isRegisterMode) ...[
                              AppTextField(
                                label: 'Nama Lengkap',
                                hint: 'Contoh: Budi Santoso',
                                controller: _nameController,
                                prefixIcon: PhosphorIconsRegular.user,
                                textInputAction: TextInputAction.next,
                                borderRadius: AppDesignTokens.radiusSm,
                                fillColor: AppDesignTokens.surfaceWhite,
                                validator: ProfileValidator.validateName,
                                onChanged: (_) {
                                  if (_authErrorMessage != null) {
                                    setState(() => _authErrorMessage = null);
                                  }
                                },
                              ),
                              const SizedBox(height: AppDesignTokens.spaceMd),
                              AppTextField(
                                label: 'NIM',
                                hint: '8-15 digit NIM (contoh: 22051204001)',
                                controller: _nimController,
                                keyboardType: TextInputType.number,
                                prefixIcon:
                                    PhosphorIconsRegular.identificationCard,
                                textInputAction: TextInputAction.next,
                                borderRadius: AppDesignTokens.radiusSm,
                                fillColor: AppDesignTokens.surfaceWhite,
                                validator: ProfileValidator.validateNim,
                                onChanged: (_) {
                                  if (_authErrorMessage != null) {
                                    setState(() => _authErrorMessage = null);
                                  }
                                },
                              ),
                              const SizedBox(height: AppDesignTokens.spaceMd),
                            ],

                            AppTextField(
                              label: 'Email Kampus',
                              hint: 'nama@kampus.ac.id',
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              prefixIcon: PhosphorIconsRegular.envelopeSimple,
                              textInputAction: TextInputAction.next,
                              borderRadius: AppDesignTokens.radiusSm,
                              fillColor: AppDesignTokens.surfaceWhite,
                              validator: ProfileValidator.validateEmail,
                              onChanged: (_) {
                                if (_authErrorMessage != null) {
                                  setState(() => _authErrorMessage = null);
                                }
                              },
                            ),
                            const SizedBox(height: AppDesignTokens.spaceMd),

                            AppTextField(
                              label: 'Kata Sandi',
                              hint: 'Minimal 6 karakter',
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              textInputAction: _isRegisterMode
                                  ? TextInputAction.next
                                  : TextInputAction.done,
                              onFieldSubmitted:
                                  _isRegisterMode ? null : (_) => _handleSubmit(),
                              prefixIcon: PhosphorIconsRegular.lock,
                              borderRadius: AppDesignTokens.radiusSm,
                              fillColor: AppDesignTokens.surfaceWhite,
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
                                  setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  );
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
                            ),

                            if (_isRegisterMode) ...[
                              const SizedBox(height: AppDesignTokens.spaceMd),
                              AppTextField(
                                label: 'Konfirmasi Kata Sandi',
                                hint: 'Ulangi kata sandi',
                                controller: _confirmPasswordController,
                                obscureText: _obscureConfirmPassword,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _handleSubmit(),
                                prefixIcon: PhosphorIconsRegular.shieldCheck,
                                borderRadius: AppDesignTokens.radiusSm,
                                fillColor: AppDesignTokens.surfaceWhite,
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
                                    setState(
                                      () => _obscureConfirmPassword =
                                          !_obscureConfirmPassword,
                                    );
                                  },
                                ),
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return 'Konfirmasi kata sandi wajib diisi';
                                  }
                                  if (val.trim() !=
                                      _passwordController.text.trim()) {
                                    return 'Konfirmasi kata sandi tidak cocok';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: AppDesignTokens.spaceMd),
                              Text(
                                'Peran Utama',
                                style: AppDesignTokens.sm(
                                  fontWeight: FontWeight.w600,
                                  color: AppDesignTokens.inkSecondary,
                                ),
                              ),
                              const SizedBox(height: AppDesignTokens.spaceSm),
                              Row(
                                children: [
                                  _buildRoleChip('Mahasiswa', 'Pemohon Titipan'),
                                  const SizedBox(
                                    width: AppDesignTokens.spaceSm,
                                  ),
                                  _buildRoleChip('Runner', 'Komuter Pengantar'),
                                ],
                              ),
                            ] else ...[
                              const SizedBox(height: AppDesignTokens.spaceXs),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: _isLoading
                                      ? null
                                      : _openForgotPasswordDialog,
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppDesignTokens.spaceSm,
                                      vertical: AppDesignTokens.spaceXs,
                                    ),
                                    minimumSize: const Size(0, 32),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    'Lupa Password?',
                                    style: AppDesignTokens.sm(
                                      color: AppDesignTokens.primaryEmerald,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],

                            const SizedBox(height: AppDesignTokens.spaceLg),
                            PrimaryButton(
                              label: _isRegisterMode ? 'Buat Akun' : 'Masuk',
                              height: 50,
                              borderRadius: AppDesignTokens.radiusSm,
                              color: AppDesignTokens.primaryEmerald,
                              icon: _isRegisterMode
                                  ? PhosphorIconsBold.userPlus
                                  : PhosphorIconsBold.signIn,
                              isLoading: _isLoading,
                              onPressed: _handleSubmit,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDesignTokens.sectionSpacing),

                    // Quick access remains available as requested
                    FadeSlideEntry.staggered(
                      index: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Divider(
                                  color: AppDesignTokens.hairlineBorder,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppDesignTokens.spaceMd,
                                ),
                                child: Text(
                                  'ATAU',
                                  style: AppDesignTokens.xs(
                                    color: AppDesignTokens.inkSubtle,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ),
                              const Expanded(
                                child: Divider(
                                  color: AppDesignTokens.hairlineBorder,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppDesignTokens.spaceLg),
                          PrimaryButton(
                            label: 'Masuk Instan (Akses Mahasiswa)',
                            height: 48,
                            borderRadius: AppDesignTokens.radiusSm,
                            icon: PhosphorIconsBold.graduationCap,
                            isOutlined: true,
                            isLoading: _isQuickLoginLoading,
                            color: AppDesignTokens.primaryEmerald,
                            onPressed: _handleQuickAccess,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDesignTokens.sectionSpacingLg),

                    FadeSlideEntry.staggered(
                      index: 4,
                      child: Text(
                        'TitipJalur • Komunitas Komuter Kampus',
                        textAlign: TextAlign.center,
                        style: AppDesignTokens.xs(
                          color: AppDesignTokens.inkSubtle,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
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
          duration: const Duration(milliseconds: 200),
          curve: BentoCurves.expoOut,
          padding: const EdgeInsets.symmetric(vertical: AppDesignTokens.spaceSm),
          decoration: BoxDecoration(
            color:
                isSelected ? AppDesignTokens.surfaceWhite : Colors.transparent,
            borderRadius: BorderRadius.circular(AppDesignTokens.spaceSm),
            boxShadow: isSelected
                ? AppDesignTokens.shadowAmbientSm
                : AppDesignTokens.shadowNone,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppDesignTokens.sm(
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected
                  ? AppDesignTokens.primaryEmerald
                  : AppDesignTokens.inkMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleChip(String role, String subtitle) {
    final isSelected = _selectedRole == role;
    return Expanded(
      child: InkWell(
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
            borderRadius: AppDesignTokens.borderRadiusSm,
            boxShadow: isSelected
                ? AppDesignTokens.shadowEmeraldGlow
                : AppDesignTokens.shadowAmbientSm,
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
      ),
    );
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
      content: SizedBox(
        width: 360,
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
                  hint: 'nama@kampus.ac.id',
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
