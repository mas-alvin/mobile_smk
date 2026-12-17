import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Halaman Login murni dengan Glassmorphism transparan di atas kanvas mesh Hijau & Kuning AMT,
/// tanpa blok header solid di bagian atas.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.state});

  final AppState state;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _nisnController =
      TextEditingController(text: '0081234567');
  final TextEditingController _passwordController =
      TextEditingController(text: 'siswa123');
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _nisnController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _errorMessage = null);
    final err = await widget.state.signInWithStudentAccount(
      nisnOrUsername: _nisnController.text,
      password: _passwordController.text,
    );
    if (mounted && err != null) {
      setState(() => _errorMessage = err);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasMobile,
      body: GlassMeshBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s20,
                vertical: AppSpacing.s24,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: SmoothEntrance(
                  offsetY: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Column(
                        children: [
                          GlassContainer(
                            padding: const EdgeInsets.all(AppSpacing.s12),
                            borderRadius: AppSpacing.radiusModal,
                            fillColor: Colors.white.withValues(alpha: 0.80),
                            child: Image.asset(
                              'assets/images/logo_al_mujtama.png',
                              width: 52,
                              height: 52,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          Text(
                            'SMK Al-Mujtama\'',
                            textAlign: TextAlign.center,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.brandPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Text(
                            'Portal Wali Siswa',
                            textAlign: TextAlign.center,
                            style: AppTypography.h1.copyWith(fontSize: 22),
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Text(
                            'Masuk dengan akun siswa untuk memantau kehadiran dan rapor',
                            textAlign: TextAlign.center,
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s24),
                      GlassContainer(
                        padding: const EdgeInsets.all(AppSpacing.s20),
                        borderRadius: 20,
                        fillColor: Colors.white.withValues(alpha: 0.76),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Masuk Akun Siswa', style: AppTypography.h2),
                            const SizedBox(height: AppSpacing.s4),
                            Text(
                              'Gunakan NISN atau username dari operator sekolah',
                              style: AppTypography.caption,
                            ),
                            const SizedBox(height: AppSpacing.s20),
                            Text(
                              'NISN atau Username Siswa',
                              style: AppTypography.label,
                            ),
                            const SizedBox(height: AppSpacing.s8),
                            TextField(
                              controller: _nisnController,
                              keyboardType: TextInputType.text,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                hintText: 'Contoh: 0081234567',
                                prefixIcon: Icon(
                                  Icons.badge_outlined,
                                  size: 18,
                                  color: AppColors.neutral500,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s16),
                            Text('Kata Sandi', style: AppTypography.label),
                            const SizedBox(height: AppSpacing.s8),
                            TextField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _submit(),
                              decoration: InputDecoration(
                                hintText: 'Masukkan kata sandi',
                                prefixIcon: const Icon(
                                  Icons.lock_outline_rounded,
                                  size: 18,
                                  color: AppColors.neutral500,
                                ),
                                suffixIcon: IconButton(
                                  tooltip: _obscurePassword
                                      ? 'Tampilkan sandi'
                                      : 'Sembunyikan sandi',
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    size: 18,
                                    color: AppColors.neutral500,
                                  ),
                                ),
                              ),
                            ),
                            if (_errorMessage != null) ...[
                              const SizedBox(height: AppSpacing.s12),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(AppSpacing.s12),
                                decoration: BoxDecoration(
                                  color: AppColors.dangerBg,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusButton,
                                  ),
                                  border: Border.all(
                                    color:
                                        AppColors.danger.withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Text(
                                  _errorMessage!,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.danger,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.s20),
                            SizedBox(
                              width: double.infinity,
                              height: AppSpacing.minTouchTarget,
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap:
                                      widget.state.isSigningIn ? null : _submit,
                                  borderRadius: BorderRadius.circular(999),
                                  child: Ink(
                                    decoration: BoxDecoration(
                                      gradient: AppColors.headerEmeraldGradient,
                                      borderRadius: BorderRadius.circular(999),
                                      boxShadow: AppSpacing.elevation1,
                                    ),
                                    child: Center(
                                      child: widget.state.isSigningIn
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white,
                                              ),
                                            )
                                          : Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Container(
                                                  width: 8,
                                                  height: 8,
                                                  decoration: const BoxDecoration(
                                                    color: AppColors
                                                        .brandAccentYellow,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                                const SizedBox(
                                                  width: AppSpacing.s8,
                                                ),
                                                const Text(
                                                  'Masuk',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      Text(
                        'Kendala masuk atau lupa kata sandi dapat menghubungi tata usaha SMK Al-Mujtama\'.',
                        textAlign: TextAlign.center,
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
