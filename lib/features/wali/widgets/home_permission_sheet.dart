import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/state_views.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Modal bottom sheet Pengajuan Izin / Sakit Online yang responsif, anti-overflow,
/// bervalidasi Form, mendukung ImagePicker nyata, serta animasi Lottie sukses.
void showAjukanIzinSheet(BuildContext context, AppState state) {
  final availableTypes = state.permissionTypes.isNotEmpty
      ? state.permissionTypes
      : const [
          PermissionTypeOption(id: 0, code: 'SAKIT', name: 'Izin Sakit'),
          PermissionTypeOption(id: 0, code: 'IZIN', name: 'Keperluan Keluarga'),
        ];

  String selectedType = availableTypes.first.name;
  int? selectedTypeId =
      availableTypes.first.id > 0 ? availableTypes.first.id : null;
  String selectedFile = '';
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now();
  bool isSubmitting = false;
  String? submitError;
  final formKey = GlobalKey<FormState>();
  final reasonController = TextEditingController();
  final picker = ImagePicker();

  String formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    constraints: const BoxConstraints(minWidth: double.infinity),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModalState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final sheetBg = isDark
              ? AppColors.surfaceDark.withValues(alpha: 0.98)
              : Colors.white.withValues(alpha: 0.98);
          final titleColor =
              isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
          final subColor =
              isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
          final boxBg =
              isDark ? AppColors.surfaceElevatedDark : AppColors.surfaceSubtle;
          final boxBorder =
              isDark ? AppColors.hairlineDark : AppColors.hairline;

          final formattedRange = startDate.isAtSameMomentAs(endDate)
              ? formatDate(startDate)
              : '${formatDate(startDate)} - ${formatDate(endDate)}';

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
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
                      key: formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Container(
                              width: 40,
                              height: 4,
                              margin: const EdgeInsets.only(
                                bottom: AppSpacing.s12,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.hairlineDark
                                    : AppColors.neutral200,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Ajukan Izin / Sakit',
                                  style: AppTypography.h2.copyWith(
                                    color: titleColor,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Tutup',
                                onPressed:
                                    isSubmitting ? null : () => Navigator.pop(ctx),
                                icon: Icon(
                                  Icons.close_rounded,
                                  color: titleColor,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'Siswa: ${state.activeStudent.name} (${state.activeStudent.rombel} • NISN ${state.activeStudent.nisn})',
                            style: AppTypography.caption.copyWith(
                              color: subColor,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          Text(
                            'Jenis Perizinan',
                            style: AppTypography.label.copyWith(
                              color: titleColor,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s8),
                          Wrap(
                            spacing: AppSpacing.s8,
                            runSpacing: AppSpacing.s8,
                            children: [
                              for (final opt in availableTypes)
                                ChoiceChip(
                                  label: Text(opt.name),
                                  selected: selectedType == opt.name,
                                  selectedColor: isDark
                                      ? AppColors.brandPrimary
                                      : AppColors.brandSoft,
                                  shape: const StadiumBorder(),
                                  onSelected: isSubmitting
                                      ? null
                                      : (_) => setModalState(() {
                                            selectedType = opt.name;
                                            selectedTypeId =
                                                opt.id > 0 ? opt.id : null;
                                          }),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          Text(
                            'Rentang Tanggal Izin',
                            style: AppTypography.label.copyWith(
                              color: titleColor,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s8),
                          Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  onTap: isSubmitting
                                      ? null
                                      : () async {
                                          final picked = await showDatePicker(
                                            context: ctx,
                                            initialDate: startDate,
                                            firstDate: DateTime(2025, 1, 1),
                                            lastDate: DateTime(2028, 12, 31),
                                          );
                                          if (picked != null) {
                                            setModalState(() {
                                              startDate = picked;
                                              if (endDate.isBefore(picked)) {
                                                endDate = picked;
                                              }
                                            });
                                          }
                                        },
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusButton,
                                  ),
                                  child: Container(
                                    padding:
                                        const EdgeInsets.all(AppSpacing.s12),
                                    decoration: BoxDecoration(
                                      color: boxBg,
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.radiusButton,
                                      ),
                                      border: Border.all(color: boxBorder),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Mulai',
                                          style: AppTypography.minLabel
                                              .copyWith(color: subColor),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          formatDate(startDate),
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
                                  onTap: isSubmitting
                                      ? null
                                      : () async {
                                          final picked = await showDatePicker(
                                            context: ctx,
                                            initialDate:
                                                endDate.isBefore(startDate)
                                                    ? startDate
                                                    : endDate,
                                            firstDate: startDate,
                                            lastDate: DateTime(2028, 12, 31),
                                          );
                                          if (picked != null) {
                                            setModalState(
                                              () => endDate = picked,
                                            );
                                          }
                                        },
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusButton,
                                  ),
                                  child: Container(
                                    padding:
                                        const EdgeInsets.all(AppSpacing.s12),
                                    decoration: BoxDecoration(
                                      color: boxBg,
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.radiusButton,
                                      ),
                                      border: Border.all(color: boxBorder),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Sampai',
                                          style: AppTypography.minLabel
                                              .copyWith(color: subColor),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          formatDate(endDate),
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
                          Text(
                            'Keterangan / Alasan',
                            style: AppTypography.label.copyWith(
                              color: titleColor,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s8),
                          TextFormField(
                            controller: reasonController,
                            enabled: !isSubmitting,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              hintText:
                                  'Tuliskan kondisi sakit atau keperluan izin siswa...',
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
                            style: AppTypography.label.copyWith(
                              color: titleColor,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s8),
                          InkWell(
                            onTap: isSubmitting
                                ? null
                                : () async {
                                    final picked = await picker.pickImage(
                                      source: ImageSource.gallery,
                                      imageQuality: 80,
                                    );
                                    if (picked != null) {
                                      setModalState(() {
                                        selectedFile = picked.name;
                                      });
                                    }
                                  },
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusButton,
                            ),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(AppSpacing.s12),
                              decoration: BoxDecoration(
                                color: boxBg,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusButton,
                                ),
                                border: Border.all(color: boxBorder),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.cloud_upload_outlined,
                                    color: isDark
                                        ? AppColors.brandAccentYellow
                                        : AppColors.brandPrimary,
                                  ),
                                  const SizedBox(width: AppSpacing.s12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          selectedFile.isEmpty
                                              ? 'Belum ada lampiran dipilih'
                                              : selectedFile,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.mono.copyWith(
                                            color: titleColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          'Ketuk untuk memilih foto surat dari galeri',
                                          style: AppTypography.caption.copyWith(
                                            color: subColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (submitError != null) ...[
                            const SizedBox(height: AppSpacing.s12),
                            Text(
                              submitError!,
                              style: AppTypography.caption.copyWith(
                                color: isDark
                                    ? const Color(0xFFFCA5A5)
                                    : AppColors.danger,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.s20),
                          TactilePress(
                            enabled: !isSubmitting,
                            borderRadius: AppSpacing.radiusButton,
                            onTap: isSubmitting
                                ? null
                                : () async {
                                    if (!(formKey.currentState?.validate() ??
                                        false)) {
                                      return;
                                    }
                                    setModalState(() {
                                      isSubmitting = true;
                                      submitError = null;
                                    });
                                    final ok = await state.submitPermission(
                                      type: selectedType,
                                      dateRange: formattedRange,
                                      reason: reasonController.text.trim(),
                                      attachmentName: selectedFile,
                                      startDate: startDate,
                                      endDate: endDate,
                                      permissionTypeId: selectedTypeId,
                                    );
                                    if (!ctx.mounted) return;
                                    if (ok) {
                                      Navigator.pop(ctx);
                                      if (context.mounted) {
                                        await showSuccessLottieDialog(
                                          context,
                                          title: 'Pengajuan Izin Terkirim',
                                          subtitle:
                                              'Izin siswa diteruskan ke Wali Kelas dan BK untuk verifikasi.',
                                        );
                                      }
                                    } else {
                                      setModalState(() {
                                        isSubmitting = false;
                                        submitError = state.lastSyncError ??
                                            'Gagal mengirim pengajuan izin.';
                                      });
                                    }
                                  },
                            child: Container(
                              width: double.infinity,
                              height: AppSpacing.minTouchTarget,
                              decoration: BoxDecoration(
                                gradient: AppColors.headerEmeraldGradient,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusButton,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: isSubmitting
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
        },
      );
    },
  ).whenComplete(reasonController.dispose);
}
