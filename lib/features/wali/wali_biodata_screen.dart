import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/state/app_state.dart';

class WaliBiodataScreen extends StatefulWidget {
  const WaliBiodataScreen({super.key, required this.state});

  final AppState state;

  @override
  State<WaliBiodataScreen> createState() => _WaliBiodataScreenState();
}

class _WaliBiodataScreenState extends State<WaliBiodataScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _nisnCtrl;
  late final TextEditingController _birthPlaceCtrl;
  late final TextEditingController _birthDateCtrl;
  late final TextEditingController _religionCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _guardianNameCtrl;
  late final TextEditingController _guardianRelationCtrl;
  late final TextEditingController _guardianJobCtrl;
  late final TextEditingController _guardianPhoneCtrl;
  String _gender = 'L';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final s = widget.state.activeStudent;
    final parts = s.birthPlaceDate.split(',');
    _nameCtrl = TextEditingController(text: s.name);
    _nisnCtrl = TextEditingController(text: s.nisn);
    _birthPlaceCtrl = TextEditingController(
      text: parts.isNotEmpty ? parts.first.trim() : '',
    );
    _birthDateCtrl = TextEditingController(
      text: parts.length > 1 ? parts.sublist(1).join(',').trim() : '',
    );
    _religionCtrl = TextEditingController(text: 'Islam');
    _phoneCtrl = TextEditingController();
    _addressCtrl = TextEditingController(text: s.institutionAddress);
    _guardianNameCtrl = TextEditingController();
    _guardianRelationCtrl = TextEditingController(text: 'Ayah Kandung');
    _guardianJobCtrl = TextEditingController();
    _guardianPhoneCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _nisnCtrl.dispose();
    _birthPlaceCtrl.dispose();
    _birthDateCtrl.dispose();
    _religionCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _guardianNameCtrl.dispose();
    _guardianRelationCtrl.dispose();
    _guardianJobCtrl.dispose();
    _guardianPhoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Perubahan biodata disimpan dan disinkronkan.'),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state.activeStudent;
    return Scaffold(
      backgroundColor: AppColors.canvasMobile,
      appBar: AppBar(
        title: const Text('Detail & Edit Biodata'),
        backgroundColor: AppColors.brandPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.s16),
        children: [
          GlassContainer(
            padding: const EdgeInsets.all(AppSpacing.s16),
            borderRadius: 18,
            fillColor: Colors.white.withValues(alpha: 0.88),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('1. Data Diri Siswa', style: AppTypography.h2),
                const SizedBox(height: AppSpacing.s12),
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                ),
                const SizedBox(height: AppSpacing.s12),
                TextField(
                  controller: _nisnCtrl,
                  readOnly: true,
                  decoration: const InputDecoration(labelText: 'NISN'),
                ),
                const SizedBox(height: AppSpacing.s12),
                DropdownButtonFormField<String>(
                  value: _gender,
                  decoration: const InputDecoration(labelText: 'Jenis Kelamin'),
                  items: const [
                    DropdownMenuItem(value: 'L', child: Text('Laki-laki')),
                    DropdownMenuItem(value: 'P', child: Text('Perempuan')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _gender = v);
                  },
                ),
                const SizedBox(height: AppSpacing.s12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _birthPlaceCtrl,
                        decoration: const InputDecoration(labelText: 'Tempat Lahir'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: TextField(
                        controller: _birthDateCtrl,
                        decoration: const InputDecoration(labelText: 'Tanggal Lahir'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s12),
                TextField(
                  controller: _religionCtrl,
                  decoration: const InputDecoration(labelText: 'Agama'),
                ),
                const SizedBox(height: AppSpacing.s12),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'No. HP / WhatsApp'),
                ),
                const SizedBox(height: AppSpacing.s12),
                TextField(
                  controller: _addressCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Alamat Lengkap'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          GlassContainer(
            padding: const EdgeInsets.all(AppSpacing.s16),
            borderRadius: 18,
            fillColor: Colors.white.withValues(alpha: 0.88),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('2. Data Akademik & Sekolah', style: AppTypography.h2),
                const SizedBox(height: AppSpacing.s12),
                _ReadOnlyRow(label: 'Unit Penempatan', value: 'Unit SMK ${s.unitLabel}'),
                _ReadOnlyRow(label: 'Rombel / Kelas', value: s.rombel),
                _ReadOnlyRow(label: 'Jurusan', value: '${s.jurusan} (${s.jurusanCode})'),
                _ReadOnlyRow(label: 'Tahun Ajaran', value: '${s.academicYear} • ${s.semester}'),
                _ReadOnlyRow(label: 'Wali Kelas', value: s.homeroomTeacher),
                _ReadOnlyRow(label: 'Konselor BK', value: s.bkCounselor),
                _ReadOnlyRow(label: 'UID Kartu RFID', value: s.rfidUid),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          GlassContainer(
            padding: const EdgeInsets.all(AppSpacing.s16),
            borderRadius: 18,
            fillColor: Colors.white.withValues(alpha: 0.88),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('3. Data Orang Tua / Wali', style: AppTypography.h2),
                const SizedBox(height: AppSpacing.s12),
                TextField(
                  controller: _guardianNameCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Wali / Orang Tua'),
                ),
                const SizedBox(height: AppSpacing.s12),
                TextField(
                  controller: _guardianRelationCtrl,
                  decoration: const InputDecoration(labelText: 'Hubungan Wali'),
                ),
                const SizedBox(height: AppSpacing.s12),
                TextField(
                  controller: _guardianJobCtrl,
                  decoration: const InputDecoration(labelText: 'Pekerjaan Wali'),
                ),
                const SizedBox(height: AppSpacing.s12),
                TextField(
                  controller: _guardianPhoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'No. HP Wali'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s20),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Menyimpan...' : 'Simpan Perubahan Biodata'),
            ),
          ),
          const SizedBox(height: AppSpacing.s24),
        ],
      ),
    );
  }
}

class _ReadOnlyRow extends StatelessWidget {
  const _ReadOnlyRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: AppTypography.caption),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
