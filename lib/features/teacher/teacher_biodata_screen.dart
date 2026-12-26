import 'dart:convert';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/change_password_card.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/state_views.dart';
import 'package:mobile_smk/core/widgets/status_badge.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Halaman Detail & Edit Biodata Guru tersinkron ke `POST /api/mobile/v1/profile`.
class TeacherBiodataScreen extends StatefulWidget {
  const TeacherBiodataScreen({
    super.key,
    required this.state,
    this.heroTag = 'teacher-photo-avatar',
  });

  final AppState state;
  final String heroTag;

  @override
  State<TeacherBiodataScreen> createState() => _TeacherBiodataScreenState();
}

class _TeacherBiodataScreenState extends State<TeacherBiodataScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _fullNameCtrl;
  late final TextEditingController _birthPlaceCtrl;
  late final TextEditingController _birthDateCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _educationCtrl;
  late final TextEditingController _addressCtrl;

  String? _photoBase64;
  bool _isSaving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    final t = widget.state.activeTeacher;
    _fullNameCtrl = TextEditingController(text: t.name == '-' ? '' : t.name);
    _birthPlaceCtrl = TextEditingController(text: t.birthPlace);
    _birthDateCtrl = TextEditingController(text: t.birthDate);
    _phoneCtrl = TextEditingController(text: t.phone);
    _educationCtrl = TextEditingController(
      text: t.education == '-' ? '' : t.education,
    );
    _addressCtrl = TextEditingController(text: t.address);
  }

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _birthPlaceCtrl.dispose();
    _birthDateCtrl.dispose();
    _phoneCtrl.dispose();
    _educationCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 900,
      imageQuality: 82,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    final mime = picked.path.toLowerCase().endsWith('.png')
        ? 'image/png'
        : 'image/jpeg';
    if (!mounted) return;
    setState(() {
      _photoBase64 = 'data:$mime;base64,${base64Encode(bytes)}';
    });
  }

  Future<void> _saveBiodata() async {
    FocusScope.of(context).unfocus();
    setState(() => _saveError = null);

    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    final payload = <String, dynamic>{
      'full_name': _fullNameCtrl.text.trim(),
      'birth_place': _birthPlaceCtrl.text.trim(),
      'birth_date': _birthDateCtrl.text.trim(),
      'phone': _phoneCtrl.text.trim(),
      'education': _educationCtrl.text.trim(),
      'address': _addressCtrl.text.trim(),
    };
    if (_photoBase64 != null) {
      payload['photo_base64'] = _photoBase64;
    }

    final err = await widget.state.updateUserProfile(payload);
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (err != null) {
      setState(() => _saveError = err);
      return;
    }

    await showSuccessLottieDialog(
      context,
      title: 'Profil Guru Disimpan',
      subtitle: 'Biodata & foto profil guru berhasil disinkronkan ke server.',
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final t = widget.state.activeTeacher;
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

    return Scaffold(
      backgroundColor: isDark ? AppColors.canvasDark : AppColors.canvasMobile,
      body: GlassMeshBackdrop(
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              SmkRoundedHeader(
                bottomRadius: 24,
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Kembali',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Detail & Edit Biodata Guru',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Sinkronisasi Data Pendidik SMK Al-Mujtama\'',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s16,
                    AppSpacing.s16,
                    AppSpacing.s16,
                    AppSpacing.s24,
                  ),
                  children: [
                    GlassContainer(
                      padding: const EdgeInsets.all(AppSpacing.s16),
                      borderRadius: 22,
                      fillColor: Colors.white.withValues(alpha: 0.86),
                      child: Row(
                        children: [
                          Hero(
                            tag: widget.heroTag,
                            child: Container(
                              width: 75,
                              height: 100, // Rasio 3x4
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                color: Colors.white,
                                border: Border.all(
                                  color: AppColors.brandAccentYellow,
                                  width: 2,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(11),
                                child: StudentPhotoImage(
                                  photoUrl: _photoBase64 ?? t.photoUrl,
                                  cacheWidth: 260,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.name,
                                  style: AppTypography.h2.copyWith(
                                    color: titleColor,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'NIP ${t.nip} • ${t.unit}',
                                  style: AppTypography.caption.copyWith(
                                    color: subColor,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s8),
                                Wrap(
                                  spacing: AppSpacing.s8,
                                  runSpacing: AppSpacing.s8,
                                  children: [
                                    StatusBadge(
                                      label: t.roleTitle,
                                      textColor: AppColors.brandDarkPine,
                                      backgroundColor:
                                          AppColors.brandAccentYellow,
                                    ),
                                    OutlinedButton.icon(
                                      onPressed: _isSaving ? null : _pickPhoto,
                                      icon: const Icon(
                                        Icons.photo_camera_outlined,
                                        size: 16,
                                      ),
                                      label: const Text('Ganti Foto'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ).animateStaggered(0),
                    const SizedBox(height: AppSpacing.s16),
                    GlassContainer(
                      padding: const EdgeInsets.all(AppSpacing.s20),
                      borderRadius: 22,
                      fillColor: Colors.white.withValues(alpha: 0.86),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Biodata Guru & Tenaga Pendidik',
                              style: AppTypography.h2.copyWith(
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s16),
                            TextFormField(
                              controller: _fullNameCtrl,
                              enabled: !_isSaving,
                              decoration: const InputDecoration(
                                labelText: 'Nama Lengkap & Gelar',
                                prefixIcon:
                                    Icon(Icons.badge_outlined, size: 18),
                              ),
                              validator: (val) => (val ?? '').trim().length < 2
                                  ? 'Nama lengkap minimal 2 karakter.'
                                  : null,
                            ),
                            const SizedBox(height: AppSpacing.s12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _birthPlaceCtrl,
                                    enabled: !_isSaving,
                                    decoration: const InputDecoration(
                                      labelText: 'Tempat Lahir',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.s8),
                                Expanded(
                                  child: TextFormField(
                                    controller: _birthDateCtrl,
                                    enabled: !_isSaving,
                                    readOnly: true,
                                    onTap: _isSaving
                                        ? null
                                        : () async {
                                            final parsed = DateTime.tryParse(
                                                    _birthDateCtrl.text) ??
                                                DateTime(1990, 1, 1);
                                            final picked = await showDatePicker(
                                              context: context,
                                              initialDate: parsed,
                                              firstDate: DateTime(1955),
                                              lastDate: DateTime.now(),
                                            );
                                            if (picked != null) {
                                              final m = picked.month
                                                  .toString()
                                                  .padLeft(2, '0');
                                              final d = picked.day
                                                  .toString()
                                                  .padLeft(2, '0');
                                              _birthDateCtrl.text =
                                                  '${picked.year}-$m-$d';
                                            }
                                          },
                                    decoration: const InputDecoration(
                                      labelText: 'Tgl Lahir (YYYY-MM-DD)',
                                      suffixIcon: Icon(
                                        Icons.calendar_today_outlined,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.s12),
                            TextFormField(
                              controller: _educationCtrl,
                              enabled: !_isSaving,
                              decoration: const InputDecoration(
                                labelText: 'Pendidikan Terakhir',
                                prefixIcon:
                                    Icon(Icons.school_outlined, size: 18),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s12),
                            TextFormField(
                              controller: _phoneCtrl,
                              enabled: !_isSaving,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'No. HP / WhatsApp',
                                prefixIcon: Icon(Icons.phone_outlined, size: 18),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s12),
                            TextFormField(
                              controller: _addressCtrl,
                              enabled: !_isSaving,
                              maxLines: 2,
                              decoration: const InputDecoration(
                                labelText: 'Alamat Lengkap',
                                prefixIcon:
                                    Icon(Icons.home_outlined, size: 18),
                              ),
                            ),
                            if (_saveError != null) ...[
                              const SizedBox(height: AppSpacing.s12),
                              Text(
                                _saveError!,
                                style: AppTypography.caption.copyWith(
                                  color: isDark
                                      ? const Color(0xFFFCA5A5)
                                      : AppColors.danger,
                                ),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.s20),
                            TactilePress(
                              enabled: !_isSaving,
                              onTap: _isSaving ? null : _saveBiodata,
                              borderRadius: AppSpacing.radiusButton,
                              child: Container(
                                height: AppSpacing.minTouchTarget,
                                decoration: BoxDecoration(
                                  gradient: AppColors.headerEmeraldGradient,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusButton,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: _isSaving
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text(
                                        'Simpan Biodata Guru',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ).animateStaggered(1),
                    const SizedBox(height: AppSpacing.s16),
                    ChangePasswordCard(state: widget.state).animateStaggered(2),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
