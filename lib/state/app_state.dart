import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/services/smk_api_service.dart';

/// State utama Portal Wali Siswa SMK Al-Mujtama' (sinkron dengan skema data smk-pro).
class AppState extends ChangeNotifier {
  AppState({
    bool initialAuthenticated = false,
    SmkApiService? apiService,
  })  : _isAuthenticated = initialAuthenticated,
        _apiService = apiService ?? SmkApiService() {
    _seedData();
  }

  final SmkApiService _apiService;
  String? _authToken;
  bool _isConnectedToBackend = false;
  String? _lastSyncError;

  bool _isAuthenticated;
  bool _isSigningIn = false;
  int _waliTabIndex = 0;
  int _agentSubTab = 0; // 0: Pesan Absen, 1: Amt Agent
  int _tabBeforeChatbot = 2;
  int _academicSubTab = 0; // 0: Nilai Rapor, 1: Jadwal, 2: Kalender

  bool _isLoading = false;
  bool _isOffline = false;
  String _lastSyncedAt = '08:14 WIB';

  // Preferensi pesan sistem sekolah
  bool _notifyOnTime = true;
  bool _notifyLate = true;
  bool _notifyAbsent = true;
  bool _notifyPermission = true;

  // Data siswa aktif sesuai CleanMasterSeeder smk-pro
  StudentProfile student = const StudentProfile(
    nisn: '0081234567',
    name: 'Alfiansyah',
    shortName: 'Alfian',
    rombel: 'XII RPL A',
    unitLabel: 'Putra',
    jurusan: 'Pengembangan Perangkat Lunak & Gim',
    jurusanCode: 'PPLG',
    rfidUid: 'RFID-SMK-001',
    academicYear: '2026/2027',
    semester: 'Ganjil',
    todayStatus: 'Hadir Tepat Waktu',
    todayTimeWib: '06:34:12 WIB',
    gateName: 'Gerbang Utama Putra #01',
    homeroomTeacher: 'Ahmad Fauzi, S.Kom., M.T.',
    bkCounselor: 'Siti Aminah, S.Pd.',
    attendancePercent: '96.8%',
    presentDaysCount: 20,
    effectiveDaysCount: 21,
    lateCount: 1,
    absentCount: 0,
    achievementPoints: 50,
    violationPoints: 0,
    gpa: '89.4',
    competencyPredicate: 'Kompeten Sangat Baik — PPLG',
    isPresentToday: true,
    birthPlaceDate: 'Pamekasan, 12 Mei 2008',
    berlakuSd: '06/2027',
    institutionName: 'SMK Al-Mujtama\'',
    institutionAddress: 'Pamekasan, Jawa Timur',
    photoAsset: 'assets/images/santri_abdullah.jpg',
  );

  late List<SchoolNotification> notifications;
  late List<AgentMessage> agentMessages;
  late List<PermissionRequest> permissions;
  List<PermissionTypeOption> permissionTypes = const [
    PermissionTypeOption(id: 1, code: 'SAKIT', name: 'Izin Sakit'),
    PermissionTypeOption(id: 2, code: 'IZIN', name: 'Izin Keluarga'),
    PermissionTypeOption(id: 3, code: 'DISPENSASI', name: 'Dispensasi Lomba / Dinas'),
  ];

  // Status kehadiran Desember 2026 untuk kalender presensi (libur Jumat di smk-pro)
  Map<int, AttendanceStatus> decemberCalendarStatuses = {
    1: AttendanceStatus.hadir,
    2: AttendanceStatus.hadir,
    3: AttendanceStatus.hadir,
    5: AttendanceStatus.terlambat,
    6: AttendanceStatus.hadir,
    7: AttendanceStatus.hadir,
    8: AttendanceStatus.hadir,
    9: AttendanceStatus.izin,
    10: AttendanceStatus.hadir,
    12: AttendanceStatus.hadir,
    13: AttendanceStatus.hadir,
    14: AttendanceStatus.hadir,
    15: AttendanceStatus.hadir,
    16: AttendanceStatus.hadir,
    17: AttendanceStatus.hadir,
  };

