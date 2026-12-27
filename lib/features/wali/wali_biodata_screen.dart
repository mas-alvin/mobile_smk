import 'dart:convert';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/change_password_card.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/profile_ui_kit.dart';
import 'package:mobile_smk/core/widgets/standard_form_fields.dart';
import 'package:mobile_smk/core/widgets/state_views.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Halaman Edit Profil Siswa dengan tata letak modern (top bar minimal, sampul sekolah,
/// foto bulat tumpang-tindih + pensil edit, input lembut 1 kolom per baris, & tombol simpan kapsul).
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
  static const List<String> _religionOptions = [
    'Islam',
    'Kristen',
    'Katolik',
    'Hindu',
    'Buddha',
    'Konghucu',
  ];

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
  bool _isSyncing = false;
  bool _isSaving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    final s = widget.state.activeStudent;
    _fullNameCtrl = TextEditingController(text: s.name == '-' ? '' : s.name);
    _birthPlaceCtrl = TextEditingController(text: s.birthPlace);
    _birthDateCtrl = TextEditingController(text: _cleanIsoDate(s.birthDate));
    _phoneCtrl = TextEditingController(text: s.phone);
    _addressCtrl = TextEditingController(text: s.address);
    _guardianNameCtrl = TextEditingController(text: s.guardianName);
    _guardianRelationCtrl = TextEditingController(
      text: s.guardianRelation.isEmpty ? 'Ayah Kandung' : s.guardianRelation,
    );
    _guardianJobCtrl = TextEditingController(text: s.guardianJob);
    _guardianPhoneCtrl = TextEditingController(text: s.guardianPhone);
    _gender = _normalizeGender(s.gender);
    _religion = _matchReligion(s.religion);
    _syncFromBackend();
  }

  String _normalizeGender(Object? raw) {
    final clean = (raw ?? '').toString().trim().toUpperCase();
    if (clean == 'P' ||
        clean == 'FEMALE' ||
        clean == 'PEREMPUAN' ||
        clean == 'WANITA' ||
        clean == 'PUTRI') {
      return 'P';
    }
    return 'L';
  }

  String _matchReligion(Object? raw) {
    final clean = (raw ?? '').toString().trim().toLowerCase();
    for (final opt in _religionOptions) {
      if (opt.toLowerCase() == clean) return opt;
    }
    if (clean == 'protestan') return 'Kristen';
    if (clean == 'budha') return 'Buddha';
    return 'Islam';
  }

  String _cleanIsoDate(Object? raw) {
    final s = (raw ?? '').toString().trim();
    if (s.isEmpty || s == '-') return '';
    if (s.contains('T')) return s.split('T').first;
    if (s.contains(' ')) return s.split(' ').first;
    return s;
  }

  Future<void> _syncFromBackend() async {
    setState(() => _isSyncing = true);
    final profile = await widget.state.fetchDetailedProfile();
    if (!mounted) return;
    if (profile != null) {
      final fullName = (profile['full_name'] ?? '').toString().trim();
      final guardianRelation =
          (profile['guardian_relation'] ?? '').toString().trim();
      setState(() {
        if (fullName.isNotEmpty && fullName != '-') {
          _fullNameCtrl.text = fullName;
        }
        _gender = _normalizeGender(profile['gender']);
        _birthPlaceCtrl.text = (profile['birth_place'] ?? '').toString().trim();
        _birthDateCtrl.text = _cleanIsoDate(profile['birth_date']);
        _religion = _matchReligion(profile['religion']);
        _phoneCtrl.text = (profile['phone'] ?? '').toString().trim();
        _addressCtrl.text = (profile['address'] ?? '').toString().trim();
        _guardianNameCtrl.text =
            (profile['guardian_name'] ?? '').toString().trim();
        _guardianRelationCtrl.text =
            guardianRelation.isNotEmpty ? guardianRelation : 'Ayah Kandung';
        _guardianJobCtrl.text =
            (profile['guardian_job'] ?? '').toString().trim();
        _guardianPhoneCtrl.text =
            (profile['guardian_phone'] ?? '').toString().trim();
      });
    }
    if (mounted) {
      setState(() => _isSyncing = false);
    }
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

  Future<void> _pickBirthDate() async {
    final parsed =
        DateTime.tryParse(_birthDateCtrl.text) ?? DateTime(2009, 1, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: parsed,
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      final m = picked.month.toString().padLeft(2, '0');
      final d = picked.day.toString().padLeft(2, '0');
      _birthDateCtrl.text = '${picked.year}-$m-$d';
    }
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
      title: 'Profil Disimpan',
      subtitle: 'Perubahan biodata siswa & foto profil berhasil disinkronkan.',
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final s = widget.state.activeStudent;

    return Scaffold(
      backgroundColor: isDark ? AppColors.canvasDark : AppColors.canvasMobile,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            const ProfileMinimalAppBar(title: 'Edit Profil'),
            if (_isSyncing)
              const LinearProgressIndicator(
                minHeight: 2.5,
                color: AppColors.brandPrimary,
                backgroundColor: AppColors.brandSoft,
              ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.brandPrimary,
                onRefresh: _syncFromBackend,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: AppSpacing.s32),
                  children: [
                    ProfileCoverAvatarHeader(
                      heroTag: widget.heroTag,
                      displayName: s.name,
                      photoAsset: s.photoAsset,
                      photoUrl: _photoBase64 ?? s.photoUrl,
                      isFullBleed: false,
                      showBackOnCover: false,
                      onTapEditPhoto: _isSaving ? null : _pickPhoto,
                    ).animateStaggered(0),
                    const SizedBox(height: AppSpacing.s4),
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
                      child: Text(
                        'NISN ${s.nisn} • ${s.rombel}',
                        textAlign: TextAlign.center,
                        style: AppTypography.caption.copyWith(
                          color: isDark
                              ? AppColors.textDarkSecondary
                              : AppColors.neutral500,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s20),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s16,
                      ),
                      child: Form(
                        key: _biodataKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            StandardFormSectionCard(
                              title: 'Identitas Pribadi Siswa',
                              subtitle:
                                  'Setiap kolom tersusun rapi satu baris ke bawah sesuai database.',
                              icon: Icons.badge_outlined,
                              children: [
                                StandardTextFieldBlock(
                                  label: 'Nama Lengkap Siswa',
                                  controller: _fullNameCtrl,
                                  hintText: 'Masukkan nama lengkap siswa',
                                  prefixIcon: Icons.person_outline_rounded,
                                  enabled: !_isSaving,
                                  requiredField: true,
                                  validator: (val) =>
                                      (val ?? '').trim().length < 2
                                          ? 'Nama lengkap minimal 2 karakter.'
                                          : null,
                                ),
                                StandardGenderSelector(
                                  value: _gender,
                                  enabled: !_isSaving,
                                  onChanged: (val) =>
                                      setState(() => _gender = val),
                                ),
                                StandardTextFieldBlock(
                                  label: 'Tempat Lahir',
                                  controller: _birthPlaceCtrl,
                                  hintText: 'Contoh: Pamekasan',
                                  prefixIcon: Icons.location_city_outlined,
                                  enabled: !_isSaving,
                                ),
                                StandardTextFieldBlock(
                                  label: 'Tanggal Lahir (YYYY-MM-DD)',
                                  controller: _birthDateCtrl,
                                  hintText: 'Pilih tanggal lahir',
                                  prefixIcon: Icons.cake_outlined,
                                  suffixIcon: Icons.calendar_today_outlined,
                                  enabled: !_isSaving,
                                  readOnly: true,
                                  onTap: _isSaving ? null : _pickBirthDate,
                                ),
                                StandardDropdownBlock<String>(
                                  key: ValueKey<String>('religion-$_religion'),
                                  label: 'Agama',
                                  value: _religion,
                                  prefixIcon: Icons.mosque_outlined,
                                  enabled: !_isSaving,
                                  items: _religionOptions
                                      .map(
                                        (e) => DropdownMenuItem(
                                          value: e,
                                          child: Text(e),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => _religion = v);
                                    }
                                  },
                                ),
                                StandardTextFieldBlock(
                                  label: 'No. HP / WhatsApp Siswa',
                                  controller: _phoneCtrl,
                                  hintText: '08xxxxxxxxxx',
                                  prefixIcon: Icons.phone_outlined,
                                  keyboardType: TextInputType.phone,
                                  enabled: !_isSaving,
                                ),
                                StandardTextFieldBlock(
                                  label: 'Alamat Lengkap Domisili',
                                  controller: _addressCtrl,
                                  hintText:
                                      'Masukkan alamat lengkap beserta Dusun/RT/RW',
                                  prefixIcon: Icons.home_outlined,
                                  maxLines: 3,
                                  enabled: !_isSaving,
                                ),
                              ],
                            ).animateStaggered(1),
                            const SizedBox(height: AppSpacing.s16),
                            StandardFormSectionCard(
                              title: 'Data Orang Tua / Wali',
                              subtitle:
                                  'Kontak darurat dan identitas wali yang terdaftar.',
                              icon: Icons.family_restroom_outlined,
                              children: [
                                StandardTextFieldBlock(
                                  label: 'Nama Orang Tua / Wali',
                                  controller: _guardianNameCtrl,
                                  hintText: 'Masukkan nama lengkap orang tua/wali',
                                  prefixIcon: Icons.person_outline_rounded,
                                  enabled: !_isSaving,
                                ),
                                StandardTextFieldBlock(
                                  label: 'Hubungan Wali',
                                  controller: _guardianRelationCtrl,
                                  hintText: 'Contoh: Ayah Kandung / Ibu / Wali',
                                  prefixIcon: Icons.group_outlined,
                                  enabled: !_isSaving,
                                ),
                                StandardTextFieldBlock(
                                  label: 'Pekerjaan Wali',
                                  controller: _guardianJobCtrl,
                                  hintText: 'Contoh: Wiraswasta / Petani / Guru',
                                  prefixIcon: Icons.work_outline_rounded,
                                  enabled: !_isSaving,
                                ),
                                StandardTextFieldBlock(
                                  label: 'No. HP / WhatsApp Wali',
                                  controller: _guardianPhoneCtrl,
                                  hintText: '08xxxxxxxxxx',
                                  prefixIcon: Icons.contact_phone_outlined,
                                  keyboardType: TextInputType.phone,
                                  enabled: !_isSaving,
                                ),
                              ],
                            ).animateStaggered(2),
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
                              borderRadius: 999,
                              child: Container(
                                height: 48,
                                decoration: BoxDecoration(
                                  color: AppColors.brandPrimary,
                                  borderRadius: BorderRadius.circular(999),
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
                                        'Simpan Perubahan',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14.5,
                                        ),
                                      ),
                              ),
                            ).animateStaggered(3),
                            const SizedBox(height: AppSpacing.s16),
                            StandardFormSectionCard(
                              title: 'Data Akademik & Sistem',
                              subtitle:
                                  'Informasi resmi kelas dan identitas akademik dari database.',
                              icon: Icons.school_outlined,
                              children: [
                                StandardReadOnlyInfoList(
                                  rows: [
                                    (label: 'NISN', value: s.nisn, mono: true),
                                    (label: 'Rombel', value: s.rombel, mono: false),
                                    (
                                      label: 'Kompetensi Keahlian',
                                      value: s.jurusan,
                                      mono: false,
                                    ),
                                    (
                                      label: 'Unit Penempatan',
                                      value: s.unitLabel,
                                      mono: false,
                                    ),
                                    (
                                      label: 'UID Kartu RFID',
                                      value: s.rfidUid,
                                      mono: true,
                                    ),
                                    (
                                      label: 'Akun SSO',
                                      value: s.ssoAccount,
                                      mono: false,
                                    ),
                                  ],
                                ),
                              ],
                            ).animateStaggered(4),
                            const SizedBox(height: AppSpacing.s16),
                            ChangePasswordCard(state: widget.state)
                                .animateStaggered(5),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
