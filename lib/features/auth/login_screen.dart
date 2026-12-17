import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Halaman Login murni tanpa header blok berwarna, mengikuti aturan Unslop:
/// kanvas netral tenang, logo SMK Al-Mujtama' terpusat, kartu form bersih, dan satu CTA utama.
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
      body: SafeArea(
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
                    // Identitas SMK murni di atas kanvas tenang (tanpa banner blok hijau)
                    Column(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          padding: const EdgeInsets.all(AppSpacing.s8),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceCard,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusModal),
                            border: Border.all(color: AppColors.hairline),
                            boxShadow: AppSpacing.elevation1,
                          ),
                          child: Image.asset(
                            'assets/images/logo_al_mujtama.png',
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

                    // Kartu Form Login bersih dengan hairline border
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.s20),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusModal),
                        border: Border.all(color: AppColors.hairline),
                        boxShadow: AppSpacing.elevation1,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Masuk Akun Siswa', style: AppTypography.h2),
                          const SizedBox(height: AppSpacing.s4),
                          Text(
                            'Gunakan NISN atau username yang diberikan operator sekolah',
                            style: AppTypography.caption,
                          ),
                          const SizedBox(height: AppSpacing.s20),
                          Text('NISN atau Username Siswa',
                              style: AppTypography.label),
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
                            child: ElevatedButton(
                              onPressed:
                                  widget.state.isSigningIn ? null : _submit,
                              child: widget.state.isSigningIn
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text('Masuk'),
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
    );
  }
}