  // Log tap gerbang RFID (mengacu aturan AttendanceRule smk-pro 06:30-07:00 tepat waktu)
  List<GateAttendanceLog> gateLogs = const [
    GateAttendanceLog(
      dateLabel: 'Kamis, 17 Des 2026',
      dayNumber: 17,
      status: AttendanceStatus.hadir,
      tapInWib: '06:34:12 WIB',
      tapOutWib: '15:12:04 WIB',
      gateName: 'Gerbang Utama Putra #01',
      note: 'Tepat waktu sebelum batas 07:00 WIB',
    ),
    GateAttendanceLog(
      dateLabel: 'Rabu, 16 Des 2026',
      dayNumber: 16,
      status: AttendanceStatus.hadir,
      tapInWib: '06:41:08 WIB',
      tapOutWib: '15:10:22 WIB',
      gateName: 'Gerbang Utama Putra #01',
      note: 'Tepat waktu sebelum batas 07:00 WIB',
    ),
    GateAttendanceLog(
      dateLabel: 'Sabtu, 05 Des 2026',
      dayNumber: 5,
      status: AttendanceStatus.terlambat,
      tapInWib: '07:12:08 WIB',
      tapOutWib: '15:08:00 WIB',
      gateName: 'Gerbang Utama Putra #01',
      note: 'Terlambat +12 menit melewati batas 07:00 WIB',
    ),
    GateAttendanceLog(
      dateLabel: 'Rabu, 09 Des 2026',
      dayNumber: 9,
      status: AttendanceStatus.izin,
      tapInWib: '-',
      tapOutWib: '-',
      gateName: 'Perizinan Disetujui BK',
      note: 'Izin sakit 1 hari dengan surat keterangan dokter',
    ),
  ];

  // Log kehadiran per mata pelajaran dari Jurnal Mapel smk-pro
  List<SubjectAttendanceLog> subjectLogs = const [
    SubjectAttendanceLog(
      subject: 'Pemrograman Web & API',
      teacher: 'Ahmad Fauzi, S.Kom., M.T.',
      meetingCode: 'P12 / P16',
      timeRangeWib: '07:30 - 08:40 WIB',
      status: AttendanceStatus.hadir,
      topic: 'Integrasi REST API & Autentikasi Token',
    ),
    SubjectAttendanceLog(
      subject: 'Basis Data & SQL',
      teacher: 'Hendra Wijaya, S.T.',
      meetingCode: 'P11 / P16',
      timeRangeWib: '08:40 - 09:50 WIB',
      status: AttendanceStatus.hadir,
      topic: 'Relasi Tabel Akademik & Indeks PostgreSQL',
    ),
    SubjectAttendanceLog(
      subject: 'Pengembangan Gim & Mobile',
      teacher: 'Budi Santoso, S.Kom.',
      meetingCode: 'P12 / P16',
      timeRangeWib: '10:10 - 11:15 WIB',
      status: AttendanceStatus.hadir,
      topic: 'State Management & Desain UI Mobile',
    ),
  ];

  // Daftar Nilai Rapor sesuai Subject CleanMasterSeeder smk-pro
  List<SubjectGrade> reportGrades = const [
    SubjectGrade(
      subjectCode: 'PPLG-WEB',
      subject: 'Pemrograman Web & API',
      category: 'Kejuruan',
      teacher: 'Ahmad Fauzi, S.Kom., M.T.',
      formatif: 90,
      praktik: 94,
      uts: 88,
      uas: 91,
      semesterLabel: '2026/2027 Ganjil',
    ),
    SubjectGrade(
      subjectCode: 'PPLG-PBO',
      subject: 'Pemrograman Berorientasi Objek',
      category: 'Kejuruan',
      teacher: 'Rizky Pratama, S.Kom.',
      formatif: 87,
      praktik: 90,
      uts: 85,
      uas: 88,
      semesterLabel: '2026/2027 Ganjil',
    ),
    SubjectGrade(
      subjectCode: 'PPLG-DB',
      subject: 'Basis Data & SQL',
      category: 'Kejuruan',
      teacher: 'Hendra Wijaya, S.T.',
      formatif: 88,
      praktik: 92,
      uts: 86,
      uas: 89,
      semesterLabel: '2026/2027 Ganjil',
    ),
    SubjectGrade(
      subjectCode: 'PPLG-GIM',
      subject: 'Pengembangan Gim & Mobile',
      category: 'Kejuruan',
      teacher: 'Budi Santoso, S.Kom.',
      formatif: 91,
      praktik: 93,
      uts: 89,
      uas: 92,
      semesterLabel: '2026/2027 Ganjil',
    ),
    SubjectGrade(
      subjectCode: 'UMM-MTK',
      subject: 'Matematika Terapan',
      category: 'Umum',
      teacher: 'Siti Aminah, S.Pd.',
      formatif: 84,
      praktik: 85,
      uts: 82,
      uas: 86,
      semesterLabel: '2026/2027 Ganjil',
    ),
    SubjectGrade(
      subjectCode: 'UMM-PAI',
      subject: 'Pendidikan Agama & Budi Pekerti',
      category: 'Umum',
      teacher: 'Ust. Abdullah Hanif, S.Pd.I.',
      formatif: 92,
      praktik: 94,
      uts: 90,
      uas: 93,
      semesterLabel: '2026/2027 Ganjil',
    ),
    SubjectGrade(
      subjectCode: 'PPLG-UIUX',
      subject: 'Desain Antarmuka UI/UX',
      category: 'Kejuruan',
      teacher: 'Dewi Sartika, S.Sn.',
      formatif: 88,
      praktik: 90,
      uts: 86,
      uas: 89,
      semesterLabel: '2025/2026 Genap',
    ),
    SubjectGrade(
      subjectCode: 'UMM-BING',
      subject: 'Bahasa Inggris',
      category: 'Umum',
      teacher: 'Nurul Hidayati, S.Pd.',
      formatif: 85,
      praktik: 86,
      uts: 84,
      uas: 87,
      semesterLabel: '2025/2026 Genap',
    ),
  ];

