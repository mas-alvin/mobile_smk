import 'dart:convert';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/standard_form_fields.dart';
import 'package:mobile_smk/core/widgets/state_views.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Modal bottom sheet Pengajuan Izin / Sakit Online yang responsif, anti-overflow,
/// lifecycle controller aman (disposed di StatefulWidget.dispose), mendukung ImagePicker nyata
/// (beserta upload base64 & preview thumbnail), serta animasi Lottie sukses.
Future<void> showAjukanIzinSheet(BuildContext context, AppState state) async {
  final submitted = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    constraints: const BoxConstraints(minWidth: double.infinity),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => _AjukanIzinFormSheet(state: state),
  );

  if (submitted == true && context.mounted) {
    await showSuccessLottieDialog(
      context,
      title: 'Pengajuan Izin Terkirim',
      subtitle: 'Izin siswa diteruskan ke Wali Kelas dan BK untuk verifikasi.',
    );
  }
}

class _AjukanIzinFormSheet extends StatefulWidget {
  const _AjukanIzinFormSheet({required this.state});

  final AppState state;

  @override
  State<_AjukanIzinFormSheet> createState() => _AjukanIzinFormSheetState();
}

class _AjukanIzinFormSheetState extends State<_AjukanIzinFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  final _picker = ImagePicker();

  late List<PermissionTypeOption> _availableTypes;
  late String _selectedType;
  int? _selectedTypeId;

  String _selectedFile = '';
  String? _selectedBase64;
  Uint8List? _previewBytes;

  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now();
  bool _isSubmitting = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _availableTypes = widget.state.permissionTypes.isNotEmpty
        ? widget.state.permissionTypes
        : const [
            PermissionTypeOption(id: 0, code: 'SAKIT', name: 'Izin Sakit'),
            PermissionTypeOption(id: 0, code: 'IZIN', name: 'Keperluan Keluarga'),
          ];
    _selectedType = _availableTypes.first.name;
    _selectedTypeId = _availableTypes.first.id > 0 ? _availableTypes.first.id : null;
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _pickAttachment() async {
    if (_isSubmitting) return;
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 78,
        maxWidth: 1600,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      final lower = picked.name.toLowerCase();
      final mime = lower.endsWith('.png')
          ? 'image/png'
          : (lower.endsWith('.webp') ? 'image/webp' : 'image/jpeg');
      if (!mounted) return;
      setState(() {
        _selectedFile = picked.name;
        _previewBytes = bytes;
        _selectedBase64 = 'data:$mime;base64,${base64Encode(bytes)}';
        _submitError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitError = 'Gagal membaca file gambar lampiran dari galeri.';
      });
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    final formattedRange = _startDate.isAtSameMomentAs(_endDate)
        ? _formatDate(_startDate)
        : '${_formatDate(_startDate)} - ${_formatDate(_endDate)}';

    final ok = await widget.state.submitPermission(
      type: _selectedType,
      dateRange: formattedRange,
      reason: _reasonController.text.trim(),
      attachmentName: _selectedFile,
      attachmentBase64: _selectedBase64,
      startDate: _startDate,
      endDate: _endDate,
      permissionTypeId: _selectedTypeId,
    );

    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _isSubmitting = false;
        _submitError = widget.state.lastSyncError ?? 'Gagal mengirim pengajuan izin.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark
        ? AppColors.surfaceDark.withValues(alpha: 0.98)
        : Colors.white.withValues(alpha: 0.98);
    final titleColor = isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor = isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final boxBg = isDark ? AppColors.surfaceElevatedDark : AppColors.surfaceSubtle;
    final boxBorder = isDark ? AppColors.hairlineDark : AppColors.neutral200;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: Container(
          width: double.infinity,
          color: sheetBg,
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s20,
                AppSpacing.s12,
                AppSpacing.s20,
                AppSpacing.s24,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: AppSpacing.s12),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.hairlineDark : AppColors.neutral200,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Ajukan Izin / Sakit',
                            style: AppTypography.h2.copyWith(color: titleColor),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Tutup',
                          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(false),
                          icon: Icon(Icons.close_rounded, color: titleColor),
                        ),
                      ],
                    ),
                    Text(
                      'Siswa: ${widget.state.activeStudent.name} (${widget.state.activeStudent.rombel} • NISN ${widget.state.activeStudent.nisn})',
                      style: AppTypography.caption.copyWith(color: subColor),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    Text(
                      'Jenis Perizinan',
                      style: AppTypography.label.copyWith(color: titleColor),
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Wrap(
                      spacing: AppSpacing.s8,
                      runSpacing: AppSpacing.s8,
                      children: [
                        for (final opt in _availableTypes)
                          ChoiceChip(
                            label: Text(opt.name),
                            selected: _selectedType == opt.name,
                            selectedColor: isDark
                                ? AppColors.brandPrimary
                                : AppColors.brandSoft,
                            shape: const StadiumBorder(),
                            onSelected: _isSubmitting
                                ? null
                                : (_) => setState(() {
                                      _selectedType = opt.name;
                                      _selectedTypeId = opt.id > 0 ? opt.id : null;
                                    }),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    Text(
                      'Rentang Tanggal Izin',
                      style: AppTypography.label.copyWith(color: titleColor),
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: _isSubmitting
                                ? null
                                : () async {
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate: _startDate,
                                      firstDate: DateTime(2025, 1, 1),
                                      lastDate: DateTime(2028, 12, 31),
                                    );
                                    if (picked != null && mounted) {
                                      setState(() {
                                        _startDate = picked;
                                        if (_endDate.isBefore(picked)) {
                                          _endDate = picked;
                                        }
                                      });
                                    }
                                  },
                            borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
                            child: Container(
                              padding: const EdgeInsets.all(AppSpacing.s12),
                              decoration: BoxDecoration(
                                color: boxBg,
                                borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
                                border: Border.all(color: boxBorder),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Mulai',
                                    style: AppTypography.minLabel.copyWith(color: subColor),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _formatDate(_startDate),
                                    style: AppTypography.mono.copyWith(
                                      color: titleColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(
                          child: InkWell(
                            onTap: _isSubmitting
                                ? null
                                : () async {
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate: _endDate.isBefore(_startDate)
                                          ? _startDate
                                          : _endDate,
                                      firstDate: _startDate,
                                      lastDate: DateTime(2028, 12, 31),
                                    );
                                    if (picked != null && mounted) {
                                      setState(() => _endDate = picked);
                                    }
                                  },
                            borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
                            child: Container(
                              padding: const EdgeInsets.all(AppSpacing.s12),
                              decoration: BoxDecoration(
                                color: boxBg,
                                borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
                                border: Border.all(color: boxBorder),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Sampai',
                                    style: AppTypography.minLabel.copyWith(color: subColor),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _formatDate(_endDate),
                                    style: AppTypography.mono.copyWith(
                                      color: titleColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    TextFormField(
                      controller: _reasonController,
                      enabled: !_isSubmitting,
                      maxLines: 3,
                      decoration: SmkInputDecoration.outlined(
                        context: context,
                        label: 'Keterangan / Alasan',
                        hint: 'Tuliskan kondisi sakit atau keperluan izin siswa...',
                        prefixIcon: Icons.notes_rounded,
                        requiredField: true,
                      ),
                      validator: (val) {
                        final clean = (val ?? '').trim();
                        if (clean.isEmpty) {
                          return 'Keterangan izin wajib diisi.';
                        }
                        if (clean.length < 5) {
                          return 'Tuliskan keterangan minimal 5 karakter.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    Text(
                      'Lampiran Surat Keterangan (Opsional)',
                      style: AppTypography.label.copyWith(color: titleColor),
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    InkWell(
                      onTap: _isSubmitting ? null : _pickAttachment,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.s12),
                        decoration: BoxDecoration(
                          color: boxBg,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
                          border: Border.all(color: boxBorder),
                        ),
                        child: Row(
                          children: [
                            if (_previewBytes != null)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.memory(
                                  _previewBytes!,
                                  width: 44,
                                  height: 44,
                                  fit: BoxFit.cover,
                                ),
                              )
                            else
                              Icon(
                                Icons.cloud_upload_outlined,
                                color: isDark
                                    ? AppColors.brandAccentYellow
                                    : AppColors.brandPrimary,
                              ),
                            const SizedBox(width: AppSpacing.s12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _selectedFile.isEmpty
                                        ? 'Belum ada lampiran dipilih'
                                        : _selectedFile,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.mono.copyWith(
                                      color: titleColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    'Ketuk untuk memilih foto surat dari galeri',
                                    style: AppTypography.caption.copyWith(color: subColor),
                                  ),
                                ],
                              ),
                            ),
                            if (_selectedFile.isNotEmpty && !_isSubmitting)
                              IconButton(
                                tooltip: 'Hapus Lampiran',
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: subColor,
                                ),
                                onPressed: () => setState(() {
                                  _selectedFile = '';
                                  _selectedBase64 = null;
                                  _previewBytes = null;
                                }),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (_submitError != null) ...[
                      const SizedBox(height: AppSpacing.s12),
                      Text(
                        _submitError!,
                        style: AppTypography.caption.copyWith(
                          color: isDark ? const Color(0xFFFCA5A5) : AppColors.danger,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.s20),
                    TactilePress(
                      enabled: !_isSubmitting,
                      borderRadius: AppSpacing.radiusButton,
                      onTap: _isSubmitting ? null : _submit,
                      child: Container(
                        width: double.infinity,
                        height: AppSpacing.minTouchTarget,
                        decoration: BoxDecoration(
                          gradient: AppColors.headerEmeraldGradient,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
                        ),
                        alignment: Alignment.center,
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Kirim Pengajuan Izin',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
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
