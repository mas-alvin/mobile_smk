import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';

enum AttendanceStatus { hadir, terlambat, izin, sakit, alpa }

enum NotificationCategory {
  semua,
  tepatWaktu,
  terlambat,
  tidakHadir,
  perizinan,
}

class StudentProfile {
  const StudentProfile({
    required this.nisn,
    required this.name,
    required this.shortName,
    required this.rombel,
    required this.unitLabel,
    required this.jurusan,
    required this.jurusanCode,
    required this.rfidUid,
    required this.academicYear,
    required this.semester,
    required this.todayStatus,
    required this.todayTimeWib,
    required this.gateName,
    required this.homeroomTeacher,
    required this.bkCounselor,
    required this.attendancePercent,
    required this.presentDaysCount,
    required this.effectiveDaysCount,
    required this.lateCount,
    required this.absentCount,
    required this.achievementPoints,
    required this.violationPoints,
    required this.gpa,
    required this.competencyPredicate,
    required this.isPresentToday,
    this.birthPlaceDate = 'Pamekasan, 12 Mei 2008',
    this.berlakuSd = '06/2027',
    this.institutionName = 'SMK Al-Mujtama\'',
    this.institutionAddress = 'Pamekasan, Jawa Timur',
    this.photoAsset = 'assets/images/santri_abdullah.jpg',
    this.photoUrl,
  });

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    final fullName = (json['name'] ?? 'Siswa SMK Al-Mujtama\'').toString();
    final parts = fullName.trim().split(RegExp(r'\s+'));
    final fallbackShort = parts.isNotEmpty ? parts.last : fullName;
    final rawPhotoUrl = json['photo_url']?.toString().trim();

    return StudentProfile(
      nisn: (json['nisn'] ?? '-').toString(),
      name: fullName,
      shortName: (json['short_name'] ?? fallbackShort).toString(),
      rombel: (json['rombel'] ?? '-').toString(),
      unitLabel: (json['unit_label'] ?? 'Putra').toString(),
      jurusan: (json['jurusan'] ?? '-').toString(),
      jurusanCode: (json['jurusan_code'] ?? 'SMK').toString(),
      rfidUid: (json['rfid_uid'] ?? '-').toString(),
      academicYear: (json['academic_year'] ?? '2026/2027').toString(),
      semester: (json['semester'] ?? 'Ganjil').toString(),
      todayStatus: (json['today_status'] ?? 'Belum Tap Gerbang').toString(),
      todayTimeWib: (json['today_time_wib'] ?? '--:--:-- WIB').toString(),
      gateName: (json['gate_name'] ?? 'Gerbang Utama').toString(),
      homeroomTeacher: (json['homeroom_teacher'] ?? '-').toString(),
      bkCounselor: (json['bk_counselor'] ?? '-').toString(),
      attendancePercent: (json['attendance_percent'] ?? '100%').toString(),
      presentDaysCount: _asInt(json['present_days_count']),
      effectiveDaysCount: _asInt(json['effective_days_count']),
      lateCount: _asInt(json['late_count']),
      absentCount: _asInt(json['absent_count']),
      achievementPoints: _asInt(json['achievement_points']),
      violationPoints: _asInt(json['violation_points']),
      gpa: (json['gpa'] ?? '89.4').toString(),
      competencyPredicate:
          (json['competency_predicate'] ?? 'Kompeten Baik').toString(),
      isPresentToday: json['is_present_today'] == true,
      birthPlaceDate:
          (json['birth_place_date'] ?? 'Pamekasan, Indonesia').toString(),
      berlakuSd: (json['berlaku_sd'] ?? '06/2027').toString(),
      institutionName:
          (json['institution_name'] ?? 'SMK Al-Mujtama\'').toString(),
      institutionAddress:
          (json['institution_address'] ?? 'Pamekasan, Jawa Timur').toString(),
      // Fix bug: photoUrl dari database diprioritaskan, photoAsset sebagai fallback
      photoUrl: (rawPhotoUrl != null && rawPhotoUrl.isNotEmpty)
          ? rawPhotoUrl
          : null,
    );
  }

  final String nisn;
  final String name;
  final String shortName;
  final String rombel;
  final String unitLabel;
  final String jurusan;
  final String jurusanCode;
  final String rfidUid;
  final String academicYear;
  final String semester;
  final String todayStatus;
  final String todayTimeWib;
  final String gateName;
  final String homeroomTeacher;
  final String bkCounselor;
  final String attendancePercent;
  final int presentDaysCount;
  final int effectiveDaysCount;
  final int lateCount;
  final int absentCount;
  final int achievementPoints;
  final int violationPoints;
  final String gpa;
  final String competencyPredicate;
  final bool isPresentToday;
  final String birthPlaceDate;
  final String berlakuSd;
  final String institutionName;
  final String institutionAddress;
  final String photoAsset;
  final String? photoUrl;

  String get classAndUnitLabel => '$rombel • Unit $unitLabel';
}

