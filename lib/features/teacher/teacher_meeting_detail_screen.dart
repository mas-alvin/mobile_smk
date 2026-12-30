import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_decorations.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/section_header.dart';
import 'package:mobile_smk/core/widgets/standard_form_fields.dart';
import 'package:mobile_smk/core/widgets/state_views.dart';
import 'package:mobile_smk/core/widgets/status_badge.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/services/smk_api_service.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Warna badge semantik severity label agar konsisten di Light & Dark Mode.
({Color fg, Color bg}) _severityColors(String severity) => switch (severity) {
      'danger' => (fg: AppColors.danger, bg: AppColors.dangerBg),
      'warning' => (fg: AppColors.warning, bg: AppColors.warningBg),
      'success' => (fg: AppColors.success, bg: AppColors.successBg),
      'info' => (fg: AppColors.info, bg: AppColors.infoBg),
      _ => (fg: AppColors.neutral700, bg: AppColors.surfaceSubtle),
    };

int _asIntSafe(dynamic v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v?.toString() ?? '') ?? fallback;
}

/// Layar Matriks Pertemuan ke-1 s/d ke-N untuk 1 jadwal mapel guru.
class TeacherSubjectMeetingsScreen extends StatefulWidget {
  const TeacherSubjectMeetingsScreen({
    super.key,
    required this.state,
    required this.schedule,
  });

  final AppState state;
  final TeacherScheduleRecord schedule;

  @override
  State<TeacherSubjectMeetingsScreen> createState() =>
      _TeacherSubjectMeetingsScreenState();
}

