import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/profile_validator.dart';
import '../widgets/app_text_field.dart';
import '../widgets/bento_motion.dart';
import '../widgets/fade_slide_entry.dart';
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

  static const Color _primaryEmerald = Color(0xFF059669);
  static const Color _charcoalInk = Color(0xFF111827);
  static const Color _hairlineBorder = Color(0xFFECEEF2);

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
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Kata sandi berhasil diperbarui. Silakan masuk dengan sandi baru.',
              ),
            ),
          ],
        ),
        backgroundColor: _primaryEmerald,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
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
                          borderRadius: BorderRadius.circular(20),
                          child: Image.asset(
                            'assets/images/logo_titipjalur.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: const Color(0xFF065F46),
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
                    const SizedBox(height: 16),
                    Center(
                      child: KineticTextReveal(
                        text: 'TitipJalur',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: _charcoalInk,
                              letterSpacing: -0.6,
                            ) ??
                            const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: _charcoalInk,
                              letterSpacing: -0.6,
                            ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    FadeSlideEntry.staggered(
                      index: 1,
                      child: Text(
                        'P2P Micro-Errand & Commuter Delivery Kampus',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF6B7280),
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // CollectUI-style segmented Login / Register card
                    FadeSlideEntry.staggered(
                      index: 2,
                      child: Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAFAFC),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _hairlineBorder,
                            width: 1.0,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Segmented Mode Toggle
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(12),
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
                            const SizedBox(height: 16),

                            Text(
                              _isRegisterMode
                                  ? 'Buat Akun Mahasiswa'
                                  : 'Masuk ke Akun Anda',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: _charcoalInk,
                                fontSize: 16.5,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _isRegisterMode
                                  ? 'Lengkapi data mahasiswa agar akun tersimpan persisten.'
                                  : 'Masukkan email kampus dan kata sandi akun terdaftar.',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                            const SizedBox(height: 16),

                            if (_authErrorMessage != null) ...[
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF2F2),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFFECACA),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      PhosphorIconsBold.warningCircle,
                                      size: 18,
                                      color: Color(0xFFDC2626),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _authErrorMessage!,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFFB91C1C),
                                          fontWeight: FontWeight.w500,
                                          height: 1.35,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],

                            if (_isRegisterMode) ...[
                              AppTextField(
                                label: 'Nama Lengkap',
                                hint: 'Contoh: Budi Santoso',
                                controller: _nameController,
                                prefixIcon: PhosphorIconsRegular.user,
                                textInputAction: TextInputAction.next,
                                borderRadius: 14,
                                validator: ProfileValidator.validateName,
                                onChanged: (_) {
                                  if (_authErrorMessage != null) {
                                    setState(() => _authErrorMessage = null);
                                  }
                                },
                              ),
                              const SizedBox(height: 14),
                              AppTextField(
                                label: 'NIM',
                                hint: '8-15 digit NIM (contoh: 22051204001)',
                                controller: _nimController,
                                keyboardType: TextInputType.number,
                                prefixIcon: PhosphorIconsRegular.identificationCard,
                                textInputAction: TextInputAction.next,
                                borderRadius: 14,
                                validator: ProfileValidator.validateNim,
                                onChanged: (_) {
                                  if (_authErrorMessage != null) {
                                    setState(() => _authErrorMessage = null);
                                  }
                                },
                              ),
                              const SizedBox(height: 14),
                            ],

                            AppTextField(
                              label: 'Email Kampus',
                              hint: 'nama@kampus.ac.id',
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              prefixIcon: PhosphorIconsRegular.envelopeSimple,
                              textInputAction: TextInputAction.next,
                              borderRadius: 14,
                              validator: ProfileValidator.validateEmail,
                              onChanged: (_) {
                                if (_authErrorMessage != null) {
                                  setState(() => _authErrorMessage = null);
                                }
                              },
                            ),
                            const SizedBox(height: 14),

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
                              borderRadius: 14,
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
                                  color: const Color(0xFF6B7280),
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
                              const SizedBox(height: 14),
                              AppTextField(
                                label: 'Konfirmasi Kata Sandi',
                                hint: 'Ulangi kata sandi',
                                controller: _confirmPasswordController,
                                obscureText: _obscureConfirmPassword,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _handleSubmit(),
                                prefixIcon: PhosphorIconsRegular.shieldCheck,
                                borderRadius: 14,
                                suffixIcon: IconButton(
                                  tooltip: _obscureConfirmPassword
                                      ? 'Tampilkan konfirmasi sandi'
                                      : 'Sembunyikan konfirmasi sandi',
                                  icon: Icon(
                                    _obscureConfirmPassword
                                        ? PhosphorIconsRegular.eyeSlash
                                        : PhosphorIconsRegular.eye,
                                    color: const Color(0xFF6B7280),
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
                              const SizedBox(height: 14),
                              const Text(
                                'Peran Utama',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF374151),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  _buildRoleChip('Mahasiswa', 'Pemohon Titipan'),
                                  const SizedBox(width: 8),
                                  _buildRoleChip('Runner', 'Komuter Pengantar'),
                                ],
                              ),
                            ] else ...[
                              const SizedBox(height: 6),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: _isLoading
                                      ? null
                                      : _openForgotPasswordDialog,
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    minimumSize: const Size(0, 32),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text(
                                    'Lupa Password?',
                                    style: TextStyle(
                                      color: _primaryEmerald,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],

                            const SizedBox(height: 16),
                            PrimaryButton(
                              label: _isRegisterMode ? 'Buat Akun' : 'Masuk',
                              height: 50,
                              borderRadius: 14,
                              color: _primaryEmerald,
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
                    const SizedBox(height: 22),

                    // Quick access remains available as requested
                    FadeSlideEntry.staggered(
                      index: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Divider(color: _hairlineBorder),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                child: Text(
                                  'ATAU',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: const Color(0xFF9CA3AF),
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ),
                              const Expanded(
                                child: Divider(color: _hairlineBorder),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          PrimaryButton(
                            label: 'Masuk Instan (Akses Mahasiswa)',
                            height: 48,
                            borderRadius: 14,
                            icon: PhosphorIconsBold.graduationCap,
                            isOutlined: true,
                            isLoading: _isQuickLoginLoading,
                            color: _primaryEmerald,
                            onPressed: _handleQuickAccess,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    FadeSlideEntry.staggered(
                      index: 4,
                      child: const Text(
                        'TitipJalur • Komunitas Komuter Kampus',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 11.5,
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
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? _primaryEmerald : const Color(0xFF6B7280),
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
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFECFDF5) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? _primaryEmerald : _hairlineBorder,
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                role,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? _primaryEmerald : _charcoalInk,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: Color(0xFF6B7280),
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
      backgroundColor: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFECEEF2)),
      ),
      title: const Row(
        children: [
          Icon(PhosphorIconsBold.key, color: Color(0xFF059669)),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Reset Kata Sandi',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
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
                const Text(
                  'Verifikasi email kampus dan NIM terdaftar untuk mengganti kata sandi Anda.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF6B7280),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                if (_dialogError != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFECACA)),
                    ),
                    child: Text(
                      _dialogError!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFB91C1C),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                AppTextField(
                  label: 'Email Kampus Terdaftar',
                  hint: 'nama@kampus.ac.id',
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: PhosphorIconsRegular.envelopeSimple,
                  borderRadius: 12,
                  validator: ProfileValidator.validateEmail,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'NIM Terdaftar',
                  hint: '8-15 digit NIM Anda',
                  controller: _nimCtrl,
                  keyboardType: TextInputType.number,
                  prefixIcon: PhosphorIconsRegular.identificationCard,
                  borderRadius: 12,
                  validator: ProfileValidator.validateNim,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'Kata Sandi Baru',
                  hint: 'Minimal 6 karakter',
                  controller: _newPassCtrl,
                  obscureText: _obscureNewPass,
                  prefixIcon: PhosphorIconsRegular.lock,
                  borderRadius: 12,
                  suffixIcon: IconButton(
                    tooltip: _obscureNewPass
                        ? 'Tampilkan sandi baru'
                        : 'Sembunyikan sandi baru',
                    icon: Icon(
                      _obscureNewPass
                          ? PhosphorIconsRegular.eyeSlash
                          : PhosphorIconsRegular.eye,
                      size: 19,
                      color: const Color(0xFF6B7280),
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
                const SizedBox(height: 12),
                AppTextField(
                  label: 'Konfirmasi Sandi Baru',
                  hint: 'Ulangi kata sandi baru',
                  controller: _confirmPassCtrl,
                  obscureText: _obscureNewPass,
                  prefixIcon: PhosphorIconsRegular.shieldCheck,
                  borderRadius: 12,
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
          child: const Text(
            'Batal',
            style: TextStyle(color: Color(0xFF6B7280)),
          ),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submitReset,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF059669),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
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
              : const Text(
                  'Simpan Sandi',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
        ),
      ],
    );
  }
}