class SchoolNotification {
  SchoolNotification({
    required this.id,
    required this.category,
    required this.categoryLabel,
    required this.title,
    required this.body,
    required this.timestampWib,
    required this.stripeColor,
    required this.icon,
    this.senderSystem = 'Sistem Presensi SMK Al-Mujtama\'',
    this.isUnread = true,
    this.counselorName,
    this.meetingSchedule,
    this.isBkConfirmed = false,
  });

  final String id;
  final NotificationCategory category;
  final String categoryLabel;
  final String title;
  final String body;
  final String timestampWib;
  final Color stripeColor;
  final IconData icon;
  final String senderSystem;
  bool isUnread;
  final String? counselorName;
  final String? meetingSchedule;
  bool isBkConfirmed;

  factory SchoolNotification.fromJson(Map<String, dynamic> json) {
    final rawCat = (json['category'] ?? 'tepat_waktu').toString().toLowerCase();
    final (
      NotificationCategory category,
      String categoryLabel,
      Color stripeColor,
      IconData icon,
    ) = switch (rawCat) {
      'terlambat' => (
          NotificationCategory.terlambat,
          'Terlambat',
          AppColors.warning,
          Icons.schedule_rounded,
        ),
      'tidak_hadir' => (
          NotificationCategory.tidakHadir,
          'Tidak Hadir',
          AppColors.danger,
          Icons.error_outline_rounded,
        ),
      'perizinan' => (
          NotificationCategory.perizinan,
          'Perizinan',
          AppColors.info,
          Icons.assignment_turned_in_outlined,
        ),
      _ => (
          NotificationCategory.tepatWaktu,
          'Hadir Tepat Waktu',
          AppColors.success,
          Icons.verified_outlined,
        ),
    };

    return SchoolNotification(
      id: (json['id'] ?? '').toString(),
      category: category,
      categoryLabel: (json['category_label'] ?? categoryLabel).toString(),
      title: (json['title'] ?? 'Pesan Sekolah').toString(),
      body: (json['body'] ?? '-').toString(),
      timestampWib: (json['timestamp_wib'] ?? 'Hari ini').toString(),
      stripeColor: stripeColor,
      icon: icon,
      isUnread: json['is_unread'] == true,
      counselorName: json['counselor_name']?.toString(),
      meetingSchedule: json['meeting_schedule']?.toString(),
      isBkConfirmed: json['is_bk_confirmed'] == true,
    );
  }
}

class AgentMessage {
  AgentMessage({
    required this.id,
    required this.text,
    required this.timestampWib,
    required this.isFromUser,
  });

  final String id;
  final String text;
  final String timestampWib;
  final bool isFromUser;
}

class GateAttendanceLog {
  const GateAttendanceLog({
    required this.dateLabel,
    required this.dayNumber,
    required this.status,
    required this.tapInWib,
    required this.tapOutWib,
    required this.gateName,
    required this.note,
  });

  final String dateLabel;
  final int dayNumber;
  final AttendanceStatus status;
  final String tapInWib;
  final String tapOutWib;
  final String gateName;
  final String note;

  factory GateAttendanceLog.fromJson(Map<String, dynamic> json) {
    return GateAttendanceLog(
      dateLabel: (json['date_label'] ?? '-').toString(),
      dayNumber: _asInt(json['day_number'], fallback: 1),
      status: parseAttendanceStatus(json['status']?.toString()),
      tapInWib: (json['tap_in_wib'] ?? '-').toString(),
      tapOutWib: (json['tap_out_wib'] ?? '-').toString(),
      gateName: (json['gate_name'] ?? 'Gerbang Utama').toString(),
      note: (json['note'] ?? '-').toString(),
    );
  }
}

