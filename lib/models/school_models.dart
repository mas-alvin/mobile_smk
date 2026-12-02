import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';

enum AppWorkspaceMode { waliMurid, guru }

enum GuruSubRole { guruMapel, waliKelas, guruBk }

enum AttendanceStatus { hadir, terlambat, izin, sakit, alpa }

enum NotificationCategory {
  semua,
  tapGerbang,
  terlambatAlpa,
  perizinan,
  panggilanBk,
}

enum ChatFilter { semua, guruBk, waliKelas, belumDibaca }

class StudentProfile {
  const StudentProfile({
    required this.nisn,
    required this.name,
    required this.rombel,
    required this.unitLabel,
    required this.jurusan,
    required this.todayStatus,
    required this.todayTimeWib,
    required this.gateName,
    required this.homeroomTeacher,
    required this.bkCounselor,
    required this.attendancePercent,
    required this.lateCount,
    required this.achievementPoints,
    required this.violationPoints,
    required this.gpa,
    required this.competencyPredicate,
    required this.isPresentToday,
  });

  final String nisn;
  final String name;
  final String rombel;
  final String unitLabel;
  final String jurusan;
  final String todayStatus;
  final String todayTimeWib;
  final String gateName;
  final String homeroomTeacher;
  final String bkCounselor;
  final String attendancePercent;
  final int lateCount;
  final int achievementPoints;
  final int violationPoints;
  final String gpa;
  final String competencyPredicate;
  final bool isPresentToday;

  String get switcherLabel => '$name • $rombel $unitLabel';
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
  bool isUnread;
  final String? counselorName;
  final String? meetingSchedule;
  bool isBkConfirmed;
}

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.timestampWib,
    required this.isFromMe,
    this.isRead = false,
    this.isAutoIncoming = false,
  });

  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final String timestampWib;
  final bool isFromMe;
  bool isRead;
  final bool isAutoIncoming;
}

class ChatThread {
  ChatThread({
    required this.id,
    required this.name,
    required this.roleLabel,
    required this.initials,
    required this.filterGroup,
    required this.isOnline,
    required this.messages,
  });

  final String id;
  final String name;
  final String roleLabel;
  final String initials;
  final ChatFilter filterGroup;
  final bool isOnline;
  final List<ChatMessage> messages;

  ChatMessage? get lastMessage => messages.isEmpty ? null : messages.last;

  int get unreadCount =>
      messages.where((m) => !m.isFromMe && !m.isRead).length;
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

class PermissionRequest {
  PermissionRequest({
    required this.id,
    required this.type,
    required this.dateRange,
    required this.reason,
    required this.attachmentName,
    required this.statusStep,
    required this.statusLabel,
    required this.submittedAtWib,
  });

  final String id;
  final String type;
  final String dateRange;
  final String reason;
  final String attachmentName;
  final int statusStep; // 0: Dikirim, 1: Ditinjau Wali Kelas, 2: Disetujui
  final String statusLabel;
  final String submittedAtWib;
}

class SubjectGrade {
  const SubjectGrade({
    required this.subject,
    required this.teacher,
    required this.formatif,
    required this.praktik,
    required this.uts,
    required this.uas,
    required this.finalScore,
    required this.predicate,
  });

  final String subject;
  final String teacher;
  final int formatif;
  final int praktik;
  final int uts;
  final int uas;
  final double finalScore;
  final String predicate;
}

class ScheduleItem {
  const ScheduleItem({
    required this.day,
    required this.timeRange,
    required this.subject,
    required this.room,
    required this.teacher,
  });

  final String day;
  final String timeRange;
  final String subject;
  final String room;
  final String teacher;
}

class AcademicEvent {
  const AcademicEvent({
    required this.title,
    required this.dateRange,
    required this.category,
    required this.location,
  });

  final String title;
  final String dateRange;
  final String category;
  final String location;
}

class BkStudentRisk {
  BkStudentRisk({
    required this.nisn,
    required this.name,
    required this.rombel,
    required this.unitGroup,
    required this.hCount,
    required this.tCount,
    required this.iCount,
    required this.sCount,
    required this.aCount,
    required this.consecutiveAlphaDays,
    required this.isCritical,
    this.followedUp = false,
  });

  final String nisn;
  final String name;
  final String rombel;
  final String unitGroup; // PPLG Putra, PPLG Putri, TBS Putri
  final int hCount;
  final int tCount;
  final int iCount;
  final int sCount;
  final int aCount;
  final int consecutiveAlphaDays;
  final bool isCritical;
  bool followedUp;
}

class JournalStudentEntry {
  JournalStudentEntry({
    required this.nisn,
    required this.name,
    required this.gateStatus,
    required this.meetingStatus,
  });

  final String nisn;
  final String name;
  final String gateStatus;
  String meetingStatus; // H, I, S, A
}

extension AttendanceStatusStyle on AttendanceStatus {
  String get label => switch (this) {
        AttendanceStatus.hadir => 'Hadir',
        AttendanceStatus.terlambat => 'Terlambat',
        AttendanceStatus.izin => 'Izin',
        AttendanceStatus.sakit => 'Sakit',
        AttendanceStatus.alpa => 'Alpa',
      };

  Color get color => switch (this) {
        AttendanceStatus.hadir => AppColors.stripeEmerald,
        AttendanceStatus.terlambat => AppColors.stripeAmber,
        AttendanceStatus.izin => AppColors.stripeBlue,
        AttendanceStatus.sakit => AppColors.stripeBlue,
        AttendanceStatus.alpa => AppColors.stripeRose,
      };

  Color get background => switch (this) {
        AttendanceStatus.hadir => AppColors.semanticPresentBg,
        AttendanceStatus.terlambat => AppColors.semanticLateBg,
        AttendanceStatus.izin => AppColors.semanticInfoBg,
        AttendanceStatus.sakit => AppColors.semanticInfoBg,
        AttendanceStatus.alpa => AppColors.semanticAbsentBg,
      };
}
