import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../models/user_model.dart';
import '../repositories/profile_repository.dart';
import '../services/profile_validator.dart';
import '../theme/app_design_tokens.dart';
import 'app_text_field.dart';
import 'primary_button.dart';

/// Status siklus hidup formulir profil (Status UI).
enum ProfileFormStatus {
  idle,
  validating,
  submitting,
  success,
  failure,
}

/// Widget formulir profil mahasiswa TitipJalur.
/// Bertanggung jawab murni pada:
/// 1. Rendering kontrol input (Nama, NIM, Email, No. HP, Peran).
/// 2. Pengelolaan status visual UI (Idle, Loading, Success, Error).
/// 
/// Memisahkan tanggung jawab secara tegas:
/// - Aturan validasi didelegasikan ke [ProfileValidator].
/// - Komunikasi jaringan/API didelegasikan ke [ProfileRepository].
class ProfileForm extends ConsumerStatefulWidget {
  final UserModel? initialUser;
  final ValueChanged<UserModel>? onProfileSaved;
  final bool simulateApiError;

  const ProfileForm({
    super.key,
    this.initialUser,
    this.onProfileSaved,
    this.simulateApiError = false,
  });

  @override
  ConsumerState<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<ProfileForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _nimController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  String _selectedRole = 'Mahasiswa';
  ProfileFormStatus _status = ProfileFormStatus.idle;
  String? _errorMessage;
  String? _successMessage;

  // Error messages per field dari ProfileValidator
  String? _nameError;
  String? _nimError;
  String? _emailError;
  String? _phoneError;

