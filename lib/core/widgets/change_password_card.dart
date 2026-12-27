import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/standard_form_fields.dart';
import 'package:mobile_smk/core/widgets/state_views.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Kartu Form Ubah Kata Sandi reusable berstandar rapi untuk halaman Biodata Siswa maupun Guru.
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

    return StandardFormSectionCard(
      title: 'Keamanan Akun',
      subtitle:
          'Isi kolom di bawah ini hanya jika ingin memperbarui kata sandi masuk.',
      icon: Icons.lock_outline_rounded,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StandardTextFieldBlock(
                label: 'Kata Sandi Saat Ini',
                controller: _currentPwdCtrl,
                hintText: 'Masukkan kata sandi saat ini',
                prefixIcon: Icons.vpn_key_outlined,
                enabled: !_isSaving,
                obscureText: true,
                requiredField: true,
                validator: (val) => (val ?? '').trim().isEmpty
                    ? 'Kata sandi saat ini wajib diisi.'
                    : null,
              ),
              StandardTextFieldBlock(
                label: 'Kata Sandi Baru',
                controller: _newPwdCtrl,
                hintText: 'Minimal 6 karakter',
                prefixIcon: Icons.lock_reset_rounded,
                enabled: !_isSaving,
                obscureText: true,
                requiredField: true,
                validator: (val) => (val ?? '').trim().length < 6
                    ? 'Kata sandi baru minimal 6 karakter.'
                    : null,
              ),
              StandardTextFieldBlock(
                label: 'Konfirmasi Kata Sandi Baru',
                controller: _confirmPwdCtrl,
                hintText: 'Ulangi kata sandi baru',
                prefixIcon: Icons.verified_user_outlined,
                enabled: !_isSaving,
                obscureText: true,
                requiredField: true,
                validator: (val) =>
                    (val ?? '').trim() != _newPwdCtrl.text.trim()
                        ? 'Konfirmasi kata sandi tidak cocok.'
                        : null,
              ),
              if (_errorText != null) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                  child: Text(
                    _errorText!,
                    style: AppTypography.caption.copyWith(
                      color:
                          isDark ? const Color(0xFFFCA5A5) : AppColors.danger,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s4),
              TactilePress(
                enabled: !_isSaving,
                onTap: _isSaving ? null : _submit,
                borderRadius: 999,
                child: SizedBox(
                  height: AppSpacing.minTouchTarget,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      shape: const StadiumBorder(),
                    ),
                    onPressed: _isSaving ? null : _submit,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.lock_outline_rounded, size: 18),
                    label: const Text('Perbarui Kata Sandi'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