class SubjectAttendanceLog {
  const SubjectAttendanceLog({
    required this.subject,
    required this.teacher,
    required this.meetingCode,
    required this.timeRangeWib,
    required this.status,
    required this.topic,
  });

  final String subject;
  final String teacher;
  final String meetingCode;
  final String timeRangeWib;
  final AttendanceStatus status;
  final String topic;

  factory SubjectAttendanceLog.fromJson(Map<String, dynamic> json) {
    return SubjectAttendanceLog(
      subject: (json['subject'] ?? 'Mata Pelajaran').toString(),
      teacher: (json['teacher'] ?? 'Guru Pengampu').toString(),
      meetingCode: (json['meeting_code'] ?? 'TM-01').toString(),
      timeRangeWib: (json['time_range_wib'] ?? '-').toString(),
      status: parseAttendanceStatus(json['status']?.toString()),
      topic: (json['topic'] ?? '-').toString(),
    );
  }
}

class SubjectGrade {
  const SubjectGrade({
    required this.subjectCode,
    required this.subject,
    required this.category,
    required this.teacher,
    required this.formatif,
    required this.praktik,
    required this.uts,
    required this.uas,
    required this.semesterLabel,
  });

  final String subjectCode;
  final String subject;
  final String category;
  final String teacher;
  final int formatif;
  final int praktik;
  final int uts;
  final int uas;
  final String semesterLabel;

  factory SubjectGrade.fromJson(Map<String, dynamic> json) {
    final subj = (json['subject'] ?? 'Mata Pelajaran').toString();
    final fallbackCode = subj.length >= 3
        ? subj.substring(0, 3).toUpperCase()
        : subj.toUpperCase();
    return SubjectGrade(
      subjectCode: (json['subject_code'] ?? fallbackCode).toString(),
      subject: subj,
      category: (json['category'] ?? 'Kejuruan').toString(),
      teacher: (json['teacher'] ?? 'Guru Pengampu').toString(),
      formatif: _asInt(json['formatif'], fallback: 85),
      praktik: _asInt(json['praktik'], fallback: 85),
      uts: _asInt(json['uts'], fallback: 85),
      uas: _asInt(json['uas'], fallback: 85),
      semesterLabel: (json['semester_label'] ?? '2026/2027 Ganjil').toString(),
    );
  }

  double get finalScore =>
      (formatif * 0.25) + (praktik * 0.30) + (uts * 0.20) + (uas * 0.25);

  String get predicate {
    final s = finalScore;
    if (s >= 90) return 'A';
    if (s >= 82) return 'A-';
    if (s >= 75) return 'B';
    return 'C';
  }
}

class LessonScheduleItem {
  const LessonScheduleItem({
    required this.day,
    required this.jpSlot,
    required this.timeRange,
    required this.subjectCode,
    required this.subject,
    required this.teacher,
    required this.room,
    this.isBreak = false,
  });

  final String day;
  final String jpSlot;
  final String timeRange;
  final String subjectCode;
  final String subject;
  final String teacher;
  final String room;
  final bool isBreak;

  factory LessonScheduleItem.fromJson(Map<String, dynamic> json) {
    final subj = (json['subject'] ?? 'Mata Pelajaran').toString();
    final fallbackCode = subj.length >= 4
        ? subj.substring(0, 4).toUpperCase()
        : subj.toUpperCase();
    return LessonScheduleItem(
      day: (json['day'] ?? 'Sabtu').toString(),
      jpSlot: (json['jp_slot'] ?? 'JP 1').toString(),
      timeRange: (json['time_range'] ?? '07:30 - 08:40').toString(),
      subjectCode: (json['subject_code'] ?? fallbackCode).toString(),
      subject: subj,
      teacher: (json['teacher'] ?? 'Guru Pengampu').toString(),
      room: (json['room'] ?? 'R. Teori').toString(),
      isBreak: json['is_break'] == true,
    );
  }
}