  @override
  void initState() {
    super.initState();
    final user = widget.initialUser ?? UserModel.guest();
    _nameController = TextEditingController(text: user.name);
    _nimController = TextEditingController(text: user.nim ?? '22051204001');
    _emailController = TextEditingController(text: user.email);
    _phoneController =
        TextEditingController(text: user.phoneNumber ?? '081234567890');
    _selectedRole = user.role;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nimController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  /// Menjalankan validasi input menggunakan [ProfileValidator] (Avoid duplikasi kode)
  bool _validateInputs() {
    setState(() {
      _status = ProfileFormStatus.validating;
      _nameError = ProfileValidator.validateName(_nameController.text);
      _emailError = ProfileValidator.validateEmail(_emailController.text);
      _nimError = ProfileValidator.validateNim(_nimController.text);
      _phoneError = ProfileValidator.validatePhone(_phoneController.text);
    });

    final hasError = _nameError != null ||
        _emailError != null ||
        _nimError != null ||
        _phoneError != null;

    if (hasError) {
      setState(() {
        _status = ProfileFormStatus.failure;
        _errorMessage = 'Mohon periksa kembali kolom input bertanda merah.';
        _successMessage = null;
      });
      return false;
    }

    setState(() {
      _errorMessage = null;
    });
    return true;
  }

  /// Mengirim data pembaruan ke [ProfileRepository] (Request API)
  Future<void> _handleSubmit() async {
    if (!_validateInputs()) return;

    setState(() {
      _status = ProfileFormStatus.submitting;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      final repository = ref.read(profileRepositoryProvider);
      final updatedUser = await repository.updateProfile(
        name: _nameController.text,
        email: _emailController.text,
        nim: _nimController.text,
        phoneNumber: _phoneController.text,
        role: _selectedRole,
        simulateError: widget.simulateApiError,
      );

      if (!mounted) return;

      setState(() {
        _status = ProfileFormStatus.success;
        _successMessage = 'Profil mahasiswa berhasil diperbarui ke server!';
        _errorMessage = null;
      });

      widget.onProfileSaved?.call(updatedUser);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _status = ProfileFormStatus.failure;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _successMessage = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = _status == ProfileFormStatus.submitting;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Banner Status UI: Error Feedback
          if (_errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(AppDesignTokens.spaceMd),
              decoration: const BoxDecoration(
                color: AppDesignTokens.dangerBg,
                borderRadius: AppDesignTokens.borderRadiusSm,
              ),
              child: Row(
                children: [
                  const Icon(
                    PhosphorIconsBold.warningCircle,
                    color: AppDesignTokens.dangerText,
                    size: 20,
                  ),
                  const SizedBox(width: AppDesignTokens.spaceMd),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: AppDesignTokens.sm(
                        color: const Color(0xFF991B1B),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDesignTokens.cardPadding),
          ],

          // Banner Status UI: Success Feedback
          if (_successMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(AppDesignTokens.spaceMd),
              decoration: const BoxDecoration(
                color: AppDesignTokens.emeraldSoftBg,
                borderRadius: AppDesignTokens.borderRadiusSm,
              ),
              child: Row(
                children: [
                  const Icon(
                    PhosphorIconsBold.checkCircle,
                    color: AppDesignTokens.primaryEmerald,
                    size: 20,
                  ),
                  const SizedBox(width: AppDesignTokens.spaceMd),
                  Expanded(
                    child: Text(
                      _successMessage!,
                      style: AppDesignTokens.sm(
                        color: AppDesignTokens.emeraldDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDesignTokens.cardPadding),
          ],

          // Input: Nama Mahasiswa
          AppTextField(
            label: 'Nama Lengkap Mahasiswa *',
            hint: 'Contoh: Muhammad Naufal Fahrel',
            controller: _nameController,
            prefixIcon: PhosphorIconsRegular.user,
            enabled: !isSubmitting,
            errorText: _nameError,
            textInputAction: TextInputAction.next,
            onChanged: (val) {
              if (_nameError != null) {
                setState(() => _nameError = ProfileValidator.validateName(val));
              }
            },
          ),
          const SizedBox(height: AppDesignTokens.spaceMd),

          // Input: NIM
          AppTextField(
            label: 'Nomor Induk Mahasiswa (NIM) *',
            hint: 'Contoh: 22051204001',
            controller: _nimController,
            prefixIcon: PhosphorIconsRegular.identificationCard,
            keyboardType: TextInputType.number,
            enabled: !isSubmitting,
            errorText: _nimError,
            textInputAction: TextInputAction.next,
            onChanged: (val) {
              if (_nimError != null) {
                setState(() => _nimError = ProfileValidator.validateNim(val));
              }
            },
          ),
          const SizedBox(height: AppDesignTokens.spaceMd),

          // Input: Email Kampus
          AppTextField(
            label: 'Email Kampus *',
            hint: 'Contoh: fahrel.hafiz@student.pradita.ac.id',
            controller: _emailController,
            prefixIcon: PhosphorIconsRegular.envelopeSimple,
            keyboardType: TextInputType.emailAddress,
            enabled: !isSubmitting,
            errorText: _emailError,
            textInputAction: TextInputAction.next,
            onChanged: (val) {
              if (_emailError != null) {
                setState(
                    () => _emailError = ProfileValidator.validateEmail(val));
              }
            },
          ),
          const SizedBox(height: AppDesignTokens.spaceMd),

          // Input: Nomor Telepon / WhatsApp
          AppTextField(
            label: 'Nomor Telepon / WhatsApp *',
            hint: 'Contoh: 081234567890',
            controller: _phoneController,
            prefixIcon: PhosphorIconsRegular.phone,
            keyboardType: TextInputType.phone,
            enabled: !isSubmitting,
            errorText: _phoneError,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _handleSubmit(),
            onChanged: (val) {
              if (_phoneError != null) {
                setState(
                    () => _phoneError = ProfileValidator.validatePhone(val));
              }
            },
          ),
          const SizedBox(height: AppDesignTokens.cardPadding),

          // Pilihan Peran Aktif
          Text(
            'Peran Utama Pengguna:',
            style: AppDesignTokens.sm(
              color: AppDesignTokens.inkSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppDesignTokens.spaceSm),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Text('Mode Pemohon'),
                  selected: _selectedRole == 'Mahasiswa',
                  selectedColor: AppDesignTokens.primaryEmerald,
                  backgroundColor: AppDesignTokens.surfaceWhite,
                  showCheckmark: false,
                  side: BorderSide(
                    color: _selectedRole == 'Mahasiswa'
                        ? AppDesignTokens.primaryEmerald
                        : AppDesignTokens.hairlineBorder,
                  ),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppDesignTokens.borderRadiusPill,
                  ),
                  labelStyle: AppDesignTokens.sm(
                    color: _selectedRole == 'Mahasiswa'
                        ? Colors.white
                        : AppDesignTokens.inkSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: isSubmitting
                      ? null
                      : (selected) {
                          if (selected) {
                            setState(() => _selectedRole = 'Mahasiswa');
                          }
                        },
                ),
              ),
              const SizedBox(width: AppDesignTokens.spaceSm),
              Expanded(
                child: ChoiceChip(
                  label: const Text('Mode Komuter'),
                  selected: _selectedRole == 'Runner',
                  selectedColor: AppDesignTokens.primaryEmerald,
                  backgroundColor: AppDesignTokens.surfaceWhite,
                  showCheckmark: false,
                  side: BorderSide(
                    color: _selectedRole == 'Runner'
                        ? AppDesignTokens.primaryEmerald
                        : AppDesignTokens.hairlineBorder,
                  ),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppDesignTokens.borderRadiusPill,
                  ),
                  labelStyle: AppDesignTokens.sm(
                    color: _selectedRole == 'Runner'
                        ? Colors.white
                        : AppDesignTokens.inkSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: isSubmitting
                      ? null
                      : (selected) {
                          if (selected) {
                            setState(() => _selectedRole = 'Runner');
                          }
                        },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDesignTokens.sectionSpacing),

          // Tombol Submit / Loading Status UI (Anti-Double Tap)
          PrimaryButton(
            label: 'Simpan Pembaruan Profil',
            icon: PhosphorIconsBold.floppyDisk,
            borderRadius: AppDesignTokens.radiusPill,
            width: double.infinity,
            isLoading: isSubmitting,
            onPressed: isSubmitting ? null : _handleSubmit,
          ),
        ],
      ),
    );
  }
}
