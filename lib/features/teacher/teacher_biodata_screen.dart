import 'dart:convert';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/profile_ui_kit.dart';
import 'package:mobile_smk/core/widgets/standard_form_fields.dart';
import 'package:mobile_smk/core/widgets/state_views.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Halaman Edit Profil Guru dengan top bar minimal, sampul kampus + avatar bulat,
/// input lembut 1 kolom per baris, dan sinkron langsung ke backend.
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

  late String _gender;
  String? _photoBase64;
  bool _isSyncing = false;
  bool _isSaving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    final isOps = widget.state.isOperationsRole;
    final op = widget.state.activeOperationsProfile;
    final t = widget.state.activeTeacher;
    final initName = isOps ? op.name : t.name;
    final initBirthPlace = isOps ? op.birthPlace : t.birthPlace;
    final initBirthDate = isOps ? op.birthDate : t.birthDate;
    final initPhone = isOps ? op.phone : t.phone;
    final initEducation = isOps ? op.education : t.education;
    final initAddress = isOps ? op.address : t.address;
    final initGender = isOps ? op.gender : t.gender;
    _fullNameCtrl =
        TextEditingController(text: initName == '-' ? '' : initName);
    _birthPlaceCtrl = TextEditingController(text: initBirthPlace);
    _birthDateCtrl = TextEditingController(text: _cleanIsoDate(initBirthDate));
    _phoneCtrl = TextEditingController(text: initPhone);
    _educationCtrl = TextEditingController(
      text: initEducation == '-' ? '' : initEducation,
    );
    _addressCtrl = TextEditingController(text: initAddress);
    _gender = _normalizeGender(initGender);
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
      setState(() {
        if (fullName.isNotEmpty && fullName != '-') {
          _fullNameCtrl.text = fullName;
        }
        _gender = _normalizeGender(profile['gender']);
        _birthPlaceCtrl.text = (profile['birth_place'] ?? '').toString().trim();
        _birthDateCtrl.text = _cleanIsoDate(profile['birth_date']);
        _educationCtrl.text = (profile['education'] ?? '').toString().trim();
        _phoneCtrl.text = (profile['phone'] ?? '').toString().trim();
        _addressCtrl.text = (profile['address'] ?? '').toString().trim();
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

  Future<void> _pickBirthDate() async {
    final parsed =
        DateTime.tryParse(_birthDateCtrl.text) ?? DateTime(1990, 1, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: parsed,
      firstDate: DateTime(1955),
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

    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    final payload = <String, dynamic>{
      'full_name': _fullNameCtrl.text.trim(),
      'gender': _gender,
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
      title: widget.state.isOperationsRole
          ? 'Profil Akun Disimpan'
          : 'Profil Guru Disimpan',
      subtitle: 'Biodata & foto profil berhasil disinkronkan ke server.',
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isOps = widget.state.isOperationsRole;
    final op = widget.state.activeOperationsProfile;
    final t = widget.state.activeTeacher;
    final displayName = isOps ? op.name : t.name;
    final displayPhoto = isOps ? op.photoUrl : t.photoUrl;
    final displayNip = isOps ? op.nip : t.nip;
    final displayUnit = isOps ? op.unit : t.unit;
    final subIdentityLabel = isOps && !op.hasPersonRecord
        ? '${op.username.isNotEmpty ? op.username : op.email} • $displayUnit'
        : 'NIP $displayNip • $displayUnit';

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
                      displayName: displayName,
                      photoUrl: _photoBase64 ?? displayPhoto,
                      isFullBleed: false,
                      showBackOnCover: false,
                      onTapEditPhoto: _isSaving ? null : _pickPhoto,
                    ).animateStaggered(0),
                    const SizedBox(height: AppSpacing.s4),
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
                      child: Text(
                        subIdentityLabel,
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
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            StandardFormSectionCard(
                              title: 'Biodata Guru & Tenaga Pendidik',
                              subtitle:
                                  'Setiap kolom tersusun rapi satu baris ke bawah sesuai database.',
                              icon: Icons.badge_outlined,
                              children: [
                                StandardTextFieldBlock(
                                  label: 'Nama Lengkap & Gelar',
                                  controller: _fullNameCtrl,
                                  hintText: 'Masukkan nama lengkap & gelar',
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
                                StandardTextFieldBlock(
                                  label: 'Pendidikan Terakhir',
                                  controller: _educationCtrl,
                                  hintText:
                                      'Contoh: S1 Pendidikan Informatika',
                                  prefixIcon: Icons.school_outlined,
                                  enabled: !_isSaving,
                                ),
                                StandardTextFieldBlock(
                                  label: 'No. HP / WhatsApp',
                                  controller: _phoneCtrl,
                                  hintText: '08xxxxxxxxxx',
                                  prefixIcon: Icons.phone_outlined,
                                  keyboardType: TextInputType.phone,
                                  enabled: !_isSaving,
                                ),
                                StandardTextFieldBlock(
                                  label: 'Alamat Lengkap',
                                  controller: _addressCtrl,
                                  hintText: 'Masukkan alamat lengkap domisili',
                                  prefixIcon: Icons.home_outlined,
                                  maxLines: 3,
                                  enabled: !_isSaving,
                                ),
                              ],
                            ).animateStaggered(1),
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
                            ).animateStaggered(2),
                            const SizedBox(height: AppSpacing.s16),
                            StandardFormSectionCard(
                              title: 'Data Kepegawaian & Sistem',
                              subtitle: isOps
                                  ? 'Informasi peran dan akun dari database.'
                                  : 'Informasi jabatan dan akun guru dari database.',
                              icon: Icons.work_history_outlined,
                              children: [
                                StandardReadOnlyInfoList(
                                  rows: isOps
                                      ? [
                                          (
                                            label: op.hasPersonRecord
                                                ? 'NIP / NIY'
                                                : 'Username',
                                            value: op.hasPersonRecord
                                                ? op.nip
                                                : (op.username.isNotEmpty
                                                    ? op.username
                                                    : '-'),
                                            mono: true,
                                          ),
                                          (
                                            label: 'Peran Portal',
                                            value: op.roleLabel,
                                            mono: false,
                                          ),
                                          (
                                            label: 'Jabatan / Posisi',
                                            value: op.positionTitle,
                                            mono: false,
                                          ),
                                          (
                                            label: 'Unit Kerja',
                                            value: op.workUnit,
                                            mono: false,
                                          ),
                                          (
                                            label: 'Penempatan Kampus',
                                            value: op.campusLocation,
                                            mono: false,
                                          ),
                                          if (op.hasPersonRecord)
                                            (
                                              label: 'UID Kartu RFID',
                                              value: op.rfidUid,
                                              mono: true,
                                            ),
                                          (
                                            label: 'Akun SSO / Email',
                                            value: op.email.isNotEmpty
                                                ? op.email
                                                : (op.username.isNotEmpty
                                                    ? op.username
                                                    : '-'),
                                            mono: false,
                                          ),
                                        ]
                                      : [
                                          (
                                            label: 'NIP / NIY',
                                            value: t.nip,
                                            mono: true,
                                          ),
                                          (
                                            label: 'Jabatan',
                                            value: t.roleTitle,
                                            mono: false,
                                          ),
                                          (
                                            label: 'Mata Pelajaran Utama',
                                            value: t.mainSubject,
                                            mono: false,
                                          ),
                                          (
                                            label: 'Unit Tugas',
                                            value: t.unit,
                                            mono: false,
                                          ),
                                          (
                                            label: 'Status Kepegawaian',
                                            value: t.employmentStatus,
                                            mono: false,
                                          ),
                                          (
                                            label: 'UID Kartu RFID',
                                            value: t.rfidUid,
                                            mono: true,
                                          ),
                                          (
                                            label: 'Akun SSO',
                                            value: t.ssoAccount,
                                            mono: false,
                                          ),
                                        ],
                                ),
                              ],
                            ).animateStaggered(3),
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