  // Jadwal KBM 6 hari aktif (Sabtu-Kamis, Jumat libur default smk-pro)
  List<LessonScheduleItem> weeklySchedule = const [
    LessonScheduleItem(
      day: 'Sabtu',
      jpSlot: 'JP 1',
      timeRange: '07:30 - 08:40',
      subjectCode: 'PPLG-WEB',
      subject: 'Pemrograman Web & API',
      teacher: 'Ahmad Fauzi, S.Kom., M.T.',
      room: 'Lab PPLG 01',
    ),
    LessonScheduleItem(
      day: 'Sabtu',
      jpSlot: 'JP 2',
      timeRange: '08:40 - 09:50',
      subjectCode: 'PPLG-DB',
      subject: 'Basis Data & SQL',
      teacher: 'Hendra Wijaya, S.T.',
      room: 'Lab PPLG 01',
    ),
    LessonScheduleItem(
      day: 'Sabtu',
      jpSlot: 'JP 3',
      timeRange: '10:10 - 11:15',
      subjectCode: 'UMM-PAI',
      subject: 'Pendidikan Agama & Budi Pekerti',
      teacher: 'Ust. Abdullah Hanif, S.Pd.I.',
      room: 'Ruang XII RPL A',
    ),
    LessonScheduleItem(
      day: 'Ahad',
      jpSlot: 'JP 1',
      timeRange: '07:30 - 08:40',
      subjectCode: 'UMM-MTK',
      subject: 'Matematika Terapan',
      teacher: 'Siti Aminah, S.Pd.',
      room: 'Ruang XII RPL A',
    ),
    LessonScheduleItem(
      day: 'Ahad',
      jpSlot: 'JP 2',
      timeRange: '08:40 - 09:50',
      subjectCode: 'PPLG-PBO',
      subject: 'Pemrograman Berorientasi Objek',
      teacher: 'Rizky Pratama, S.Kom.',
      room: 'Lab PPLG 02',
    ),
    LessonScheduleItem(
      day: 'Senin',
      jpSlot: 'JP 1',
      timeRange: '07:30 - 08:40',
      subjectCode: 'PPLG-GIM',
      subject: 'Pengembangan Gim & Mobile',
      teacher: 'Budi Santoso, S.Kom.',
      room: 'Lab Mobile PPLG',
    ),
    LessonScheduleItem(
      day: 'Senin',
      jpSlot: 'JP 2',
      timeRange: '08:40 - 09:50',
      subjectCode: 'UMM-BING',
      subject: 'Bahasa Inggris',
      teacher: 'Nurul Hidayati, S.Pd.',
      room: 'Ruang XII RPL A',
    ),
    LessonScheduleItem(
      day: 'Selasa',
      jpSlot: 'JP 1',
      timeRange: '07:30 - 08:40',
      subjectCode: 'PPLG-UIUX',
      subject: 'Desain Antarmuka UI/UX',
      teacher: 'Dewi Sartika, S.Sn.',
      room: 'Lab Multimedia',
    ),
    LessonScheduleItem(
      day: 'Selasa',
      jpSlot: 'JP 2',
      timeRange: '08:40 - 09:50',
      subjectCode: 'UMM-BIND',
      subject: 'Bahasa Indonesia',
      teacher: 'Rahma Hidayati, S.Pd.',
      room: 'Ruang XII RPL A',
    ),
    LessonScheduleItem(
      day: 'Rabu',
      jpSlot: 'JP 1',
      timeRange: '07:30 - 08:40',
      subjectCode: 'PPLG-CLD',
      subject: 'Infrastruktur Cloud & DevOps',
      teacher: 'Ahmad Fauzi, S.Kom., M.T.',
      room: 'Lab Server',
    ),
    LessonScheduleItem(
      day: 'Rabu',
      jpSlot: 'JP 2',
      timeRange: '08:40 - 09:50',
      subjectCode: 'UMM-PKK',
      subject: 'Projek Kreatif & Kewirausahaan',
      teacher: 'Fajar Nugroho, S.E.',
      room: 'Workshop Bisnis',
    ),
    LessonScheduleItem(
      day: 'Kamis',
      jpSlot: 'JP 1',
      timeRange: '07:30 - 08:40',
      subjectCode: 'UMM-PJOK',
      subject: 'Pendidikan Jasmani & Olahraga',
      teacher: 'Darmawan, S.Pd.',
      room: 'Lapangan Putra',
    ),
    LessonScheduleItem(
      day: 'Kamis',
      jpSlot: 'JP 2',
      timeRange: '08:40 - 09:50',
      subjectCode: 'PPLG-WEB',
      subject: 'Pemrograman Web & API',
      teacher: 'Ahmad Fauzi, S.Kom., M.T.',
      room: 'Lab PPLG 01',
    ),
  ];

