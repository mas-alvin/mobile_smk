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

/// Halaman Detail & Edit Biodata Siswa Lengkap (selaras form website smk-pro)
/// tersinkron penuh ke `POST /api/mobile/v1/profile` dan `PUT /api/mobile/v1/profile/password`.
class WaliBiodataScreen extends StatefulWidget {
  const WaliBiodataScreen({
    super.key,
    required this.state,
    this.heroTag = 'profile-photo-avatar',
  });

  final AppState state;
  final String heroTag;

  @override
  State<WaliBiodataScreen> createState() => _WaliBiodataScreenState();
}

class _WaliBiodataScreenState extends State<WaliBiodataScreen> {
  final GlobalKey<FormState> _biodataKey = GlobalKey<FormState>();

  late final TextEditingController _fullNameCtrl;
  late final TextEditingController _birthPlaceCtrl;
  late final TextEditingController _birthDateCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _guardianNameCtrl;
  late final TextEditingController _guardianRelationCtrl;
  late final TextEditingController _guardianJobCtrl;
  late final TextEditingController _guardianPhoneCtrl;

  late String _gender;
  late String _religion;
  String? _photoBase64;
  bool _isSaving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    final s = widget.state.activeStudent;
    _fullNameCtrl = TextEditingController(text: s.name == '-' ? '' : s.name);
    _birthPlaceCtrl = TextEditingController(text: s.birthPlace);
    _birthDateCtrl = TextEditingController(text: s.birthDate);
    _phoneCtrl = TextEditingController(text: s.phone);
    _addressCtrl = TextEditingController(text: s.address);
    _guardianNameCtrl = TextEditingController(text: s.guardianName);
    _guardianRelationCtrl = TextEditingController(
      text: s.guardianRelation.isEmpty ? 'Ayah Kandung' : s.guardianRelation,
    );
    _guardianJobCtrl = TextEditingController(text: s.guardianJob);
    _guardianPhoneCtrl = TextEditingController(text: s.guardianPhone);
    _gender = (s.gender.toUpperCase() == 'P') ? 'P' : 'L';
    _religion = s.religion.isEmpty ? 'Islam' : s.religion;
  }

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _birthPlaceCtrl.dispose();
    _birthDateCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _guardianNameCtrl.dispose();
    _guardianRelationCtrl.dispose();
    _guardianJobCtrl.dispose();
    _guardianPhoneCtrl.dispose();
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

    if (!(_biodataKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSaving = true);
    final payload = <String, dynamic>{
      'full_name': _fullNameCtrl.text.trim(),
      'gender': _gender,
      'birth_place': _birthPlaceCtrl.text.trim(),
      'birth_date': _birthDateCtrl.text.trim(),
      'religion': _religion,
      'phone': _phoneCtrl.text.trim(),
      'address': _addressCtrl.text.trim(),
      'guardian_name': _guardianNameCtrl.text.trim(),
      'guardian_relation': _guardianRelationCtrl.text.trim(),
      'guardian_job': _guardianJobCtrl.text.trim(),
      'guardian_phone': _guardianPhoneCtrl.text.trim(),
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
      title: 'Biodata Disimpan',
      subtitle: 'Perubahan data siswa & foto profil berhasil disinkronkan.',
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final s = widget.state.activeStudent;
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
                            'Detail & Edit Biodata Siswa',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Sinkronisasi Data Pokok SMK Al-Mujtama\'',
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
                    // Kartu Foto 3x4 (Hero smooth transition) + Ganti Foto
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
                                  photoAsset: s.photoAsset,
                                  photoUrl: _photoBase64 ?? s.photoUrl,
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
                                  s.name,
                                  style: AppTypography.h2.copyWith(
                                    color: titleColor,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'NISN ${s.nisn} • ${s.rombel}',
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
                                      label: s.jurusanCode,
                                      textColor: AppColors.brandDarkPine,
                                      backgroundColor:
                                          AppColors.brandAccentYellow,
                                      isMono: true,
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

                    // Form Biodata Siswa
                    GlassContainer(
                      padding: const EdgeInsets.all(AppSpacing.s20),
                      borderRadius: 22,
                      fillColor: Colors.white.withValues(alpha: 0.86),
                      child: Form(
                        key: _biodataKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Identitas Pribadi Siswa',
                              style: AppTypography.h2.copyWith(
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s16),
                            TextFormField(
                              controller: _fullNameCtrl,
                              enabled: !_isSaving,
                              decoration: const InputDecoration(
                                labelText: 'Nama Lengkap Siswa',
                                prefixIcon:
                                    Icon(Icons.badge_outlined, size: 18),
                              ),
                              validator: (val) => (val ?? '').trim().length < 2
                                  ? 'Nama lengkap minimal 2 karakter.'
                                  : null,
                            ),
                            const SizedBox(height: AppSpacing.s12),
                            Text(
                              'Jenis Kelamin',
                              style: AppTypography.label.copyWith(
                                color: subColor,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s8),
                            Wrap(
                              spacing: AppSpacing.s8,
                              children: [
                                ChoiceChip(
                                  label: const Text('Laki-laki'),
                                  selected: _gender == 'L',
                                  onSelected: _isSaving
                                      ? null
                                      : (_) => setState(() => _gender = 'L'),
                                ),
                                ChoiceChip(
                                  label: const Text('Perempuan'),
                                  selected: _gender == 'P',
                                  onSelected: _isSaving
                                      ? null
                                      : (_) => setState(() => _gender = 'P'),
                                ),
                              ],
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
                                                DateTime(2009, 1, 1);
                                            final picked = await showDatePicker(
                                              context: context,
                                              initialDate: parsed,
                                              firstDate: DateTime(1990),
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
                            DropdownButtonFormField<String>(
                              initialValue: [
                                'Islam',
                                'Kristen',
                                'Katolik',
                                'Hindu',
                                'Buddha',
                                'Konghucu',
                              ].contains(_religion)
                                  ? _religion
                                  : 'Islam',
                              decoration: const InputDecoration(
                                labelText: 'Agama',
                                prefixIcon:
                                    Icon(Icons.mosque_outlined, size: 18),
                              ),
                              items: const [
                                'Islam',
                                'Kristen',
                                'Katolik',
                                'Hindu',
                                'Buddha',
                                'Konghucu',
                              ]
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                              onChanged: _isSaving
                                  ? null
                                  : (v) {
                                      if (v != null) {
                                        setState(() => _religion = v);
                                      }
                                    },
                            ),
                            const SizedBox(height: AppSpacing.s12),
                            TextFormField(
                              controller: _phoneCtrl,
                              enabled: !_isSaving,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'No. HP / WhatsApp Siswa',
                                prefixIcon: Icon(Icons.phone_outlined, size: 18),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s12),
                            TextFormField(
                              controller: _addressCtrl,
                              enabled: !_isSaving,
                              maxLines: 2,
                              decoration: const InputDecoration(
                                labelText: 'Alamat Lengkap Domisili',
                                prefixIcon:
                                    Icon(Icons.home_outlined, size: 18),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s20),
                            Text(
                              'Data Wali & Orang Tua',
                              style: AppTypography.h2.copyWith(
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s12),
                            TextFormField(
                              controller: _guardianNameCtrl,
                              enabled: !_isSaving,
                              decoration: const InputDecoration(
                                labelText: 'Nama Orang Tua / Wali',
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _guardianRelationCtrl,
                                    enabled: !_isSaving,
                                    decoration: const InputDecoration(
                                      labelText: 'Hubungan Wali',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.s8),
                                Expanded(
                                  child: TextFormField(
                                    controller: _guardianJobCtrl,
                                    enabled: !_isSaving,
                                    decoration: const InputDecoration(
                                      labelText: 'Pekerjaan Wali',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.s12),
                            TextFormField(
                              controller: _guardianPhoneCtrl,
                              enabled: !_isSaving,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'No. HP / WhatsApp Wali',
                                prefixIcon: Icon(
                                  Icons.contact_phone_outlined,
                                  size: 18,
                                ),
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
                                        'Simpan Perubahan Biodata',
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
