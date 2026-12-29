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

String _normalizeGender(Object? raw, {Object? unit}) {
  final clean = (raw ?? '').toString().trim().toUpperCase();
  if (clean == 'P' ||
      clean == 'FEMALE' ||
      clean == 'PEREMPUAN' ||
      clean == 'WANITA' ||
      clean == 'PUTRI') {
    return 'P';
  }
  if (clean == 'L' ||
      clean == 'MALE' ||
      clean == 'LAKI-LAKI' ||
      clean == 'PRIA' ||
      clean == 'PUTRA') {
    return 'L';
  }
  final unitStr = (unit ?? '').toString().trim().toLowerCase();
  return unitStr == 'putri' ? 'P' : 'L';
}

String _normalizeIsoDate(Object? raw) {
  final s = (raw ?? '').toString().trim();
  if (s.isEmpty || s == '-') return '';
  if (s.contains('T')) return s.split('T').first;
  if (s.contains(' ')) return s.split(' ').first;
  return s;
}

String _normalizeReligion(Object? raw) {
  switch ((raw ?? '').toString().trim().toLowerCase()) {
    case 'kristen':
    case 'protestan':
      return 'Kristen';
    case 'katolik':
      return 'Katolik';
    case 'hindu':
      return 'Hindu';
    case 'buddha':
    case 'budha':
      return 'Buddha';
    case 'konghucu':
      return 'Konghucu';
    default:
      return 'Islam';
  }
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
    this.birthPlaceDate = '-',
    this.birthPlace = '',
    this.birthDate = '',
    this.gender = 'L',
    this.religion = 'Islam',
    this.phone = '',
    this.address = '',
    this.guardianName = '',
    this.guardianRelation = 'Ayah Kandung',
    this.guardianJob = '',
    this.guardianPhone = '',
    this.ssoAccount = '',
    this.berlakuSd = '-',
    this.institutionName = 'SMK Al-Mujtama\'',
    this.institutionAddress = 'Pamekasan, Jawa Timur',
    this.photoAsset = 'assets/images/santri_abdullah.jpg',
    this.photoUrl,
  });

  factory StudentProfile.empty() => const StudentProfile(
        nisn: '-',
        name: '-',
        shortName: '-',
        rombel: '-',
        unitLabel: '-',
        jurusan: '-',
        jurusanCode: '-',
        rfidUid: '-',
        academicYear: '-',
        semester: '-',
        todayStatus: 'Memuat...',
        todayTimeWib: '--:--:-- WIB',
        gateName: '-',
        homeroomTeacher: '-',
        bkCounselor: '-',
        attendancePercent: '-',
        presentDaysCount: 0,
        effectiveDaysCount: 0,
        lateCount: 0,
        absentCount: 0,
        achievementPoints: 0,
        violationPoints: 0,
        gpa: '-',
        competencyPredicate: '-',
        isPresentToday: false,
      );

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    final fullName = (json['name'] ?? '-').toString();
    final parts = fullName.trim().split(RegExp(r'\s+'));
    final fallbackShort = parts.isNotEmpty ? parts.last : fullName;
    final rawPhotoUrl = json['photo_url']?.toString().trim();

    return StudentProfile(
      nisn: (json['nisn'] ?? '-').toString(),
      name: fullName,
      shortName: (json['short_name'] ?? fallbackShort).toString(),
      rombel: (json['rombel'] ?? '-').toString(),
      unitLabel: (json['unit_label'] ?? '-').toString(),
      jurusan: (json['jurusan'] ?? '-').toString(),
      jurusanCode: (json['jurusan_code'] ?? '-').toString(),
      rfidUid: (json['rfid_uid'] ?? '-').toString(),
      academicYear: (json['academic_year'] ?? '-').toString(),
      semester: (json['semester'] ?? '-').toString(),
      todayStatus: (json['today_status'] ?? 'Belum Tap Gerbang').toString(),
      todayTimeWib: (json['today_time_wib'] ?? '--:--:-- WIB').toString(),
      gateName: (json['gate_name'] ?? '-').toString(),
      homeroomTeacher: (json['homeroom_teacher'] ?? '-').toString(),
      bkCounselor: (json['bk_counselor'] ?? '-').toString(),
      attendancePercent: (json['attendance_percent'] ?? '-').toString(),
      presentDaysCount: _asInt(json['present_days_count']),
      effectiveDaysCount: _asInt(json['effective_days_count']),
      lateCount: _asInt(json['late_count']),
      absentCount: _asInt(json['absent_count']),
      achievementPoints: _asInt(json['achievement_points']),
      violationPoints: _asInt(json['violation_points']),
      gpa: (json['gpa'] ?? '-').toString(),
      competencyPredicate:
          (json['competency_predicate'] ?? '-').toString(),
      isPresentToday: json['is_present_today'] == true,
      birthPlaceDate: (json['birth_place_date'] ?? '-').toString(),
      birthPlace: (json['birth_place'] ?? '').toString(),
      birthDate: _normalizeIsoDate(json['birth_date']),
      gender: _normalizeGender(json['gender'], unit: json['unit_label']),
      religion: _normalizeReligion(json['religion']),
      phone: (json['phone'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      guardianName: (json['guardian_name'] ?? '').toString(),
      guardianRelation: (json['guardian_relation'] ?? 'Ayah Kandung').toString(),
      guardianJob: (json['guardian_job'] ?? '').toString(),
      guardianPhone: (json['guardian_phone'] ?? '').toString(),
      ssoAccount: (json['sso_account'] ?? '').toString(),
      berlakuSd: (json['berlaku_sd'] ?? '-').toString(),
      institutionName:
          (json['institution_name'] ?? 'SMK Al-Mujtama\'').toString(),
      institutionAddress:
          (json['institution_address'] ?? 'Pamekasan, Jawa Timur').toString(),
      photoUrl: (rawPhotoUrl != null && rawPhotoUrl.isNotEmpty)
          ? rawPhotoUrl
          : null,
    );
  }

  StudentProfile copyWithBiodata(Map<String, dynamic> profile) {
    final rawPhoto = profile['photo_url']?.toString().trim();
    final fullName = (profile['full_name'] ?? '').toString().trim();
    final bp = (profile['birth_place'] ?? '').toString().trim();
    final bd = _normalizeIsoDate(profile['birth_date']);
    final bpd = (bp.isNotEmpty || bd.isNotEmpty)
        ? '${bp.isNotEmpty ? bp : '-'}, ${bd.isNotEmpty ? bd : '-'}'
        : birthPlaceDate;
    return StudentProfile(
      nisn: nisn,
      name: fullName.isNotEmpty ? fullName : name,
      shortName: shortName,
      rombel: (profile['class_name'] ?? '').toString().trim().isNotEmpty &&
              (profile['class_name'] ?? '').toString().trim() != '-'
          ? profile['class_name'].toString().trim()
          : rombel,
      unitLabel: (profile['unit_placement'] ?? '').toString().trim().isNotEmpty
          ? profile['unit_placement'].toString().trim()
          : unitLabel,
      jurusan: (profile['major_name'] ?? '').toString().trim().isNotEmpty &&
              (profile['major_name'] ?? '').toString().trim() != '-'
          ? profile['major_name'].toString().trim()
          : jurusan,
      jurusanCode: jurusanCode,
      rfidUid: (profile['rfid_uid'] ?? '').toString().trim().isNotEmpty
          ? profile['rfid_uid'].toString().trim()
          : rfidUid,
      academicYear: academicYear,
      semester: semester,
      todayStatus: todayStatus,
      todayTimeWib: todayTimeWib,
      gateName: gateName,
      homeroomTeacher: homeroomTeacher,
      bkCounselor: bkCounselor,
      attendancePercent: attendancePercent,
      presentDaysCount: presentDaysCount,
      effectiveDaysCount: effectiveDaysCount,
      lateCount: lateCount,
      absentCount: absentCount,
      achievementPoints: achievementPoints,
      violationPoints: violationPoints,
      gpa: gpa,
      competencyPredicate: competencyPredicate,
      isPresentToday: isPresentToday,
      birthPlaceDate: bpd,
      birthPlace: bp,
      birthDate: bd,
      gender: _normalizeGender(profile['gender'], unit: profile['unit_placement']),
      religion: _normalizeReligion(profile['religion']),
      phone: (profile['phone'] ?? '').toString(),
      address: (profile['address'] ?? '').toString(),
      guardianName: (profile['guardian_name'] ?? '').toString(),
      guardianRelation: (profile['guardian_relation'] ?? '').toString().isNotEmpty
          ? profile['guardian_relation'].toString()
          : guardianRelation,
      guardianJob: (profile['guardian_job'] ?? '').toString(),
      guardianPhone: (profile['guardian_phone'] ?? '').toString(),
      ssoAccount: (profile['sso_account'] ?? ssoAccount).toString(),
      berlakuSd: berlakuSd,
      institutionName: institutionName,
      institutionAddress: institutionAddress,
      photoAsset: photoAsset,
      photoUrl: (rawPhoto != null && rawPhoto.isNotEmpty) ? rawPhoto : photoUrl,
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
  final String birthPlace;
  final String birthDate;
  final String gender;
  final String religion;
  final String phone;
  final String address;
  final String guardianName;
  final String guardianRelation;
  final String guardianJob;
  final String guardianPhone;
  final String ssoAccount;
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

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'timestamp_wib': timestampWib,
        'is_from_user': isFromUser,
      };

  factory AgentMessage.fromJson(Map<String, dynamic> json) {
    return AgentMessage(
      id: (json['id'] ?? '').toString(),
      text: (json['text'] ?? '').toString(),
      timestampWib: (json['timestamp_wib'] ?? '').toString(),
      isFromUser: json['is_from_user'] == true,
    );
  }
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
    this.isPending = false,
  });

  final String subject;
  final String teacher;
  final String meetingCode;
  final String timeRangeWib;
  final AttendanceStatus status;
  final String topic;
  final bool isPending;

  factory SubjectAttendanceLog.fromJson(Map<String, dynamic> json) {
    final rawStatus = (json['status'] ?? '').toString().trim().toLowerCase();
    return SubjectAttendanceLog(
      subject: (json['subject'] ?? 'Mata Pelajaran').toString(),
      teacher: (json['teacher'] ?? 'Guru Pengampu').toString(),
      meetingCode: (json['meeting_code'] ?? 'TM-01').toString(),
      timeRangeWib: (json['time_range_wib'] ?? '-').toString(),
      status: parseAttendanceStatus(rawStatus),
      topic: (json['topic'] ?? '-').toString(),
      isPending: rawStatus == 'belum',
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
    this.attachmentUrl,
    this.attachmentIsImage = false,
    required this.statusLabel,
    required this.currentStep,
    required this.submittedAt,
  });

  final String id;
  final String type;
  final String dateRange;
  final String reason;
  final String attachmentName;
  final String? attachmentUrl;
  final bool attachmentIsImage;
  final String statusLabel;
  final int currentStep; // 0: Diajukan, 1: Wali Kelas, 2: Disetujui BK
  final String submittedAt;

  factory PermissionRequest.fromJson(Map<String, dynamic> json) {
    final rawName = (json['attachment_name'] ?? '').toString().trim();
    final rawUrl = json['attachment_url']?.toString().trim();
    return PermissionRequest(
      id: (json['id'] ?? 'PRM').toString(),
      type: (json['type'] ?? 'Izin').toString(),
      dateRange: (json['date_range'] ?? '-').toString(),
      reason: (json['reason'] ?? '-').toString(),
      attachmentName: rawName,
      attachmentUrl: (rawUrl != null && rawUrl.isNotEmpty) ? rawUrl : null,
      attachmentIsImage: json['attachment_is_image'] == true,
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

class TeacherProfile {
  const TeacherProfile({
    required this.nip,
    required this.name,
    this.gender = 'L',
    required this.unit,
    required this.mainSubject,
    required this.roleTitle,
    required this.education,
    required this.employmentStatus,
    required this.phone,
    required this.address,
    required this.birthPlace,
    required this.birthDate,
    required this.ssoAccount,
    required this.rfidUid,
    required this.todayStatus,
    required this.todayTimeWib,
    this.photoUrl,
  });

  factory TeacherProfile.empty() => const TeacherProfile(
        nip: '-',
        name: '-',
        unit: '-',
        mainSubject: '-',
        roleTitle: 'Guru Pengampu',
        education: '-',
        employmentStatus: '-',
        phone: '',
        address: '',
        birthPlace: '',
        birthDate: '',
        ssoAccount: '',
        rfidUid: '-',
        todayStatus: 'Belum Tap Gerbang',
        todayTimeWib: '--:--:-- WIB',
      );

  factory TeacherProfile.fromJson(Map<String, dynamic> json) {
    final rawPhotoUrl = json['photo_url']?.toString().trim();
    return TeacherProfile(
      nip: (json['nip'] ?? '-').toString(),
      name: (json['name'] ?? '-').toString(),
      gender: _normalizeGender(json['gender'], unit: json['unit']),
      unit: (json['unit'] ?? '-').toString(),
      mainSubject: (json['main_subject'] ?? '-').toString(),
      roleTitle: (json['role_title'] ?? 'Guru Pengampu').toString(),
      education: (json['education'] ?? '-').toString(),
      employmentStatus: (json['employment_status'] ?? '-').toString(),
      phone: (json['phone'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      birthPlace: (json['birth_place'] ?? '').toString(),
      birthDate: _normalizeIsoDate(json['birth_date']),
      ssoAccount: (json['sso_account'] ?? '').toString(),
      rfidUid: (json['rfid_uid'] ?? 'BELUM-TAUT').toString(),
      todayStatus: (json['today_status'] ?? 'Belum Tap Gerbang').toString(),
      todayTimeWib: (json['today_time_wib'] ?? '--:--:-- WIB').toString(),
      photoUrl:
          (rawPhotoUrl != null && rawPhotoUrl.isNotEmpty) ? rawPhotoUrl : null,
    );
  }

  TeacherProfile copyWithBiodata(Map<String, dynamic> profile) {
    final rawPhoto = profile['photo_url']?.toString().trim();
    final fullName = (profile['full_name'] ?? '').toString().trim();
    return TeacherProfile(
      nip: nip,
      name: fullName.isNotEmpty ? fullName : name,
      gender: _normalizeGender(profile['gender'], unit: profile['unit_placement']),
      unit: (profile['unit_placement'] ?? '').toString().trim().isNotEmpty
          ? profile['unit_placement'].toString().trim()
          : unit,
      mainSubject: (profile['main_subject'] ?? '').toString().trim().isNotEmpty
          ? profile['main_subject'].toString().trim()
          : mainSubject,
      roleTitle: (profile['role_title'] ?? '').toString().trim().isNotEmpty
          ? profile['role_title'].toString().trim()
          : roleTitle,
      education: (profile['education'] ?? '').toString(),
      employmentStatus:
          (profile['employment_status'] ?? employmentStatus).toString(),
      phone: (profile['phone'] ?? '').toString(),
      address: (profile['address'] ?? '').toString(),
      birthPlace: (profile['birth_place'] ?? '').toString(),
      birthDate: _normalizeIsoDate(profile['birth_date']),
      ssoAccount: (profile['sso_account'] ?? ssoAccount).toString(),
      rfidUid: (profile['rfid_uid'] ?? rfidUid).toString(),
      todayStatus: todayStatus,
      todayTimeWib: todayTimeWib,
      photoUrl: (rawPhoto != null && rawPhoto.isNotEmpty) ? rawPhoto : photoUrl,
    );
  }

  final String nip;
  final String name;
  final String gender;
  final String unit;
  final String mainSubject;
  final String roleTitle;
  final String education;
  final String employmentStatus;
  final String phone;
  final String address;
  final String birthPlace;
  final String birthDate;
  final String ssoAccount;
  final String rfidUid;
  final String todayStatus;
  final String todayTimeWib;
  final String? photoUrl;
}

class JournalLabelItem {
  const JournalLabelItem({
    required this.id,
    required this.name,
    required this.severity,
  });

  factory JournalLabelItem.fromJson(Map<String, dynamic> json) =>
      JournalLabelItem(
        id: _asInt(json['id']),
        name: (json['name'] ?? '').toString(),
        severity: (json['severity'] ?? 'warning').toString(),
      );

  final int id;
  final String name;
  final String severity;
}

class TeacherScheduleRecord {
  const TeacherScheduleRecord({
    required this.id,
    required this.subjectCode,
    required this.subjectName,
    required this.className,
    required this.campusUnit,
    required this.dayName,
    required this.timeRange,
    required this.roomName,
    required this.meetingsCount,
  });

  factory TeacherScheduleRecord.fromJson(Map<String, dynamic> json) =>
      TeacherScheduleRecord(
        id: _asInt(json['id']),
        subjectCode: (json['subject_code'] ?? '').toString(),
        subjectName: (json['subject_name'] ?? 'Mata Pelajaran').toString(),
        className: (json['class_name'] ?? '-').toString(),
        campusUnit: (json['campus_unit'] ?? '-').toString(),
        dayName: (json['day_name'] ?? '-').toString(),
        timeRange: (json['time_range'] ?? '-').toString(),
        roomName: (json['room_name'] ?? '-').toString(),
        meetingsCount: _asInt(json['meetings_count']),
      );

  final int id;
  final String subjectCode;
  final String subjectName;
  final String className;
  final String campusUnit;
  final String dayName;
  final String timeRange;
  final String roomName;
  final int meetingsCount;
}

class PortalCapabilities {
  const PortalCapabilities({
    required this.role,
    required this.roleLabel,
    required this.roleBadges,
    required this.canViewTeachingJournals,
    required this.canViewLabelRecap,
    required this.canViewGateAttendance,
    required this.canViewSchoolAnalytics,
    required this.canViewLiveGateFeed,
    required this.canManagePermits,
    required this.canEditBiodata,
  });

  factory PortalCapabilities.studentDefault() => const PortalCapabilities(
        role: 'student',
        roleLabel: 'Siswa / Wali Santri',
        roleBadges: ['Siswa / Wali'],
        canViewTeachingJournals: false,
        canViewLabelRecap: false,
        canViewGateAttendance: true,
        canViewSchoolAnalytics: false,
        canViewLiveGateFeed: false,
        canManagePermits: false,
        canEditBiodata: true,
      );

  factory PortalCapabilities.forRole(String role) {
    final clean = role.trim().toLowerCase();
    return switch (clean) {
      'teacher' => const PortalCapabilities(
          role: 'teacher',
          roleLabel: 'Guru & Pendidik',
          roleBadges: ['Guru Pengampu'],
          canViewTeachingJournals: true,
          canViewLabelRecap: true,
          canViewGateAttendance: true,
          canViewSchoolAnalytics: false,
          canViewLiveGateFeed: false,
          canManagePermits: false,
          canEditBiodata: true,
        ),
      'staff' => const PortalCapabilities(
          role: 'staff',
          roleLabel: 'Staf & Tendik',
          roleBadges: ['Staf Kependidikan'],
          canViewTeachingJournals: false,
          canViewLabelRecap: false,
          canViewGateAttendance: true,
          canViewSchoolAnalytics: true,
          canViewLiveGateFeed: true,
          canManagePermits: true,
          canEditBiodata: true,
        ),
      'admin' => const PortalCapabilities(
          role: 'admin',
          roleLabel: 'Administrator Pusat',
          roleBadges: ['Administrator Pusat'],
          canViewTeachingJournals: true,
          canViewLabelRecap: true,
          canViewGateAttendance: false,
          canViewSchoolAnalytics: true,
          canViewLiveGateFeed: true,
          canManagePermits: true,
          canEditBiodata: true,
        ),
      _ => PortalCapabilities.studentDefault(),
    };
  }

  factory PortalCapabilities.fromJson(
    Map<String, dynamic> json, {
    String fallbackRole = 'student',
  }) {
    final resolvedRole =
        (json['role'] ?? fallbackRole).toString().trim().toLowerCase();
    final defaults = PortalCapabilities.forRole(resolvedRole);
    final rawBadges = (json['role_badges'] as List? ?? const [])
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();

    bool flag(String key, bool fallback) {
      if (!json.containsKey(key)) return fallback;
      return json[key] == true;
    }

    final rawLabel = (json['role_label'] ?? '').toString().trim();

    return PortalCapabilities(
      role: resolvedRole,
      roleLabel: rawLabel.isNotEmpty ? rawLabel : defaults.roleLabel,
      roleBadges: rawBadges.isNotEmpty ? rawBadges : defaults.roleBadges,
      canViewTeachingJournals: flag(
        'can_view_teaching_journals',
        defaults.canViewTeachingJournals,
      ),
      canViewLabelRecap: flag(
        'can_view_label_recap',
        defaults.canViewLabelRecap,
      ),
      canViewGateAttendance: flag(
        'can_view_gate_attendance',
        defaults.canViewGateAttendance,
      ),
      canViewSchoolAnalytics: flag(
        'can_view_school_analytics',
        defaults.canViewSchoolAnalytics,
      ),
      canViewLiveGateFeed: flag(
        'can_view_live_gate_feed',
        defaults.canViewLiveGateFeed,
      ),
      canManagePermits: flag(
        'can_manage_permits',
        defaults.canManagePermits,
      ),
      canEditBiodata: flag(
        'can_edit_biodata',
        defaults.canEditBiodata,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'role': role,
        'role_label': roleLabel,
        'role_badges': roleBadges,
        'can_view_teaching_journals': canViewTeachingJournals,
        'can_view_label_recap': canViewLabelRecap,
        'can_view_gate_attendance': canViewGateAttendance,
        'can_view_school_analytics': canViewSchoolAnalytics,
        'can_view_live_gate_feed': canViewLiveGateFeed,
        'can_manage_permits': canManagePermits,
        'can_edit_biodata': canEditBiodata,
      };

  final String role;
  final String roleLabel;
  final List<String> roleBadges;
  final bool canViewTeachingJournals;
  final bool canViewLabelRecap;
  final bool canViewGateAttendance;
  final bool canViewSchoolAnalytics;
  final bool canViewLiveGateFeed;
  final bool canManagePermits;
  final bool canEditBiodata;
}

class SchoolOperationsSummary {
  const SchoolOperationsSummary({
    required this.totalStudents,
    required this.presentStudentsToday,
    required this.lateStudentsToday,
    required this.totalTeachers,
    required this.presentTeachersToday,
    required this.totalStaff,
    required this.activeClasses,
    required this.pendingPermits,
    required this.approvedPermits,
    required this.totalTapsToday,
    required this.activeGates,
    required this.checkInWindow,
    required this.academicYear,
    required this.semester,
    required this.institutionName,
  });

  factory SchoolOperationsSummary.fromJson(Map<String, dynamic> json) {
    return SchoolOperationsSummary(
      totalStudents: _asInt(json['total_students']),
      presentStudentsToday: _asInt(json['present_students_today']),
      lateStudentsToday: _asInt(json['late_students_today']),
      totalTeachers: _asInt(json['total_teachers']),
      presentTeachersToday: _asInt(json['present_teachers_today']),
      totalStaff: _asInt(json['total_staff']),
      activeClasses: _asInt(json['active_classes']),
      pendingPermits: _asInt(json['pending_permits']),
      approvedPermits: _asInt(json['approved_permits']),
      totalTapsToday: _asInt(json['total_taps_today']),
      activeGates: _asInt(json['active_gates']),
      checkInWindow: (json['check_in_window'] ?? '06:30 – 07:15 WIB').toString(),
      academicYear: (json['academic_year'] ?? '2026/2027').toString(),
      semester: (json['semester'] ?? 'Ganjil').toString(),
      institutionName:
          (json['institution_name'] ?? 'SMK Al-Mujtama\'').toString(),
    );
  }

  final int totalStudents;
  final int presentStudentsToday;
  final int lateStudentsToday;
  final int totalTeachers;
  final int presentTeachersToday;
  final int totalStaff;
  final int activeClasses;
  final int pendingPermits;
  final int approvedPermits;
  final int totalTapsToday;
  final int activeGates;
  final String checkInWindow;
  final String academicYear;
  final String semester;
  final String institutionName;
}

class LiveGateEventItem {
  const LiveGateEventItem({
    required this.id,
    required this.personName,
    required this.personTypeLabel,
    required this.unitOrClass,
    required this.deviceName,
    required this.eventType,
    required this.validationStatus,
    required this.timeWib,
    required this.dateLabel,
  });

  factory LiveGateEventItem.fromJson(Map<String, dynamic> json) {
    return LiveGateEventItem(
      id: _asInt(json['id']),
      personName: (json['person_name'] ?? 'Civitas SMK').toString(),
      personTypeLabel: (json['person_type_label'] ?? 'Civitas').toString(),
      unitOrClass: (json['unit_or_class'] ?? '-').toString(),
      deviceName: (json['device_name'] ?? 'Gerbang Utama').toString(),
      eventType: (json['event_type'] ?? 'Masuk').toString(),
      validationStatus: (json['validation_status'] ?? 'VALID').toString(),
      timeWib: (json['time_wib'] ?? '--:-- WIB').toString(),
      dateLabel: (json['date_label'] ?? '-').toString(),
    );
  }

  final int id;
  final String personName;
  final String personTypeLabel;
  final String unitOrClass;
  final String deviceName;
  final String eventType;
  final String validationStatus;
  final String timeWib;
  final String dateLabel;
}

class StaffPermitQueueItem {
  const StaffPermitQueueItem({
    required this.id,
    required this.code,
    required this.studentName,
    required this.className,
    required this.typeName,
    required this.dateRange,
    required this.reason,
    required this.status,
    required this.attachmentName,
    this.attachmentUrl,
    this.attachmentIsImage = false,
  });

  factory StaffPermitQueueItem.fromJson(Map<String, dynamic> json) {
    final rawUrl = json['attachment_url']?.toString().trim();
    return StaffPermitQueueItem(
      id: _asInt(json['id']),
      code: (json['code'] ?? 'PRZ').toString(),
      studentName: (json['student_name'] ?? 'Siswa').toString(),
      className: (json['class_name'] ?? '-').toString(),
      typeName: (json['type_name'] ?? 'Izin').toString(),
      dateRange: (json['date_range'] ?? '-').toString(),
      reason: (json['reason'] ?? '-').toString(),
      status: (json['status'] ?? 'SUBMITTED').toString().toUpperCase(),
      attachmentName: (json['attachment_name'] ?? '').toString().trim(),
      attachmentUrl: (rawUrl != null && rawUrl.isNotEmpty) ? rawUrl : null,
      attachmentIsImage: json['attachment_is_image'] == true,
    );
  }

  final int id;
  final String code;
  final String studentName;
  final String className;
  final String typeName;
  final String dateRange;
  final String reason;
  final String status;
  final String attachmentName;
  final String? attachmentUrl;
  final bool attachmentIsImage;
}

class OperationsProfile {
  const OperationsProfile({
    required this.id,
    required this.nip,
    required this.name,
    required this.email,
    required this.username,
    required this.gender,
    required this.unit,
    required this.roleLabel,
    required this.positionTitle,
    required this.workUnit,
    required this.campusLocation,
    required this.phone,
    required this.address,
    required this.birthPlace,
    required this.birthDate,
    required this.education,
    required this.rfidUid,
    required this.todayStatus,
    required this.todayTimeWib,
    required this.hasPersonRecord,
    this.photoUrl,
  });

  factory OperationsProfile.empty() => const OperationsProfile(
        id: 0,
        nip: '-',
        name: '-',
        email: '',
        username: '',
        gender: 'L',
        unit: 'Semua Unit',
        roleLabel: 'Operasional Sekolah',
        positionTitle: 'Administrator',
        workUnit: 'Manajemen Pusat',
        campusLocation: 'SMK Al-Mujtama\'',
        phone: '',
        address: '',
        birthPlace: '',
        birthDate: '',
        education: '',
        rfidUid: '-',
        todayStatus: 'Aktif Online',
        todayTimeWib: '--:--:-- WIB',
        hasPersonRecord: false,
      );

  factory OperationsProfile.fromJson(Map<String, dynamic> json) {
    final rawPhoto = json['photo_url']?.toString().trim();
    return OperationsProfile(
      id: _asInt(json['id']),
      nip: (json['nip'] ?? '-').toString(),
      name: (json['name'] ?? '-').toString(),
      email: (json['email'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      gender: _normalizeGender(json['gender'], unit: json['unit']),
      unit: (json['unit'] ?? 'Semua Unit').toString(),
      roleLabel: (json['role_label'] ?? 'Operasional Sekolah').toString(),
      positionTitle: (json['position_title'] ?? 'Staf / Admin').toString(),
      workUnit: (json['work_unit'] ?? 'Tata Usaha & Manajemen').toString(),
      campusLocation: (json['campus_location'] ?? 'Semua Unit SMK').toString(),
      phone: (json['phone'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      birthPlace: (json['birth_place'] ?? '').toString(),
      birthDate: _normalizeIsoDate(json['birth_date']),
      education: (json['education'] ?? '').toString(),
      rfidUid: (json['rfid_uid'] ?? '-').toString(),
      todayStatus: (json['today_status'] ?? 'Aktif Online').toString(),
      todayTimeWib: (json['today_time_wib'] ?? '--:--:-- WIB').toString(),
      hasPersonRecord: json['has_person_record'] == true,
      photoUrl: (rawPhoto != null && rawPhoto.isNotEmpty) ? rawPhoto : null,
    );
  }

  OperationsProfile copyWithBiodata(Map<String, dynamic> profile) {
    final rawPhoto = profile['photo_url']?.toString().trim();
    final fullName = (profile['full_name'] ?? '').toString().trim();
    return OperationsProfile(
      id: id,
      nip: (profile['identity_number'] ?? nip).toString(),
      name: fullName.isNotEmpty ? fullName : name,
      email: (profile['sso_account'] ?? email).toString(),
      username: username,
      gender: _normalizeGender(profile['gender'], unit: profile['unit_placement']),
      unit: (profile['unit_placement'] ?? '').toString().trim().isNotEmpty
          ? profile['unit_placement'].toString().trim()
          : unit,
      roleLabel: (profile['role_label'] ?? roleLabel).toString(),
      positionTitle: (profile['role_title'] ?? '').toString().trim().isNotEmpty
          ? profile['role_title'].toString().trim()
          : positionTitle,
      workUnit: (profile['main_subject'] ?? '').toString().trim().isNotEmpty
          ? profile['main_subject'].toString().trim()
          : workUnit,
      campusLocation: campusLocation,
      phone: (profile['phone'] ?? '').toString(),
      address: (profile['address'] ?? '').toString(),
      birthPlace: (profile['birth_place'] ?? '').toString(),
      birthDate: _normalizeIsoDate(profile['birth_date']),
      education: (profile['education'] ?? '').toString(),
      rfidUid: (profile['rfid_uid'] ?? rfidUid).toString(),
      todayStatus: todayStatus,
      todayTimeWib: todayTimeWib,
      hasPersonRecord: hasPersonRecord,
      photoUrl: (rawPhoto != null && rawPhoto.isNotEmpty) ? rawPhoto : photoUrl,
    );
  }

  final int id;
  final String nip;
  final String name;
  final String email;
  final String username;
  final String gender;
  final String unit;
  final String roleLabel;
  final String positionTitle;
  final String workUnit;
  final String campusLocation;
  final String phone;
  final String address;
  final String birthPlace;
  final String birthDate;
  final String education;
  final String rfidUid;
  final String todayStatus;
  final String todayTimeWib;
  final bool hasPersonRecord;
  final String? photoUrl;
}