  // Agenda Kalender Akademik Desember 2026 (selaras kategori PKL, Ujian, Kegiatan, Libur di smk-pro)
  List<AcademicCalendarEvent> academicEvents = const [
    AcademicCalendarEvent(
      title: 'Penilaian Akhir Semester (PAS) Ganjil',
      dateRange: '7 - 12 Des 2026',
      startDay: 7,
      endDay: 12,
      category: 'Ujian',
      location: 'Seluruh Ruang Teori & Lab',
    ),
    AcademicCalendarEvent(
      title: 'Uji Kompetensi & Pameran Karya PPLG',
      dateRange: '15 - 16 Des 2026',
      startDay: 15,
      endDay: 16,
      category: 'Kegiatan',
      location: 'Aula SMK Al-Mujtama\'',
    ),
    AcademicCalendarEvent(
      title: 'Pembagian Rapor Semester Ganjil',
      dateRange: '19 Des 2026',
      startDay: 19,
      endDay: 19,
      category: 'Kegiatan',
      location: 'Ruang Kelas XII RPL A',
    ),
    AcademicCalendarEvent(
      title: 'Libur Akhir Semester Ganjil',
      dateRange: '21 - 31 Des 2026',
      startDay: 21,
      endDay: 31,
      category: 'Libur',
      location: 'Libur Akademik Sekolah',
    ),
    AcademicCalendarEvent(
      title: 'Persiapan PKL Industri Batch I',
      dateRange: '4 Jan - 31 Mar 2027',
      startDay: 20,
      endDay: 20,
      category: 'PKL',
      location: 'Mitra Industri DUDI Jatim',
    ),
  ];

  void _seedData() {
    notifications = [
      SchoolNotification(
        id: 'ntf_1',
        category: NotificationCategory.tepatWaktu,
        categoryLabel: 'Hadir Tepat Waktu',
        title: 'Alfiansyah hadir tepat waktu di sekolah',
        body:
            'Tercatat tap kartu RFID pada 06:34:12 WIB di Gerbang Utama Putra #01 sebelum batas 07:00 WIB.',
        timestampWib: 'Hari ini • 06:34 WIB',
        stripeColor: AppColors.success,
        icon: Icons.verified_outlined,
        isUnread: true,
      ),
      SchoolNotification(
        id: 'ntf_2',
        category: NotificationCategory.perizinan,
        categoryLabel: 'Perizinan Disetujui',
        title: 'Pengajuan Izin Sakit telah disetujui Guru BK',
        body:
            'Izin sakit tanggal 09 Des 2026 diverifikasi Wali Kelas dan disetujui Siti Aminah, S.Pd. status kehadiran tercatat Izin.',
        timestampWib: '09 Des 2026 • 08:15 WIB',
        stripeColor: AppColors.info,
        icon: Icons.assignment_turned_in_outlined,
        isUnread: true,
      ),
      SchoolNotification(
        id: 'ntf_3',
        category: NotificationCategory.terlambat,
        categoryLabel: 'Terlambat',
        title: 'Keterlambatan masuk gerbang (+12 menit)',
        body:
            'Alfiansyah tap masuk pada 07:12:08 WIB (batas tepat waktu 07:00 WIB). Harap perhatikan jam keberangkatan.',
        timestampWib: '05 Des 2026 • 07:12 WIB',
        stripeColor: AppColors.warning,
        icon: Icons.schedule_rounded,
        isUnread: false,
      ),
      SchoolNotification(
        id: 'ntf_4',
        category: NotificationCategory.tidakHadir,
        categoryLabel: 'Tidak Hadir',
        title: 'Peringatan siswa belum tap masuk (Jam 08:00 WIB)',
        body:
            'Pada 18 Nov 2026 siswa tercatat belum melakukan tap gerbang hingga batas akhir 07:30 WIB. Segera ajukan izin jika berhalangan.',
        timestampWib: '18 Nov 2026 • 08:00 WIB',
        stripeColor: AppColors.danger,
        icon: Icons.error_outline_rounded,
        isUnread: false,
        counselorName: 'Siti Aminah, S.Pd.',
        meetingSchedule: 'Konfirmasi via Wali Kelas / BK',
      ),
    ];

    agentMessages = [
      AgentMessage(
        id: 'ag_1',
        text:
            'Assalamualaikum Bapak/Ibu Wali dari Alfiansyah. Hari ini siswa tercatat Hadir Tepat Waktu pukul 06:34:12 WIB di Gerbang Utama Putra #01.',
        timestampWib: '06:35 WIB',
        isFromUser: false,
      ),
      AgentMessage(
        id: 'ag_2',
        text:
            'Anda dapat menanyakan status kehadiran, jadwal pelajaran hari ini, nilai rapor sementara, atau panduan pengajuan izin/sakit.',
        timestampWib: '06:35 WIB',
        isFromUser: false,
      ),
    ];

    permissions = [
      const PermissionRequest(
        id: 'PRM-2026-091',
        type: 'Izin Sakit',
        dateRange: '09 Des 2026',
        reason: 'Demam dan istirahat atas anjuran dokter klinik.',
        attachmentName: 'surat_dokter_raziqin.jpg',
        statusLabel: 'Disetujui Guru BK',
        currentStep: 2,
        submittedAt: '09 Des 2026 • 06:45 WIB',
      ),
      const PermissionRequest(
        id: 'PRM-2026-074',
        type: 'Dispensasi Lomba / Dinas',
        dateRange: '24 Nov 2026',
        reason: 'Mengikuti seleksi LKS Web Technology tingkat Kabupaten Pamekasan.',
        attachmentName: 'surat_tugas_lks.pdf',
        statusLabel: 'Disetujui Guru BK',
        currentStep: 2,
        submittedAt: '23 Nov 2026 • 14:20 WIB',
      ),
    ];
  }