class AcademicCalendarEvent {
  const AcademicCalendarEvent({
    required this.title,
    required this.dateRange,
    required this.startDay,
    required this.endDay,
    required this.category,
    required this.location,
  });

  final String title;
  final String dateRange;
  final int startDay;
  final int endDay;
  final String category; // PKL | Ujian | Kegiatan | Libur
  final String location;

  factory AcademicCalendarEvent.fromJson(Map<String, dynamic> json) {
    return AcademicCalendarEvent(
      title: (json['title'] ?? 'Agenda Sekolah').toString(),
      dateRange: (json['date_range'] ?? '-').toString(),
      startDay: _asInt(json['start_day'], fallback: 1),
      endDay: _asInt(json['end_day'], fallback: 1),
      category: (json['category'] ?? 'Kegiatan').toString(),
      location:
          (json['location'] ?? 'Lingkungan SMK Al-Mujtama\'').toString(),
    );
  }
}

class PermissionRequest {
  const PermissionRequest({
    required this.id,
    required this.type,
    required this.dateRange,
    required this.reason,
    required this.attachmentName,
    required this.statusLabel,
    required this.currentStep,
    required this.submittedAt,
  });

  final String id;
  final String type;
  final String dateRange;
  final String reason;
  final String attachmentName;
  final String statusLabel;
  final int currentStep; // 0: Diajukan, 1: Wali Kelas, 2: Disetujui BK
  final String submittedAt;

  factory PermissionRequest.fromJson(Map<String, dynamic> json) {
    return PermissionRequest(
      id: (json['id'] ?? 'PRM').toString(),
      type: (json['type'] ?? 'Izin').toString(),
      dateRange: (json['date_range'] ?? '-').toString(),
      reason: (json['reason'] ?? '-').toString(),
      attachmentName: (json['attachment_name'] ?? 'dokumen_izin.pdf').toString(),
      statusLabel: (json['status_label'] ?? 'Menunggu Persetujuan').toString(),
      currentStep: _asInt(json['current_step']),
      submittedAt: (json['submitted_at'] ?? json['date_range'] ?? '-').toString(),
    );
  }
}

class PermissionTypeOption {
  const PermissionTypeOption({
    required this.id,
    required this.code,
    required this.name,
  });

  factory PermissionTypeOption.fromJson(Map<String, dynamic> json) {
    return PermissionTypeOption(
      id: _asInt(json['id']),
      code: (json['code'] ?? 'IZIN').toString(),
      name: (json['name'] ?? 'Izin').toString(),
    );
  }

  final int id;
  final String code;
  final String name;
}

AttendanceStatus parseAttendanceStatus(String? raw) {
  return switch ((raw ?? '').trim().toLowerCase()) {
    'terlambat' || 'late' => AttendanceStatus.terlambat,
    'izin' || 'permission' => AttendanceStatus.izin,
    'sakit' => AttendanceStatus.sakit,
    'alpa' || 'alpha' || 'absent' || 'tidak_hadir' => AttendanceStatus.alpa,
    _ => AttendanceStatus.hadir,
  };
}

int _asInt(dynamic v, {int fallback = 0}) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v?.toString() ?? '') ?? fallback;
}

extension AttendanceStatusX on AttendanceStatus {
  String get label => switch (this) {
        AttendanceStatus.hadir => 'Hadir Tepat Waktu',
        AttendanceStatus.terlambat => 'Terlambat',
        AttendanceStatus.izin => 'Izin',
        AttendanceStatus.sakit => 'Sakit',
        AttendanceStatus.alpa => 'Tidak Hadir',
      };

  Color get color => switch (this) {
        AttendanceStatus.hadir => AppColors.success,
        AttendanceStatus.terlambat => AppColors.warning,
        AttendanceStatus.izin => AppColors.info,
        AttendanceStatus.sakit => AppColors.info,
        AttendanceStatus.alpa => AppColors.danger,
      };

  Color get background => switch (this) {
        AttendanceStatus.hadir => AppColors.successBg,
        AttendanceStatus.terlambat => AppColors.warningBg,
        AttendanceStatus.izin => AppColors.infoBg,
        AttendanceStatus.sakit => AppColors.infoBg,
        AttendanceStatus.alpa => AppColors.dangerBg,
      };
}
