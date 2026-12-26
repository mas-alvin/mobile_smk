import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/state_views.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Kartu Form Ubah Kata Sandi reusable untuk halaman Biodata Siswa maupun Guru.
class ChangePasswordCard extends StatefulWidget {
  const ChangePasswordCard({super.key, required this.state});

  final AppState state;

  @override
  State<ChangePasswordCard> createState() => _ChangePasswordCardState();
}

class _ChangePasswordCardState extends State<ChangePasswordCard> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _currentPwdCtrl = TextEditingController();
  final TextEditingController _newPwdCtrl = TextEditingController();
  final TextEditingController _confirmPwdCtrl = TextEditingController();
  bool _isSaving = false;
  String? _errorText;

  @override
  void dispose() {
    _currentPwdCtrl.dispose();
    _newPwdCtrl.dispose();
    _confirmPwdCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _errorText = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    final err = await widget.state.updateUserPassword(
      currentPassword: _currentPwdCtrl.text.trim(),
      password: _newPwdCtrl.text.trim(),
      passwordConfirmation: _confirmPwdCtrl.text.trim(),
    );
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (err != null) {
      setState(() => _errorText = err);
      return;
    }

    _currentPwdCtrl.clear();
    _newPwdCtrl.clear();
    _confirmPwdCtrl.clear();
    await showSuccessLottieDialog(
      context,
      title: 'Kata Sandi Diperbarui',
      subtitle: 'Kata sandi baru siap digunakan untuk masuk berikutnya.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

    return GlassContainer(
      padding: const EdgeInsets.all(AppSpacing.s20),
      borderRadius: 22,
      fillColor: Colors.white.withValues(alpha: 0.86),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Keamanan Akun',
              style: AppTypography.h2.copyWith(color: titleColor),
            ),
            const SizedBox(height: 4),
            Text(
              'Isi kolom di bawah ini hanya jika ingin memperbarui kata sandi masuk.',
              style: AppTypography.caption.copyWith(color: subColor),
            ),
            const SizedBox(height: AppSpacing.s12),
            TextFormField(
              controller: _currentPwdCtrl,
              enabled: !_isSaving,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Kata Sandi Saat Ini',
              ),
              validator: (val) => (val ?? '').trim().isEmpty
                  ? 'Kata sandi saat ini wajib diisi.'
                  : null,
            ),
            const SizedBox(height: AppSpacing.s12),
            TextFormField(
              controller: _newPwdCtrl,
              enabled: !_isSaving,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Kata Sandi Baru',
              ),
              validator: (val) => (val ?? '').trim().length < 6
                  ? 'Kata sandi baru minimal 6 karakter.'
                  : null,
            ),
            const SizedBox(height: AppSpacing.s12),
            TextFormField(
              controller: _confirmPwdCtrl,
              enabled: !_isSaving,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Konfirmasi Kata Sandi Baru',
              ),
              validator: (val) =>
                  (val ?? '').trim() != _newPwdCtrl.text.trim()
                      ? 'Konfirmasi kata sandi tidak cocok.'
                      : null,
            ),
            if (_errorText != null) ...[
              const SizedBox(height: AppSpacing.s12),
              Text(
                _errorText!,
                style: AppTypography.caption.copyWith(
                  color:
                      isDark ? const Color(0xFFFCA5A5) : AppColors.danger,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s16),
            TactilePress(
              enabled: !_isSaving,
              onTap: _isSaving ? null : _submit,
              borderRadius: AppSpacing.radiusButton,
              child: OutlinedButton(
                onPressed: _isSaving ? null : _submit,
                child: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Perbarui Kata Sandi'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