  bool get isAuthenticated => _isAuthenticated;
  bool get isSigningIn => _isSigningIn;
  int get waliTabIndex => _waliTabIndex;
  int get agentSubTab => _agentSubTab;
  int get academicSubTab => _academicSubTab;
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;
  bool get isConnectedToBackend => _isConnectedToBackend;
  String get apiBaseUrl => _apiService.baseUrl;
  String? get lastSyncError => _lastSyncError;
  String get lastSyncedAt => _lastSyncedAt;

  bool get notifyOnTime => _notifyOnTime;
  bool get notifyLate => _notifyLate;
  bool get notifyAbsent => _notifyAbsent;
  bool get notifyPermission => _notifyPermission;

  StudentProfile get activeStudent => student;

  int get unreadNotificationsCount =>
      notifications.where((n) => n.isUnread).length;

  static const String _prefTokenKey = 'smk_auth_token';
  static const String _prefBaseUrlKey = 'smk_api_base_url';
  static const String _prefSyncedAtKey = 'smk_last_synced_at';
  static const String _prefPortalCacheKey = 'smk_portal_cache_json';

  Future<void> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUrl = prefs.getString(_prefBaseUrlKey);
    if (savedUrl != null && savedUrl.trim().isNotEmpty) {
      _apiService.baseUrl = savedUrl;
    }

    final savedToken = prefs.getString(_prefTokenKey);
    if (savedToken == null || savedToken.trim().isEmpty) {
      return;
    }

    _authToken = savedToken.trim();
    _isAuthenticated = true;

    final savedSyncedAt = prefs.getString(_prefSyncedAtKey);
    if (savedSyncedAt != null && savedSyncedAt.trim().isNotEmpty) {
      _lastSyncedAt = savedSyncedAt.trim();
    }

