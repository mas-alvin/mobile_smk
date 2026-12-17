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
  });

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
