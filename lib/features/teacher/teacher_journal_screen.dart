import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_decorations.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/standard_form_fields.dart';
import 'package:mobile_smk/core/widgets/state_views.dart';
import 'package:mobile_smk/core/widgets/status_badge.dart';
import 'package:mobile_smk/features/teacher/teacher_meeting_detail_screen.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/services/smk_api_service.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Tab Absensi & Jurnal Mapel untuk Guru:
/// menampilkan daftar jadwal pengampu langsung dari backend, pencarian real-time,
/// shortcut Rekap Label Siswa, Kelola Label, dan navigasi ke Pertemuan / Presensi H/I/S/A.
class TeacherJournalScreen extends StatefulWidget {
  const TeacherJournalScreen({super.key, required this.state});

  final AppState state;

  @override
  State<TeacherJournalScreen> createState() => _TeacherJournalScreenState();
}

class _TeacherJournalScreenState extends State<TeacherJournalScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          widget.state.teacherSchedules.isEmpty &&
          !widget.state.loadingTeacherSchedules) {
        widget.state.loadTeacherSchedules();
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openLabelManagerSheet(TeacherScheduleRecord sch) async {
    final token = widget.state.authToken;
    if (token == null) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(minWidth: double.infinity),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _LabelManagerSheetBody(
        apiService: widget.state.apiService,
        token: token,
        schedule: sch,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final accentColor =
        isDark ? AppColors.brandAccentYellow : AppColors.brandPrimary;

    final allSchedules = widget.state.teacherSchedules;
    final filtered = allSchedules.where((s) {
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.trim().toLowerCase();
      return s.subjectName.toLowerCase().contains(q) ||
          s.subjectCode.toLowerCase().contains(q) ||
          s.className.toLowerCase().contains(q) ||
          s.dayName.toLowerCase().contains(q);
    }).toList();

    final isInitialLoading =
        widget.state.loadingTeacherSchedules && allSchedules.isEmpty;
    final hasError =
        widget.state.teacherSchedulesError != null && allSchedules.isEmpty;

    return Column(
      children: [
        SmkRoundedHeader(
          bottomRadius: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Absensi & Jurnal Mapel',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Pilih mapel untuk mengisi pertemuan, H/I/S/A, reset, dan label.',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  TactilePress(
                    onTap: () => Navigator.of(context).push(
                      SmoothPageRoute<void>(
                        builder: (_) =>
                            TeacherLabelRecapScreen(state: widget.state),
                      ),
                    ),
                    borderRadius: 999,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.amtYellowGradient,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.label_important_outline_rounded,
                            size: 16,
                            color: AppColors.brandDarkPine,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Rekap Label',
                            style: TextStyle(
                              color: AppColors.brandDarkPine,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s12),
              TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _searchQuery = v),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Cari mapel, kode, kelas, atau hari...',
                  hintStyle: TextStyle(
                    color: Colors.white.withValues(alpha: 0.65),
                  ),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.14),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.brandAccentYellow,
                    size: 20,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _searchQuery = '');
                          },
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Colors.white70,
                            size: 18,
                          ),
                        )
                      : null,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                    borderSide: BorderSide(
                      color: Colors.white.withValues(alpha: 0.22),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                    borderSide: const BorderSide(
                      color: AppColors.brandAccentYellow,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.brandPrimary,
            onRefresh: widget.state.loadTeacherSchedules,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s16,
                AppSpacing.s16,
                116,
              ),
              children: [
                if (isInitialLoading)
                  const SkeletonListView(itemCount: 4)
                else if (hasError)
                  ErrorStateCard(
                    message: widget.state.teacherSchedulesError!,
                    onRetry: widget.state.loadTeacherSchedules,
                  )
                else if (filtered.isEmpty)
                  EmptyStateCard(
                    title: 'Jadwal Tidak Ditemukan',
                    description: _searchQuery.isEmpty
                        ? 'Belum ada jadwal mata pelajaran tersinkron untuk akun Anda.'
                        : 'Tidak ada jadwal yang cocok dengan pencarian "$_searchQuery".',
                    actionLabel:
                        _searchQuery.isEmpty ? 'Muat Ulang' : 'Reset Pencarian',
                    onActionTap: _searchQuery.isEmpty
                        ? widget.state.loadTeacherSchedules
                        : () {
                            _searchCtrl.clear();
                            setState(() => _searchQuery = '');
                          },
                  )
                else
                  for (var i = 0; i < filtered.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.s16),
                        decoration: AppDecorations.cleanCard(
                          isDark: isDark,
                          radius: AppSpacing.radiusCard,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                StatusBadge(
                                  label:
                                      '${filtered[i].dayName} • ${filtered[i].timeRange}',
                                  textColor: accentColor,
                                  backgroundColor: isDark
                                      ? AppColors.surfaceElevatedDark
                                      : AppColors.brandSoft,
                                ),
                                const Spacer(),
                                StatusBadge(
                                  label:
                                      '${filtered[i].meetingsCount} Pertemuan',
                                  textColor: AppColors.brandDarkPine,
                                  backgroundColor: AppColors.brandAccentYellow,
                                  isMono: true,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.s8),
                            Text(
                              filtered[i].subjectName,
                              style: AppTypography.h2.copyWith(
                                fontSize: 16,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${filtered[i].className} • ${filtered[i].roomName} • ${filtered[i].campusUnit}',
                              style: AppTypography.caption.copyWith(
                                color: subColor,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s12),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () =>
                                        _openLabelManagerSheet(filtered[i]),
                                    icon: const Icon(
                                      Icons.label_outline_rounded,
                                      size: 16,
                                    ),
                                    label: const Text('Kelola Label'),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.s8),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () => Navigator.of(context).push(
                                      SmoothPageRoute<void>(
                                        builder: (_) =>
                                            TeacherSubjectMeetingsScreen(
                                          state: widget.state,
                                          schedule: filtered[i],
                                        ),
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.fact_check_outlined,
                                      size: 16,
                                    ),
                                    label: const Text('Isi Absensi'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ).animateStaggered(i),
                    ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LabelManagerSheetBody extends StatefulWidget {
  const _LabelManagerSheetBody({
    required this.apiService,
    required this.token,
    required this.schedule,
  });

  final SmkApiService apiService;
  final String token;
  final TeacherScheduleRecord schedule;

  @override
  State<_LabelManagerSheetBody> createState() => _LabelManagerSheetBodyState();
}

class _LabelManagerSheetBodyState extends State<_LabelManagerSheetBody> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _labelNameCtrl = TextEditingController();
  String _selectedSeverity = 'warning';
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMsg;
  List<JournalLabelItem> _labels = [];

  @override
  void initState() {
    super.initState();
    _loadLabels();
  }

  @override
  void dispose() {
    _labelNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadLabels() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMsg = null;
    });
    try {
      final matrix = await widget.apiService.fetchTeacherSubjectMatrix(
        token: widget.token,
        code: widget.schedule.subjectCode,
        scheduleId: widget.schedule.id,
      );
      final rawLabels = (matrix['available_labels'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(JournalLabelItem.fromJson)
          .toList();
      if (!mounted) return;
      setState(() {
        _labels = rawLabels;
        _isLoading = false;
      });
    } on SmkApiResponseException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMsg = e.message;
        _isLoading = false;
      });
    } on SmkApiConnectionException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMsg = e.message;
        _isLoading = false;
      });
    }
  }

  Future<void> _addLabel() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSaving = true;
      _errorMsg = null;
    });
    try {
      await widget.apiService.createTeacherLabel(
        token: widget.token,
        scheduleId: widget.schedule.id,
        name: _labelNameCtrl.text.trim(),
        severity: _selectedSeverity,
      );
      if (!mounted) return;
      _labelNameCtrl.clear();
      await _loadLabels();
    } on SmkApiResponseException catch (e) {
      if (mounted) setState(() => _errorMsg = e.message);
    } on SmkApiConnectionException catch (e) {
      if (mounted) setState(() => _errorMsg = e.message);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _deleteLabel(int labelId) async {
    try {
      await widget.apiService.deleteTeacherLabel(
        token: widget.token,
        labelId: labelId,
      );
      if (!mounted) return;
      await _loadLabels();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? AppColors.surfaceDark : Colors.white;
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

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
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: AppSpacing.s12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.hairlineDark
                              : AppColors.neutral200,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    Text(
                      'Label Siswa — ${widget.schedule.subjectName}',
                      style: AppTypography.h2.copyWith(color: titleColor),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.schedule.className} • Label bersifat privat untuk guru & jadwal ini.',
                      style: AppTypography.caption.copyWith(color: subColor),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    TextFormField(
                      controller: _labelNameCtrl,
                      enabled: !_isSaving,
                      decoration: SmkInputDecoration.outlined(
                        context: context,
                        label: 'Nama Label Baru (mis. Aktif / Telat)',
                        prefixIcon: Icons.label_outline_rounded,
                      ),
                      validator: (val) => (val ?? '').trim().length < 2
                          ? 'Nama label minimal 2 karakter.'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    Wrap(
                      spacing: AppSpacing.s8,
                      runSpacing: AppSpacing.s8,
                      children: const [
                        ('warning', 'Peringatan'),
                        ('danger', 'Prioritas'),
                        ('info', 'Catatan'),
                        ('success', 'Apresiasi'),
                        ('neutral', 'Netral'),
                      ].map((pair) {
                        final selected = _selectedSeverity == pair.$1;
                        return ChoiceChip(
                          label: Text(pair.$2),
                          selected: selected,
                          onSelected: _isSaving
                              ? null
                              : (_) => setState(
                                    () => _selectedSeverity = pair.$1,
                                  ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    TactilePress(
                      enabled: !_isSaving,
                      onTap: _isSaving ? null : _addLabel,
                      borderRadius: AppSpacing.radiusButton,
                      child: Container(
                        height: AppSpacing.minTouchTarget,
                        decoration: BoxDecoration(
                          gradient: AppColors.headerEmeraldGradient,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusButton,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.add_rounded,
                              size: 18,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _isSaving ? 'Menyimpan...' : 'Tambah Label',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_errorMsg != null) ...[
                      const SizedBox(height: AppSpacing.s8),
                      Text(
                        _errorMsg!,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.danger,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.s16),
                    Text(
                      'Daftar Label Tersedia',
                      style: AppTypography.label.copyWith(color: titleColor),
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    if (_isLoading)
                      const SkeletonListView(itemCount: 2)
                    else if (_labels.isEmpty)
                      Text(
                        'Belum ada label khusus pada jadwal ini.',
                        style: AppTypography.caption.copyWith(color: subColor),
                      )
                    else
                      Wrap(
                        spacing: AppSpacing.s8,
                        runSpacing: AppSpacing.s8,
                        children: _labels.map((lbl) {
                          return Chip(
                            label: Text(lbl.name),
                            onDeleted: () => _deleteLabel(lbl.id),
                          );
                        }).toList(),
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