    final cachedPortal = prefs.getString(_prefPortalCacheKey);
    if (cachedPortal != null && cachedPortal.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(cachedPortal);
        if (decoded is Map<String, dynamic>) {
          applyPortalPayload(decoded, syncedAt: _lastSyncedAt);
        }
      } catch (_) {}
    }

    notifyListeners();
    await syncFromServer();
  }

  Future<void> _persistSession({Map<String, dynamic>? portal}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefBaseUrlKey, _apiService.baseUrl);
    if (_authToken != null && _authToken!.isNotEmpty) {
      await prefs.setString(_prefTokenKey, _authToken!);
    }
    await prefs.setString(_prefSyncedAtKey, _lastSyncedAt);
    if (portal != null) {
      await prefs.setString(_prefPortalCacheKey, jsonEncode(portal));
    }
  }

  Future<void> _clearPersistedSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefTokenKey);
    await prefs.remove(_prefSyncedAtKey);
    await prefs.remove(_prefPortalCacheKey);
  }

  void setApiBaseUrl(String rawUrl) {
    _apiService.baseUrl = rawUrl;
    _lastSyncError = null;
    SharedPreferences.getInstance().then(
      (prefs) => prefs.setString(_prefBaseUrlKey, _apiService.baseUrl),
    );
    notifyListeners();
  }

  /// Login akun siswa: menghubungkan ke backend smk-pro bila tersedia,
  /// atau beralih ke mode offline lokal ketika server tidak terjangkau.
  Future<String?> signInWithStudentAccount({
    required String nisnOrUsername,
    required String password,
  }) async {
    final cleanId = nisnOrUsername.trim();
    final cleanPw = password.trim();

    if (cleanId.isEmpty) {
      return 'NISN atau username siswa wajib diisi.';
    }
    if (cleanPw.length < 4) {
      return 'Kata sandi minimal 4 karakter.';
    }

    _isSigningIn = true;
    _lastSyncError = null;
    notifyListeners();

    try {
      final res = await _apiService.login(
        identifier: cleanId,
        password: cleanPw,
      );
      _authToken = res['token']?.toString();
      final portal = res['portal'];
      if (portal is Map<String, dynamic>) {
        applyPortalPayload(
          portal,
          syncedAt: res['synced_at']?.toString(),
        );
        await _persistSession(portal: portal);
      }
      _isOffline = false;
      _isConnectedToBackend = true;
      _isSigningIn = false;
      _isAuthenticated = true;
      _waliTabIndex = 0;
      await _persistSession(portal: portal is Map<String, dynamic> ? portal : null);
      notifyListeners();
      return null;
    } on SmkApiResponseException catch (e) {
      _isSigningIn = false;
      _lastSyncError = e.message;
      notifyListeners();
      return e.message;
    } on SmkApiConnectionException catch (e) {
      _authToken = null;
      _isConnectedToBackend = false;
      _isOffline = true;
      _lastSyncError = e.message;
      _isSigningIn = false;
      notifyListeners();
      return e.message;
    }
  }

  Future<void> signInWithGoogle({String? email}) async {
    _isSigningIn = true;
    _lastSyncError = null;
    notifyListeners();

    try {
      final res = await _apiService.loginWithGoogle(email: email);
      _authToken = res['token']?.toString();
      final portal = res['portal'];
      if (portal is Map<String, dynamic>) {
        applyPortalPayload(
          portal,
          syncedAt: res['synced_at']?.toString(),
        );
        await _persistSession(portal: portal);
      }
      _isOffline = false;
      _isConnectedToBackend = true;
    } on SmkApiResponseException catch (e) {
      _lastSyncError = e.message;
      _isOffline = true;
      _isConnectedToBackend = false;
    } on SmkApiConnectionException catch (e) {
      _lastSyncError = e.message;
      _isOffline = true;
      _isConnectedToBackend = false;
    }

    _isSigningIn = false;
    _isAuthenticated = true;
    _waliTabIndex = 0;
    notifyListeners();
  }

  void signOut() {
    _authToken = null;
    _isConnectedToBackend = false;
    _lastSyncError = null;
    _isOffline = false;
    _clearPersistedSession();
    _seedData();
    _isAuthenticated = false;
    _waliTabIndex = 0;
    notifyListeners();
  }

  /// Terapkan payload nyata dari endpoint `/api/mobile/v1/portal` ke state UI.
  void applyPortalPayload(
    Map<String, dynamic> portal, {
    String? syncedAt,
  }) {
    final studentMap = portal['student'];
    if (studentMap is Map<String, dynamic>) {
      student = StudentProfile.fromJson(studentMap);
    }

    final rawCalendar = portal['calendar_statuses'];
    if (rawCalendar is Map<String, dynamic>) {
      final parsedCalendar = <int, AttendanceStatus>{};
      rawCalendar.forEach((key, value) {
        final day = int.tryParse(key);
        if (day != null) {
          parsedCalendar[day] = parseAttendanceStatus(value?.toString());
        }
      });
      decemberCalendarStatuses = parsedCalendar;
    }

    final rawGateLogs = portal['gate_logs'];
    if (rawGateLogs is List) {
      gateLogs = rawGateLogs
          .whereType<Map<String, dynamic>>()
          .map(GateAttendanceLog.fromJson)
          .toList();
    }

    final rawSubjectLogs = portal['subject_logs'];
    if (rawSubjectLogs is List) {
      subjectLogs = rawSubjectLogs
          .whereType<Map<String, dynamic>>()
          .map(SubjectAttendanceLog.fromJson)
          .toList();
    }

    final rawGrades = portal['report_grades'];
    if (rawGrades is List && rawGrades.isNotEmpty) {
      reportGrades = rawGrades
          .whereType<Map<String, dynamic>>()
          .map(SubjectGrade.fromJson)
          .toList();
    }

    final rawSchedules = portal['weekly_schedule'];
    if (rawSchedules is List && rawSchedules.isNotEmpty) {
      weeklySchedule = rawSchedules
          .whereType<Map<String, dynamic>>()
          .map(LessonScheduleItem.fromJson)
          .toList();
    }

    final rawEvents = portal['academic_events'];
    if (rawEvents is List && rawEvents.isNotEmpty) {
      academicEvents = rawEvents
          .whereType<Map<String, dynamic>>()
          .map(AcademicCalendarEvent.fromJson)
          .toList();
    }

    final rawPermissions = portal['permissions'];
    if (rawPermissions is List) {
      permissions = rawPermissions
          .whereType<Map<String, dynamic>>()
          .map(PermissionRequest.fromJson)
          .toList();
    }

    final rawPermTypes = portal['permission_types'];
    if (rawPermTypes is List && rawPermTypes.isNotEmpty) {
      permissionTypes = rawPermTypes
          .whereType<Map<String, dynamic>>()
          .map(PermissionTypeOption.fromJson)
          .toList();
    }

    final rawNotifs = portal['notifications'];
    if (rawNotifs is List) {
      notifications = rawNotifs
          .whereType<Map<String, dynamic>>()
          .map(SchoolNotification.fromJson)
          .toList();
    }

    if (syncedAt != null && syncedAt.trim().isNotEmpty) {
      _lastSyncedAt = syncedAt.trim();
    }
    agentMessages = [
      AgentMessage(
        id: 'ag_live_1',
        text:
            'Assalamualaikum Bapak/Ibu Wali dari ${student.name} (${student.rombel}). Hari ini status presensi tercatat ${student.todayStatus} (${student.todayTimeWib}) di ${student.gateName}.',
        timestampWib: _lastSyncedAt,
        isFromUser: false,
      ),
      AgentMessage(
        id: 'ag_live_2',
        text:
            'Data tersinkron langsung dari server SMK Pro. Silakan tanyakan kehadiran, nilai, jadwal, atau ajukan izin.',
        timestampWib: _lastSyncedAt,
        isFromUser: false,
      ),
    ];
    notifyListeners();
  }

  /// Tarik ulang data terbaru dari server smk-pro.
  Future<bool> syncFromServer() async {
    if (_authToken == null) {
      triggerBriefSync();
      return false;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final res = await _apiService.fetchPortal(token: _authToken!);
      final portal = res['portal'];
      if (portal is Map<String, dynamic>) {
        applyPortalPayload(
          portal,
          syncedAt: res['synced_at']?.toString(),
        );
        await _persistSession(portal: portal);
      }
      _isOffline = false;
      _isConnectedToBackend = true;
      _lastSyncError = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } on SmkApiResponseException catch (e) {
      _isLoading = false;
      _lastSyncError = e.message;
      notifyListeners();
      return false;
    } on SmkApiConnectionException catch (e) {
      _isLoading = false;
      _isOffline = true;
      _lastSyncError = e.message;
      notifyListeners();
      return false;
    }
  }

  void setWaliTabIndex(int index) {
    _waliTabIndex = index;
    notifyListeners();
  }

  void setAgentSubTab(int index) {
    if (index == 1 && _agentSubTab != 1) {
      _tabBeforeChatbot = 2;
    }
    _agentSubTab = index;
    notifyListeners();
  }

  void openAmtAgent({int subTab = 0}) {
    if (subTab == 1) {
      _tabBeforeChatbot = _waliTabIndex;
    }
    _agentSubTab = subTab;
    _waliTabIndex = 2;
    notifyListeners();
  }

  void exitChatbot() {
    _agentSubTab = 0;
    if (_tabBeforeChatbot != 2) {
      _waliTabIndex = _tabBeforeChatbot;
      _tabBeforeChatbot = 2;
    }
    notifyListeners();
  }

  void openAcademicSubTab(int subTab) {
    _academicSubTab = subTab;
    _waliTabIndex = 3;
    notifyListeners();
  }

  void setAcademicSubTab(int subTab) {
    _academicSubTab = subTab;
    notifyListeners();
  }

  void setOffline(bool value, {String? lastSynced}) {
    _isOffline = value;
    if (lastSynced != null) _lastSyncedAt = lastSynced;
    notifyListeners();
  }

  void triggerBriefSync() {
    if (_authToken != null) {
      syncFromServer();
      return;
    }
    _isLoading = true;
    notifyListeners();
    Future<void>.delayed(const Duration(milliseconds: 300), () {
      _isLoading = false;
      notifyListeners();
    });
  }

  void markNotificationRead(String id) {
    final idx = notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      notifications[idx].isUnread = false;
      notifyListeners();
    }
  }

  void markAllNotificationsRead() {
    for (final n in notifications) {
      n.isUnread = false;
    }
    notifyListeners();
  }

  void confirmBkNotification(String id) {
    final idx = notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      notifications[idx].isBkConfirmed = true;
      notifications[idx].isUnread = false;
      notifyListeners();
    }
    if (_authToken != null) {
      _apiService
          .confirmNotification(token: _authToken!, id: id)
          .then((res) {
        final portal = res['portal'];
        if (portal is Map<String, dynamic>) {
          applyPortalPayload(
            portal,
            syncedAt: res['synced_at']?.toString(),
          );
        }
      }).catchError((_) {});
    }
  }

  void askAmtAgent(String rawQuery) {
    final q = rawQuery.trim();
    if (q.isEmpty) return;

    agentMessages.add(
      AgentMessage(
        id: 'u_${DateTime.now().microsecondsSinceEpoch}',
        text: q,
        timestampWib: 'Baru saja',
        isFromUser: true,
      ),
    );

    if (_authToken != null && !_isOffline) {
      notifyListeners();
      _apiService.askAgent(token: _authToken!, query: q).then((res) {
        final reply = res['reply']?.toString().trim();
        final time = res['timestamp_wib']?.toString().trim() ?? 'Baru saja';
        if (reply != null && reply.isNotEmpty) {
          agentMessages.add(
            AgentMessage(
              id: 'a_${DateTime.now().microsecondsSinceEpoch}',
              text: reply,
              timestampWib: time,
              isFromUser: false,
            ),
          );
          notifyListeners();
        }
      }).catchError((_) {
        _appendLocalAgentReply(q);
      });
      return;
    }

    _appendLocalAgentReply(q);
  }

  void _appendLocalAgentReply(String q) {
    final lower = q.toLowerCase();
    String answer;
    if (lower.contains('absen') || lower.contains('hadir') || lower.contains('gerbang')) {
      answer =
          'Status ${student.name} hari ini: ${student.todayStatus} pukul ${student.todayTimeWib} di ${student.gateName}. Aturan gerbang siswa: mulai 06:30 WIB, tepat waktu hingga 07:00 WIB, toleransi 07:15 WIB.';
    } else if (lower.contains('nilai') || lower.contains('rapor')) {
      answer =
          'Rata-rata nilai sementara semester ${student.semester} ${student.academicYear} adalah ${student.gpa} (${student.competencyPredicate}), dengan +${student.achievementPoints} poin prestasi.';
    } else if (lower.contains('jadwal') || lower.contains('mapel')) {
      answer =
          'Jadwal kelas ${student.rombel} hari ini mencakup Pemrograman Web & API (07:30-08:40) dan Basis Data & SQL (08:40-09:50). Buka tab Akademik -> Jadwal untuk detail 6 hari aktif.';
    } else if (lower.contains('izin') || lower.contains('sakit')) {
      answer =
          'Untuk mengajukan izin atau sakit, buka menu Beranda atau tab Presensi lalu ketuk Ajukan Izin. Pengajuan akan diteruskan ke Wali Kelas (${student.homeroomTeacher}) dan Guru BK (${student.bkCounselor}).';
    } else {
      answer =
          'Informasi untuk ${student.name} (${student.rombel}): kehadiran bulan ini ${student.attendancePercent} (${student.presentDaysCount}/${student.effectiveDaysCount} hari) dan rata-rata rapor ${student.gpa}.';
    }

    agentMessages.add(
      AgentMessage(
        id: 'a_${DateTime.now().microsecondsSinceEpoch}',
        text: answer,
        timestampWib: 'Baru saja',
        isFromUser: false,
      ),
    );
    notifyListeners();
  }

  Future<bool> submitPermission({
    required String type,
    required String dateRange,
    required String reason,
    required String attachmentName,
    DateTime? startDate,
    DateTime? endDate,
    int? permissionTypeId,
  }) async {
    final nextNum = 92 + permissions.length;
    permissions.insert(
      0,
      PermissionRequest(
        id: 'PRM-2026-0$nextNum',
        type: type,
        dateRange: dateRange,
        reason: reason,
        attachmentName: attachmentName,
        statusLabel: 'Diajukan ke Wali Kelas',
        currentStep: 0,
        submittedAt: 'Baru saja',
      ),
    );

    notifications.insert(
      0,
      SchoolNotification(
        id: 'ntf_perm_${DateTime.now().microsecondsSinceEpoch}',
        category: NotificationCategory.perizinan,
        categoryLabel: 'Pengajuan Izin',
        title: 'Pengajuan $type terkirim ke Wali Kelas',
        body:
            'Permohonan $type ($dateRange) untuk ${student.name} sedang menunggu verifikasi Wali Kelas dan Guru BK.',
        timestampWib: 'Baru saja',
        stripeColor: AppColors.info,
        icon: Icons.assignment_outlined,
        isUnread: true,
      ),
    );
    notifyListeners();

    if (_authToken == null) return false;

    String fmtIso(DateTime d) {
      final m = d.month.toString().padLeft(2, '0');
      final day = d.day.toString().padLeft(2, '0');
      return '${d.year}-$m-$day';
    }

    final start = startDate ?? DateTime.now();
    final end = endDate ?? start;

    try {
      final res = await _apiService.submitPermission(
        token: _authToken!,
        permissionTypeId: permissionTypeId,
        typeName: type,
        startDate: fmtIso(start),
        endDate: fmtIso(end),
        reason: reason,
        attachmentName: attachmentName,
      );
      final portal = res['portal'];
      if (portal is Map<String, dynamic>) {
        applyPortalPayload(
          portal,
          syncedAt: res['synced_at']?.toString(),
        );
        await _persistSession(portal: portal);
      }
      _isOffline = false;
      _isConnectedToBackend = true;
      return true;
    } on SmkApiResponseException catch (e) {
      _lastSyncError = e.message;
      notifyListeners();
      return false;
    } on SmkApiConnectionException catch (e) {
      _isOffline = true;
      _lastSyncError = e.message;
      notifyListeners();
      return false;
    }
  }

  void setNotificationPreference({
    bool? onTime,
    bool? late,
    bool? absent,
    bool? permission,
  }) {
    if (onTime != null) _notifyOnTime = onTime;
    if (late != null) _notifyLate = late;
    if (absent != null) _notifyAbsent = absent;
    if (permission != null) _notifyPermission = permission;
    notifyListeners();
  }
}