class _TeacherSubjectMeetingsScreenState
    extends State<TeacherSubjectMeetingsScreen> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic> _subjectInfo = const {};
  List<Map<String, dynamic>> _scheduledMeetings = const [];
  Map<int, Map<String, dynamic>> _savedByNum = const {};

  @override
  void initState() {
    super.initState();
    _loadMatrix();
  }

  Future<void> _loadMatrix() async {
    final token = widget.state.authToken;
    if (token == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await widget.state.apiService.fetchTeacherSubjectMatrix(
        token: token,
        code: widget.schedule.subjectCode,
        scheduleId: widget.schedule.id,
      );
      final info = (res['subject_info'] as Map?)?.cast<String, dynamic>() ??
          const <String, dynamic>{};
      final scheduled = (res['scheduled_meetings'] as List? ?? [])
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
      final meetings = (res['meetings'] as List? ?? [])
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();

      final savedMap = <int, Map<String, dynamic>>{};
      for (final m in meetings) {
        savedMap[_asIntSafe(m['num'])] = m;
      }

      if (!mounted) return;
      setState(() {
        _subjectInfo = info;
        _scheduledMeetings = scheduled;
        _savedByNum = savedMap;
        _loading = false;
      });
    } on SmkApiResponseException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } on SmkApiConnectionException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

    final utsRaw = _subjectInfo['utsMeetingNumber'];
    final uasRaw = _subjectInfo['uasMeetingNumber'];
    final utsNum = utsRaw == null ? null : _asIntSafe(utsRaw);
    final uasNum = uasRaw == null ? null : _asIntSafe(uasRaw);
    final totalMeetings = _asIntSafe(_subjectInfo['totalMeetings'], 16);

    return Scaffold(
      backgroundColor: isDark ? AppColors.canvasDark : AppColors.canvasMobile,
      body: GlassMeshBackdrop(
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              SmkRoundedHeader(
                bottomRadius: 0,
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.schedule.subjectName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${widget.schedule.className} • ${widget.schedule.dayName} ${widget.schedule.timeRange}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(
                      label: '$totalMeetings TM',
                      textColor: AppColors.brandDarkPine,
                      backgroundColor: AppColors.brandAccentYellow,
                      isMono: true,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.brandPrimary,
                  onRefresh: _loadMatrix,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s16,
                      AppSpacing.s16,
                      AppSpacing.s16,
                      AppSpacing.s24,
                    ),
                    children: [
                      if (_loading)
                        const SkeletonListView(itemCount: 4)
                      else if (_error != null)
                        ErrorStateCard(message: _error!, onRetry: _loadMatrix)
                      else if (_scheduledMeetings.isEmpty)
                        EmptyStateCard(
                          title: 'Belum Ada Slot Pertemuan',
                          description:
                              'Admin belum mengaktifkan jumlah pertemuan untuk jadwal ini.',
                          actionLabel: 'Muat Ulang',
                          onActionTap: _loadMatrix,
                        )
                      else ...[
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.s16),
                          decoration: AppDecorations.cleanCard(
                            isDark: isDark,
                            radius: AppSpacing.radiusCard,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      (_subjectInfo['major'] ?? 'Umum')
                                          .toString(),
                                      style: AppTypography.label.copyWith(
                                        color: titleColor,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Ruang ${widget.schedule.roomName} • ${utsNum != null ? "UTS TM-$utsNum" : "UTS -"}${uasNum != null ? " • UAS TM-$uasNum" : ""}',
                                      style: AppTypography.caption.copyWith(
                                        color: subColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              StatusBadge(
                                label: '${_savedByNum.length}/$totalMeetings Terisi',
                                textColor: AppColors.brandDarkPine,
                                backgroundColor: AppColors.brandAccentYellow,
                                isMono: true,
                              ),
                            ],
                          ),
                        ).animateStaggered(0),
                        const SizedBox(height: AppSpacing.s16),
                        const SectionHeader(title: 'Daftar Pertemuan')
                            .animateStaggered(1),
                        const SizedBox(height: AppSpacing.s8),
                        for (var i = 0; i < _scheduledMeetings.length; i++)
                          _buildMeetingTile(
                            context,
                            _scheduledMeetings[i],
                            utsNum,
                            uasNum,
                            isDark,
                            titleColor,
                            subColor,
                            i,
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMeetingTile(
    BuildContext context,
    Map<String, dynamic> slot,
    int? utsNum,
    int? uasNum,
    bool isDark,
    Color titleColor,
    Color subColor,
    int index,
  ) {
    final num = _asIntSafe(slot['num'], index + 1);
    final saved = _savedByNum[num];
    final status = (saved?['status'] ?? 'BELUM').toString();
    final topic = (saved?['topic'] ?? '').toString().trim();
    final dateLabel = (saved?['fullDate'] ?? slot['fullDate'] ?? '-').toString();
    final teacherStatus = (saved?['teacher_status'] ?? 'HADIR').toString();
    final isUts = utsNum == num;
    final isUas = uasNum == num;

    final badgePalette = switch (status) {
      'FINALIZED' => (
          label: 'Selesai',
          fg: AppColors.success,
          bg: AppColors.successBg,
        ),
      'DRAFT' => (
          label: 'Draft',
          fg: AppColors.info,
          bg: AppColors.infoBg,
        ),
      'TIDAK_TERLAKSANA' => (
          label: 'Libur / Kosong',
          fg: AppColors.danger,
          bg: AppColors.dangerBg,
        ),
      _ => (
          label: 'Belum Diisi',
          fg: AppColors.warning,
          bg: AppColors.warningBg,
        ),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s12),
      child: TactilePress(
        onTap: () async {
          await Navigator.of(context).push(
            SmoothPageRoute<void>(
              builder: (_) => TeacherMeetingDetailScreen(
                state: widget.state,
                schedule: widget.schedule,
                meetingNumber: num,
              ),
            ),
          );
          if (mounted) _loadMatrix();
        },
        borderRadius: AppSpacing.radiusCard,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.s16),
          decoration: AppDecorations.cleanCard(
            isDark: isDark,
            radius: AppSpacing.radiusCard,
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: saved != null
                      ? AppColors.headerEmeraldGradient
                      : null,
                  color: saved != null
                      ? null
                      : (isDark
                          ? AppColors.surfaceElevatedDark
                          : AppColors.surfaceSubtle),
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(
                  'TM$num',
                  style: TextStyle(
                    color: saved != null ? Colors.white : titleColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            topic.isNotEmpty
                                ? topic
                                : 'Pertemuan ke-$num ($dateLabel)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.title.copyWith(
                              color: titleColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (isUts || isUas) ...[
                          const SizedBox(width: 6),
                          StatusBadge(
                            label: isUts ? 'UTS' : 'UAS',
                            textColor: AppColors.brandDarkPine,
                            backgroundColor: AppColors.brandAccentYellow,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      teacherStatus == 'DIGANTIKAN'
                          ? '$dateLabel • Pengganti: ${saved?['substitute_teacher_name'] ?? '-'}'
                          : dateLabel,
                      style: AppTypography.caption.copyWith(color: subColor),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              StatusBadge(
                label: badgePalette.label,
                textColor: badgePalette.fg,
                backgroundColor: badgePalette.bg,
              ),
            ],
          ),
        ),
      ).animateStaggered(index + 2),
    );
  }
}

/// Layar Detail Pertemuan Guru:
/// - Isi topik jurnal & tujuan pembelajaran (Form validasi)
/// - Tombol Ambil Tap Gerbang (auto-isi status dari rekomendasi scan RFID)
/// - Tombol Reset Absensi (konfirmasi -> mengosongkan status ke belum diisi)
/// - Tombol status H/I/S/A per siswa & penyematan Label privat guru
class TeacherMeetingDetailScreen extends StatefulWidget {
  const TeacherMeetingDetailScreen({
    super.key,
    required this.state,
    required this.schedule,
    required this.meetingNumber,
  });

  final AppState state;
  final TeacherScheduleRecord schedule;
  final int meetingNumber;

  @override
  State<TeacherMeetingDetailScreen> createState() =>
      _TeacherMeetingDetailScreenState();
}

class _TeacherMeetingDetailScreenState
    extends State<TeacherMeetingDetailScreen> {
  final GlobalKey<FormState> _journalFormKey = GlobalKey<FormState>();
  final TextEditingController _topicCtrl = TextEditingController();
  final TextEditingController _objectiveCtrl = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  bool _resetting = false;
  String? _error;

  String _meetingDate = '';
  String _meetingStatus = 'DRAFT';
  List<Map<String, dynamic>> _entries = [];
  List<JournalLabelItem> _availableLabels = [];
  final Map<int, String> _statusByPerson = {};
  final Map<int, List<int>> _labelIdsByPerson = {};

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  @override
  void dispose() {
    _topicCtrl.dispose();
    _objectiveCtrl.dispose();
    super.dispose();
  }

  String _mapRecommendedToStatus(String recommended) {
    return switch (recommended.toUpperCase()) {
      'PRESENT' || 'LATE' || 'AUTO' || 'OFFICIAL_DUTY' => 'HADIR',
      'SICK' => 'SAKIT',
      'LEAVE' || 'EXCUSED' => 'IZIN',
      'BELUM' => '',
      _ => 'ALPA',
    };
  }

  Future<void> _loadDetail({bool clearStatusAfterReset = false}) async {
    final token = widget.state.authToken;
    if (token == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await widget.state.apiService.fetchTeacherMeetingDetail(
        token: token,
        code: widget.schedule.subjectCode,
        meetingNumber: widget.meetingNumber,
        scheduleId: widget.schedule.id,
      );

      final meeting =
          (res['meeting'] as Map?)?.cast<String, dynamic>() ?? const {};
      final rawEntries = (res['entries'] as List? ?? [])
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
      final labels = (res['available_labels'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(JournalLabelItem.fromJson)
          .toList();

      if (!mounted) return;
      setState(() {
        _meetingDate = (meeting['meeting_date'] ?? '').toString();
        _meetingStatus = (meeting['status'] ?? 'DRAFT').toString();
        _topicCtrl.text = (meeting['journal_topic'] ?? '').toString();
        _objectiveCtrl.text = (meeting['learning_objective'] ?? '').toString();
        _entries = rawEntries;
        _availableLabels = labels;
        _statusByPerson.clear();
        _labelIdsByPerson.clear();
        for (final entry in rawEntries) {
          final pid = _asIntSafe(entry['person_id']);
          _statusByPerson[pid] = clearStatusAfterReset
              ? ''
              : (entry['final_status'] ?? '').toString();
          final rawIds = (entry['label_ids'] as List? ?? [])
              .map((v) => _asIntSafe(v))
              .where((id) => id > 0)
              .toList();
          _labelIdsByPerson[pid] = rawIds;
        }
        _loading = false;
      });
    } on SmkApiResponseException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } on SmkApiConnectionException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  void _applyGateTapRecommendations() {
    setState(() {
      for (final entry in _entries) {
        final pid = _asIntSafe(entry['person_id']);
        final rec = (entry['recommended_status'] ?? 'ABSENT').toString();
        final mapped = _mapRecommendedToStatus(rec);
        if (mapped.isNotEmpty) {
          _statusByPerson[pid] = mapped;
        }
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Status siswa diisi otomatis sesuai data tap gerbang RFID.',
        ),
      ),
    );
  }

  Future<void> _confirmAndReset() async {
    final token = widget.state.authToken;
    if (token == null) return;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusModal),
        ),
        title: Text(
          'Reset Absensi Pertemuan ke-${widget.meetingNumber}?',
          style: AppTypography.h2.copyWith(
            color: isDark ? AppColors.textDarkPrimary : AppColors.neutral900,
          ),
        ),
        content: Text(
          'Seluruh status kehadiran siswa pada pertemuan ini akan dikosongkan. Anda dapat memilih ulang manual atau mengambil data tap gerbang.',
          style: AppTypography.body.copyWith(
            color: isDark ? AppColors.textDarkSecondary : AppColors.neutral700,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Ya, Reset Absensi'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => _resetting = true);
    try {
      await widget.state.apiService.resetTeacherMeeting(
        token: token,
        code: widget.schedule.subjectCode,
        meetingNumber: widget.meetingNumber,
        scheduleId: widget.schedule.id,
      );
      if (!mounted) return;
      await _loadDetail(clearStatusAfterReset: true);
      if (mounted && _error == null) {
        await showSuccessLottieDialog(
          context,
          title: 'Absensi Di-reset',
          subtitle:
              'Status pertemuan ke-${widget.meetingNumber} telah dikosongkan.',
        );
      }
    } on SmkApiResponseException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } on SmkApiConnectionException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _resetting = false);
    }
  }

  Future<void> _saveMeeting({required bool finalize}) async {
    final token = widget.state.authToken;
    if (token == null) return;
    FocusScope.of(context).unfocus();

    if (!(_journalFormKey.currentState?.validate() ?? false)) return;

    final emptyStudents = _entries
        .where((e) => (_statusByPerson[_asIntSafe(e['person_id'])] ?? '').isEmpty)
        .length;
    if (emptyStudents > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Masih ada $emptyStudents siswa belum dipilih status H/I/S/A. Lengkapi dulu atau tekan Ambil Tap Gerbang.',
          ),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await widget.state.apiService.saveTeacherMeeting(
        token: token,
        code: widget.schedule.subjectCode,
        meetingNumber: widget.meetingNumber,
        payload: {
          'schedule_id': widget.schedule.id,
          'meeting_date': _meetingDate.isNotEmpty
              ? _meetingDate
              : DateTime.now().toIso8601String().split('T').first,
          'journal_topic': _topicCtrl.text.trim(),
          'learning_objective': _objectiveCtrl.text.trim(),
          'finalize': finalize,
          'entries': _entries.map((entry) {
            final pid = _asIntSafe(entry['person_id']);
            return {
              'person_id': pid,
              'final_status': _statusByPerson[pid] ?? 'HADIR',
              'label_ids': _labelIdsByPerson[pid] ?? const <int>[],
            };
          }).toList(),
        },
      );
      if (!mounted) return;
      setState(() {
        _meetingStatus = finalize ? 'FINALIZED' : 'DRAFT';
        _saving = false;
      });
      await showSuccessLottieDialog(
        context,
        title: finalize ? 'Jurnal Difinalisasi' : 'Draft Disimpan',
        subtitle:
            'Presensi pertemuan ke-${widget.meetingNumber} tersinkron ke SMK Pro.',
      );
    } on SmkApiResponseException catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } on SmkApiConnectionException catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _openStudentLabelPicker(Map<String, dynamic> entry) async {
    final token = widget.state.authToken;
    if (token == null) return;
    final pid = _asIntSafe(entry['person_id']);
    final selectedIds = <int>{...(_labelIdsByPerson[pid] ?? const <int>[])};
    bool syncing = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(minWidth: double.infinity),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final titleColor =
              isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
          final subColor =
              isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

          return Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
              child: Container(
                width: double.infinity,
                color: isDark
                    ? AppColors.surfaceDark.withValues(alpha: 0.98)
                    : Colors.white.withValues(alpha: 0.98),
                child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s20,
                      AppSpacing.s12,
                      AppSpacing.s20,
                      AppSpacing.s24,
                    ),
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
                          'Label: ${(entry['student_name'] ?? 'Siswa').toString()}',
                          style: AppTypography.h2.copyWith(color: titleColor),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pilih satu atau lebih label pengamatan khusus pertemuan ini.',
                          style: AppTypography.caption.copyWith(color: subColor),
                        ),
                        const SizedBox(height: AppSpacing.s16),
                        if (_availableLabels.isEmpty)
                          const EmptyStateCard(
                            title: 'Belum Ada Pilihan Label',
                            description:
                                'Buat label baru dari tombol Kelola Label pada kartu jadwal mapel.',
                            useLottie: false,
                          )
                        else
                          Wrap(
                            spacing: AppSpacing.s8,
                            runSpacing: AppSpacing.s8,
                            children: _availableLabels.map((lbl) {
                              final checked = selectedIds.contains(lbl.id);
                              return FilterChip(
                                label: Text(lbl.name),
                                selected: checked,
                                onSelected: syncing
                                    ? null
                                    : (v) => setModalState(() {
                                          if (v) {
                                            selectedIds.add(lbl.id);
                                          } else {
                                            selectedIds.remove(lbl.id);
                                          }
                                        }),
                              );
                            }).toList(),
                          ),
                        const SizedBox(height: AppSpacing.s20),
                        ElevatedButton(
                          onPressed: syncing
                              ? null
                              : () async {
                                  setModalState(() => syncing = true);
                                  try {
                                    await widget.state.apiService
                                        .syncTeacherStudentLabels(
                                      token: token,
                                      code: widget.schedule.subjectCode,
                                      meetingNumber: widget.meetingNumber,
                                      scheduleId: widget.schedule.id,
                                      personId: pid,
                                      labelIds: selectedIds.toList(),
                                    );
                                    if (!mounted) return;
                                    setState(() {
                                      _labelIdsByPerson[pid] =
                                          selectedIds.toList();
                                    });
                                    if (ctx.mounted) Navigator.pop(ctx);
                                  } on SmkApiResponseException catch (e) {
                                    if (ctx.mounted) {
                                      ScaffoldMessenger.of(ctx).showSnackBar(
                                        SnackBar(content: Text(e.message)),
                                      );
                                    }
                                    if (ctx.mounted) {
                                      setModalState(() => syncing = false);
                                    }
                                  } on SmkApiConnectionException catch (e) {
                                    if (ctx.mounted) {
                                      ScaffoldMessenger.of(ctx).showSnackBar(
                                        SnackBar(content: Text(e.message)),
                                      );
                                    }
                                    if (ctx.mounted) {
                                      setModalState(() => syncing = false);
                                    }
                                  }
                                },
                          child: Text(
                            syncing ? 'Menyimpan...' : 'Terapkan Label Siswa',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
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
    final isBusy = _saving || _resetting;

    return Scaffold(
      backgroundColor: isDark ? AppColors.canvasDark : AppColors.canvasMobile,
      body: GlassMeshBackdrop(
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              SmkRoundedHeader(
                bottomRadius: 0,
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pertemuan ke-${widget.meetingNumber} • ${widget.schedule.subjectCode}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${widget.schedule.className} • ${_meetingDate.isEmpty ? "-" : _meetingDate}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(
                      label: _meetingStatus,
                      textColor: AppColors.brandDarkPine,
                      backgroundColor: AppColors.brandAccentYellow,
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
                    if (_loading)
                      const SkeletonListView(itemCount: 4)
                    else if (_error != null)
                      ErrorStateCard(message: _error!, onRetry: _loadDetail)
                    else ...[
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.s16),
                        decoration: AppDecorations.cleanCard(
                          isDark: isDark,
                          radius: AppSpacing.radiusCard,
                        ),
                        child: Form(
                          key: _journalFormKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Jurnal Pembelajaran',
                                style: AppTypography.h2.copyWith(
                                  color: titleColor,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.s12),
                              TextFormField(
                                controller: _topicCtrl,
                                enabled: !isBusy,
                                decoration: SmkInputDecoration.outlined(
                                  context: context,
                                  label: 'Materi / Topik Pertemuan',
                                  prefixIcon: Icons.menu_book_outlined,
                                ),
                                validator: (val) => (val ?? '').trim().length < 3
                                    ? 'Topik pertemuan wajib diisi (min. 3 huruf).'
                                    : null,
                              ),
                              const SizedBox(height: AppSpacing.s12),
                              TextFormField(
                                controller: _objectiveCtrl,
                                enabled: !isBusy,
                                maxLines: 2,
                                decoration: SmkInputDecoration.outlined(
                                  context: context,
                                  label: 'Tujuan / Catatan Pembelajaran',
                                  prefixIcon: Icons.notes_rounded,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.s12),
                              Wrap(
                                spacing: AppSpacing.s8,
                                runSpacing: AppSpacing.s8,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: isBusy
                                        ? null
                                        : _applyGateTapRecommendations,
                                    icon: const Icon(
                                      Icons.qr_code_scanner_rounded,
                                      size: 16,
                                    ),
                                    label: const Text('Ambil Tap Gerbang'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed:
                                        isBusy ? null : _confirmAndReset,
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.danger,
                                    ),
                                    icon: const Icon(
                                      Icons.restart_alt_rounded,
                                      size: 16,
                                    ),
                                    label: const Text('Reset Absensi'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ).animateStaggered(0),
                      const SizedBox(height: AppSpacing.s16),
                      SectionHeader(
                        title: 'Daftar Siswa (${_entries.length})',
                      ).animateStaggered(1),
                      const SizedBox(height: AppSpacing.s8),
                      if (_entries.isEmpty)
                        const EmptyStateCard(
                          title: 'Belum Ada Siswa di Kelas',
                          description:
                              'Rombel kelas ini belum memiliki daftar siswa aktif.',
                        )
                      else
                        for (var i = 0; i < _entries.length; i++)
                          _buildStudentAttendanceRow(
                            _entries[i],
                            isDark,
                            titleColor,
                            subColor,
                            i,
                          ),
                      const SizedBox(height: AppSpacing.s16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: isBusy
                                  ? null
                                  : () => _saveMeeting(finalize: false),
                              child: Text(
                                _saving ? 'Menyimpan...' : 'Simpan Draft',
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s12),
                          Expanded(
                            child: TactilePress(
                              enabled: !isBusy,
                              onTap: isBusy
                                  ? null
                                  : () => _saveMeeting(finalize: true),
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
                                child: Text(
                                  _saving ? 'Menyimpan...' : 'Finalisasi',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStudentAttendanceRow(
    Map<String, dynamic> entry,
    bool isDark,
    Color titleColor,
    Color subColor,
    int index,
  ) {
    final pid = _asIntSafe(entry['person_id']);
    final currentStatus = _statusByPerson[pid] ?? '';
    final recommended = (entry['recommended_status'] ?? 'ABSENT').toString();
    final assignedIds = _labelIdsByPerson[pid] ?? const <int>[];
    final assignedLabels = _availableLabels
        .where((l) => assignedIds.contains(l.id))
        .toList();

    const choices = [
      ('HADIR', 'H', AppColors.success),
      ('IZIN', 'I', AppColors.info),
      ('SAKIT', 'S', AppColors.warning),
      ('ALPA', 'A', AppColors.danger),
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s12),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s12),
        decoration: AppDecorations.cleanCard(
          isDark: isDark,
          radius: AppSpacing.radiusCard,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (entry['student_name'] ?? 'Siswa').toString(),
                        style: AppTypography.title.copyWith(
                          color: titleColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'NISN ${(entry['identity_number'] ?? '-')} • Tap: $recommended',
                        style: AppTypography.caption.copyWith(color: subColor),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _openStudentLabelPicker(entry),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  icon: const Icon(Icons.label_outline_rounded, size: 15),
                  label: Text(
                    assignedLabels.isEmpty
                        ? '+ Label'
                        : '${assignedLabels.length} Label',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
            if (assignedLabels.isNotEmpty) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: assignedLabels.map((lbl) {
                  final sev = _severityColors(lbl.severity);
                  return StatusBadge(
                    label: lbl.name,
                    textColor: sev.fg,
                    backgroundColor: sev.bg,
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: AppSpacing.s8),
            Row(
              children: choices.map((c) {
                final selected = currentStatus == c.$1;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: InkWell(
                      onTap: () => setState(() => _statusByPerson[pid] = c.$1),
                      borderRadius: BorderRadius.circular(10),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        height: 42,
                        decoration: BoxDecoration(
                          color: selected
                              ? c.$3
                              : (isDark
                                  ? AppColors.surfaceElevatedDark
                                  : AppColors.surfaceSubtle),
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusButton),
                          border: Border.all(
                            color: selected
                                ? c.$3
                                : (isDark
                                    ? AppColors.hairlineDark
                                    : AppColors.hairline),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          c.$2,
                          style: TextStyle(
                            color: selected ? Colors.white : titleColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ).animateStaggered(index.clamp(0, 8)),
    );
  }
}

/// Layar Rekap Monitoring Label Siswa lintas jadwal & pertemuan.
class TeacherLabelRecapScreen extends StatefulWidget {
  const TeacherLabelRecapScreen({super.key, required this.state});

  final AppState state;

  @override
  State<TeacherLabelRecapScreen> createState() =>
      _TeacherLabelRecapScreenState();
}

class _TeacherLabelRecapScreenState extends State<TeacherLabelRecapScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  bool _loading = true;
  String? _error;
  Map<String, dynamic> _summary = const {};
  List<Map<String, dynamic>> _students = const [];

  @override
  void initState() {
    super.initState();
    _loadRecap();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadRecap() async {
    final token = widget.state.authToken;
    if (token == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await widget.state.apiService.fetchTeacherLabelRecap(
        token: token,
        search: _searchCtrl.text,
      );
      if (!mounted) return;
      setState(() {
        _summary = (res['summary'] as Map?)?.cast<String, dynamic>() ?? const {};
        _students = (res['data'] as List? ?? [])
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .toList();
        _loading = false;
      });
    } on SmkApiResponseException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } on SmkApiConnectionException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
                bottomRadius: 0,
                child: Column(
                  children: [
                    Row(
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
                                'Rekap Monitoring Label',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Riwayat label siswa seluruh pertemuan',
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
                    const SizedBox(height: AppSpacing.s12),
                    TextField(
                      controller: _searchCtrl,
                      onSubmitted: (_) => _loadRecap(),
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Cari nama siswa, NISN, atau nama label...',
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
                        suffixIcon: IconButton(
                          onPressed: _loadRecap,
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusCard),
                          borderSide: BorderSide(
                            color: Colors.white.withValues(alpha: 0.22),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusCard),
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
                  onRefresh: _loadRecap,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s16,
                      AppSpacing.s16,
                      AppSpacing.s16,
                      AppSpacing.s24,
                    ),
                    children: [
                      if (_loading)
                        const SkeletonListView(itemCount: 4)
                      else if (_error != null)
                        ErrorStateCard(message: _error!, onRetry: _loadRecap)
                      else if (_students.isEmpty)
                        EmptyStateCard(
                          title: 'Belum Ada Label Tercatat',
                          description:
                              'Label siswa yang disematkan guru di pertemuan jurnal akan direkap otomatis di halaman ini.',
                          actionLabel: 'Muat Ulang',
                          onActionTap: _loadRecap,
                        )
                      else ...[
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.s16),
                          decoration: AppDecorations.cleanCard(
                            isDark: isDark,
                            radius: AppSpacing.radiusCard,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _SummaryCounter(
                                label: 'Siswa',
                                value:
                                    '${_asIntSafe(_summary['labeled_students'])}',
                                titleColor: titleColor,
                                subColor: subColor,
                              ),
                              _SummaryCounter(
                                label: 'Total Tag',
                                value: '${_asIntSafe(_summary['total_tags'])}',
                                titleColor: titleColor,
                                subColor: subColor,
                              ),
                              _SummaryCounter(
                                label: 'Perlu Perhatian',
                                value: '${_asIntSafe(_summary['urgent_tags'])}',
                                titleColor: AppColors.danger,
                                subColor: subColor,
                              ),
                            ],
                          ),
                        ).animateStaggered(0),
                        const SizedBox(height: AppSpacing.s16),
                        for (var i = 0; i < _students.length; i++)
                          _buildRecapStudentCard(
                            _students[i],
                            titleColor,
                            subColor,
                            i,
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecapStudentCard(
    Map<String, dynamic> st,
    Color titleColor,
    Color subColor,
    int index,
  ) {
    final labelsSummary = (st['labels_summary'] as List? ?? [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    final entries = (st['entries'] as List? ?? [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .take(3)
        .toList();

    return Builder(
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Padding(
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (st['student_name'] ?? 'Siswa').toString(),
                            style: AppTypography.title.copyWith(
                              color: titleColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${st['class_name'] ?? '-'} • NISN ${st['nisn'] ?? '-'}',
                            style: AppTypography.caption.copyWith(
                              color: subColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(
                      label: '${_asIntSafe(st['total_tags'])}x',
                      textColor: AppColors.brandDarkPine,
                      backgroundColor: AppColors.brandAccentYellow,
                      isMono: true,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: labelsSummary.map((ls) {
                    final sev =
                        _severityColors((ls['severity'] ?? 'warning').toString());
                    return StatusBadge(
                      label: '${ls['name']} (${_asIntSafe(ls['count'])})',
                      textColor: sev.fg,
                      backgroundColor: sev.bg,
                    );
                  }).toList(),
                ),
                if (entries.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s12),
                  for (final e in entries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '• TM-${_asIntSafe(e['meeting_number'])} ${e['subject_name']} (${e['meeting_date']}) — ${e['label_name']}',
                        style: AppTypography.caption.copyWith(color: subColor),
                      ),
                    ),
                ],
              ],
            ),
          ).animateStaggered(index + 1),
        );
      },
    );
  }
}

class _SummaryCounter extends StatelessWidget {
  const _SummaryCounter({
    required this.label,
    required this.value,
    required this.titleColor,
    required this.subColor,
  });

  final String label;
  final String value;
  final Color titleColor;
  final Color subColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppTypography.h1.copyWith(
            color: titleColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(label, style: AppTypography.caption.copyWith(color: subColor)),
      ],
    );
  }
}
