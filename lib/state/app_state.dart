import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/models/school_models.dart';

/// State utama aplikasi E-SMK AMT Mobile termasuk engine Live Chat pesan masuk otomatis.
class AppState extends ChangeNotifier {
  AppState({bool enableAutoStream = true}) {
    _seedData();
    if (enableAutoStream) {
      startAutoChatStream();
    }
  }

  AppWorkspaceMode _workspaceMode = AppWorkspaceMode.waliMurid;
  GuruSubRole _guruSubRole = GuruSubRole.guruBk;
  int _waliTabIndex = 0;
  int _notificationsSubTab = 0; // 0: Notifikasi, 1: Live Chat
  int _selectedStudentIndex = 0;

  bool _autoChatEnabled = true;
  Timer? _autoChatTimer;
  Timer? _initialBurstTimer;
  int _autoMessageCursor = 0;
  ChatMessage? _latestIncomingBanner;
  String? _latestIncomingThreadId;

  bool _gatePulledForJournal = false;
  bool _journalFinalized = false;

  final List<StudentProfile> students = [
    const StudentProfile(
      nisn: '0081234567',
      name: 'Randi Pangalila',
      rombel: 'XII PPLG 1',
      unitLabel: 'Putra',
      jurusan: 'PPLG',
      todayStatus: 'Hadir Tepat Waktu',
      todayTimeWib: '06:34:12 WIB',
      gateName: 'Gate Utama Putra #01',
      homeroomTeacher: 'Budi Santoso, S.Kom',
      bkCounselor: 'Siti Aminah, S.Pd',
      attendancePercent: '96.8%',
      lateCount: 1,
      achievementPoints: 80,
      violationPoints: 0,
      gpa: '89.4',
      competencyPredicate: 'Kompeten Sangat Baik — PPLG',
      isPresentToday: true,
    ),
    const StudentProfile(
      nisn: '0098765432',
      name: 'Siti Aisyah',
      rombel: 'X TBS 1',
      unitLabel: 'Putri',
      jurusan: 'TBS',
      todayStatus: 'Terlambat +12 Menit',
      todayTimeWib: '07:12:08 WIB',
      gateName: 'Gate Utama Putri #02',
      homeroomTeacher: 'Rahma Hidayati, S.Pd',
      bkCounselor: 'Nurul Hikmah, S.Pd',
      attendancePercent: '91.4%',
      lateCount: 3,
      achievementPoints: 65,
      violationPoints: 5,
      gpa: '86.8',
      competencyPredicate: 'Kompeten Baik — TBS',
      isPresentToday: false,
    ),
  ];

  late final List<SchoolNotification> notifications;
  late final List<ChatThread> chatThreads;
  late final List<PermissionRequest> permissions;
  late final List<BkStudentRisk> bkRisks;
  late final List<JournalStudentEntry> journalEntries;

  final Map<int, AttendanceStatus> decemberCalendarStatuses = {
    1: AttendanceStatus.hadir,
    2: AttendanceStatus.hadir,
    3: AttendanceStatus.hadir,
    4: AttendanceStatus.terlambat,
    5: AttendanceStatus.hadir,
    7: AttendanceStatus.hadir,
    8: AttendanceStatus.hadir,
    9: AttendanceStatus.izin,
    10: AttendanceStatus.hadir,
    11: AttendanceStatus.hadir,
    12: AttendanceStatus.hadir,
    14: AttendanceStatus.hadir,
    15: AttendanceStatus.hadir,
    16: AttendanceStatus.hadir,
    17: AttendanceStatus.hadir,
    18: AttendanceStatus.alpa,
    19: AttendanceStatus.hadir,
    21: AttendanceStatus.hadir,
    22: AttendanceStatus.hadir,
    23: AttendanceStatus.hadir,
  };

  final List<GateAttendanceLog> gateLogs = const [
    GateAttendanceLog(
      dateLabel: 'Selasa, 02 Des 2026',
      dayNumber: 2,
      status: AttendanceStatus.hadir,
      tapInWib: '06:34:12 WIB',
      tapOutWib: '15:12:04 WIB',
      gateName: 'Gate Utama Putra #01',
      note: 'Tepat waktu sebelum bel masuk 06:45 WIB',
    ),
    GateAttendanceLog(
      dateLabel: 'Senin, 01 Des 2026',
      dayNumber: 1,
      status: AttendanceStatus.hadir,
      tapInWib: '06:38:45 WIB',
      tapOutWib: '15:15:19 WIB',
      gateName: 'Gate Utama Putra #01',
      note: 'Tepat waktu • Pembiasaan Pagi',
    ),
    GateAttendanceLog(
      dateLabel: 'Jumat, 28 Nov 2026',
      dayNumber: 28,
      status: AttendanceStatus.terlambat,
      tapInWib: '07:12:08 WIB',
      tapOutWib: '11:35:00 WIB',
      gateName: 'Gate Utama Putra #01',
      note: 'Terlambat +12 Menit • Tercatat piket gerbang',
    ),
    GateAttendanceLog(
      dateLabel: 'Kamis, 27 Nov 2026',
      dayNumber: 27,
      status: AttendanceStatus.hadir,
      tapInWib: '06:31:50 WIB',
      tapOutWib: '15:10:42 WIB',
      gateName: 'Gate Utama Putra #01',
      note: 'Tepat waktu • Praktik Lab PPLG',
    ),
  ];

  final List<SubjectAttendanceLog> subjectLogs = const [
    SubjectAttendanceLog(
      subject: 'Pemrograman Web & Mobile',
      teacher: 'Budi Santoso, S.Kom',
      meetingCode: 'P12 / P16',
      timeRangeWib: '07:00 - 09:30 WIB',
      status: AttendanceStatus.hadir,
      topic: 'REST API Laravel & State Management Flutter',
    ),
    SubjectAttendanceLog(
      subject: 'Basis Data & Gim 2D',
      teacher: 'Hendra Wijaya, S.T',
      meetingCode: 'P11 / P16',
      timeRangeWib: '09:45 - 12:00 WIB',
      status: AttendanceStatus.hadir,
      topic: 'Relasi Tabel Akademik & Normalisasi 3NF',
    ),
    SubjectAttendanceLog(
      subject: 'Matematika Terapan',
      teacher: 'Ahmad Fauzi, S.Pd',
      meetingCode: 'P12 / P16',
      timeRangeWib: '13:00 - 14:30 WIB',
      status: AttendanceStatus.hadir,
      topic: 'Matriks Transformasi 2D untuk Kejuruan PPLG',
    ),
  ];

  final List<SubjectGrade> pplgGrades = const [
    SubjectGrade(
      subject: 'Pemrograman Web & Mobile',
      teacher: 'Budi Santoso, S.Kom',
      formatif: 90,
      praktik: 94,
      uts: 88,
      uas: 91,
      finalScore: 91.2,
      predicate: 'A',
    ),
    SubjectGrade(
      subject: 'Basis Data & Gim 2D',
      teacher: 'Hendra Wijaya, S.T',
      formatif: 87,
      praktik: 91,
      uts: 86,
      uas: 89,
      finalScore: 88.6,
      predicate: 'A',
    ),
    SubjectGrade(
      subject: 'Matematika Terapan',
      teacher: 'Ahmad Fauzi, S.Pd',
      formatif: 85,
      praktik: 86,
      uts: 84,
      uas: 88,
      finalScore: 86.0,
      predicate: 'B+',
    ),
  ];

  final List<SubjectGrade> tbsGrades = const [
    SubjectGrade(
      subject: 'Desain Busana Digital',
      teacher: 'Rahma Hidayati, S.Pd',
      formatif: 89,
      praktik: 92,
      uts: 87,
      uas: 90,
      finalScore: 89.8,
      predicate: 'A',
    ),
    SubjectGrade(
      subject: 'Pembuatan Pola & Jahit',
      teacher: 'Dewi Sartika, S.Pd',
      formatif: 86,
      praktik: 88,
      uts: 84,
      uas: 86,
      finalScore: 86.2,
      predicate: 'B+',
    ),
    SubjectGrade(
      subject: 'Kewirausahaan TBS',
      teacher: 'Nurul Hikmah, S.Pd',
      formatif: 84,
      praktik: 85,
      uts: 82,
      uas: 85,
      finalScore: 84.3,
      predicate: 'B+',
    ),
  ];

  final List<ScheduleItem> weeklySchedule = const [
    ScheduleItem(
      day: 'Selasa',
      timeRange: '07:00 - 09:30 WIB',
      subject: 'Pemrograman Web & Mobile',
      room: 'Lab PPLG 01 • Gedung Putra',
      teacher: 'Budi Santoso, S.Kom',
    ),
    ScheduleItem(
      day: 'Selasa',
      timeRange: '09:45 - 12:00 WIB',
      subject: 'Basis Data & Gim 2D',
      room: 'Lab Gim & RDBMS • Lt. 2',
      teacher: 'Hendra Wijaya, S.T',
    ),
    ScheduleItem(
      day: 'Rabu',
      timeRange: '07:00 - 09:15 WIB',
      subject: 'Bahasa Inggris Kejuruan',
      room: 'Ruang XII PPLG 1',
      teacher: 'Laila Sari, M.Pd',
    ),
    ScheduleItem(
      day: 'Kamis',
      timeRange: '08:00 - 11:30 WIB',
      subject: 'Projek Kreatif & Kewirausahaan',
      room: 'Teaching Factory PPLG',
      teacher: 'Budi Santoso, S.Kom',
    ),
  ];

  final List<AcademicEvent> academicEvents = const [
    AcademicEvent(
      title: 'Penilaian Akhir Semester (PAS) Ganjil',
      dateRange: '08 - 16 Desember 2026',
      category: 'Ujian Sekolah',
      location: 'Unit SMK Putra & Putri',
    ),
    AcademicEvent(
      title: 'Pembekalan PKL Industri PPLG & Magang TBS',
      dateRange: '18 Desember 2026 • 08:30 WIB',
      category: 'Agenda PKL',
      location: 'Aula Utama SMK Al-Mujtama\'',
    ),
    AcademicEvent(
      title: 'Pembagian Rapor Semester Ganjil T.A. 2026/2027',
      dateRange: '22 Desember 2026 • 09:00 WIB',
      category: 'Akademik',
      location: 'Kelas Masing-masing',
    ),
  ];

  static const List<({String threadId, String text})> _autoIncomingScript = [
    (
      threadId: 'chat-bk',
      text:
          'Assalamu\'alaikum Bapak/Ibu wali murid. Laporan harian BK hari ini: ananda dalam pemantauan tertib gerbang & siap mengikuti PAS Desember 2026.',
    ),
    (
      threadId: 'chat-rfid',
      text:
          '[Otomatis Sistem Gerbang] Randi Pangalila (NISN 0081234567) terdeteksi presensi Lab PPLG 01 sesi siang dalam status HADIR.',
    ),
    (
      threadId: 'chat-wali',
      text:
          'Mohon perhatian Bapak/Ibu, tugas proyek Flutter E-SMK AMT dikumpulkan sebelum Jumat 15:00 WIB di portal kelas XII PPLG 1.',
    ),
    (
      threadId: 'chat-kaprodi',
      text:
          'Info Jurusan PPLG: daftar penempatan PKL Industri Gelombang I sudah dirilis, silakan cek tab Akademik > Kalender PKL/Ujian.',
    ),
  ];

  void _seedData() {
    notifications = [
      SchoolNotification(
        id: 'ntf-1',
        category: NotificationCategory.panggilanBk,
        categoryLabel: 'Panggilan Resmi Guru BK',
        title: 'Panggilan Resmi Guru BK — Pantauan Alpa 3 Hari Berturut',
        body:
            'Dimohon kehadiran wali murid untuk konsultasi pembinaan kedisiplinan siswa di Ruang BK Unit Putra.',
        timestampWib: '09:15 WIB',
        stripeColor: AppColors.stripeRose,
        icon: Icons.warning_amber_rounded,
        isUnread: true,
        counselorName: 'Siti Aminah, S.Pd (Guru BK)',
        meetingSchedule: 'Kamis, 04 Des 2026 • 09:00 WIB',
      ),
      SchoolNotification(
        id: 'ntf-2',
        category: NotificationCategory.terlambatAlpa,
        categoryLabel: 'Terlambat Tap Gerbang',
        title: 'Terlambat Tap Gerbang (+12 Menit • 07:12:08 WIB)',
        body:
            'Siti Aisyah (X TBS 1 Putri) melakukan tap di Gate Utama Putri #02 melewati batas pukul 07:00 WIB.',
        timestampWib: '07:12 WIB',
        stripeColor: AppColors.stripeAmber,
        icon: Icons.schedule_rounded,
        isUnread: true,
      ),
      SchoolNotification(
        id: 'ntf-3',
        category: NotificationCategory.perizinan,
        categoryLabel: 'Perizinan Siswa',
        title: 'Izin Sakit Disetujui Wali Kelas',
        body:
            'Pengajuan izin tanggal 09 Des 2026 telah disetujui Budi Santoso, S.Kom & tersinkron ke status gerbang.',
        timestampWib: 'Kemarin',
        stripeColor: AppColors.stripeBlue,
        icon: Icons.verified_outlined,
        isUnread: true,
      ),
      SchoolNotification(
        id: 'ntf-4',
        category: NotificationCategory.tapGerbang,
        categoryLabel: 'Tap Gerbang RFID',
        title: 'Tap Masuk Tepat Waktu • 06:34:12 WIB',
        body:
            'Randi Pangalila (NISN 0081234567) tap masuk di Gate Utama Putra #01.',
        timestampWib: '06:34 WIB',
        stripeColor: AppColors.stripeEmerald,
        icon: Icons.nfc_rounded,
        isUnread: false,
      ),
    ];

    chatThreads = [
      ChatThread(
        id: 'chat-bk',
        name: 'Ibu Siti Aminah, S.Pd',
        roleLabel: 'Guru BK • Unit SMK Putra & Putri',
        initials: 'SA',
        filterGroup: ChatFilter.guruBk,
        isOnline: true,
        messages: [
          ChatMessage(
            id: 'm1',
            senderId: 'chat-bk',
            senderName: 'Ibu Siti Aminah, S.Pd',
            text:
                'Assalamu\'alaikum Wali dari Randi Pangalila. Kami memantau kehadiran ananda pekan ini sangat baik di XII PPLG 1.',
            timestampWib: '08:40 WIB',
            isFromMe: false,
            isRead: false,
            isAutoIncoming: true,
          ),
          ChatMessage(
            id: 'm2',
            senderId: 'chat-bk',
            senderName: 'Ibu Siti Aminah, S.Pd',
            text:
                'Jika ada kendala transportasi atau izin sakit mendadak, silakan langsung kirim pesan di Live Chat ini atau ajukan izin online.',
            timestampWib: '08:41 WIB',
            isFromMe: false,
            isRead: false,
            isAutoIncoming: true,
          ),
        ],
      ),
      ChatThread(
        id: 'chat-wali',
        name: 'Pak Budi Santoso, S.Kom',
        roleLabel: 'Wali Kelas XII PPLG 1 Putra',
        initials: 'BS',
        filterGroup: ChatFilter.waliKelas,
        isOnline: true,
        messages: [
          ChatMessage(
            id: 'm3',
            senderId: 'chat-wali',
            senderName: 'Pak Budi Santoso, S.Kom',
            text:
                'Selamat pagi Bapak/Ibu, hari ini jadwal praktikum Lab PPLG 01 berjalan sesuai jadwal sampai 15:10 WIB.',
            timestampWib: '07:55 WIB',
            isFromMe: false,
            isRead: true,
            isAutoIncoming: true,
          ),
        ],
      ),
      ChatThread(
        id: 'chat-rfid',
        name: 'Sistem Gerbang RFID Otomatis',
        roleLabel: 'Notifikasi Otomatis • E-SMK AMT',
        initials: 'RF',
        filterGroup: ChatFilter.guruBk,
        isOnline: true,
        messages: [
          ChatMessage(
            id: 'm4',
            senderId: 'chat-rfid',
            senderName: 'Sistem Gerbang RFID Otomatis',
            text:
                '[Tap Masuk] Randi Pangalila (NISN 0081234567) tap di Gate Utama Putra #01 pukul 06:34:12 WIB. Status: Tepat Waktu.',
            timestampWib: '06:34 WIB',
            isFromMe: false,
            isRead: false,
            isAutoIncoming: true,
          ),
        ],
      ),
      ChatThread(
        id: 'chat-kaprodi',
        name: 'Ustadz Hendra Wijaya, S.T',
        roleLabel: 'Kaprodi PPLG • Pengampu Basis Data',
        initials: 'HW',
        filterGroup: ChatFilter.guruBk,
        isOnline: true,
        messages: [
          ChatMessage(
            id: 'm5',
            senderId: 'chat-kaprodi',
            senderName: 'Ustadz Hendra Wijaya, S.T',
            text:
                'Persiapan uji kompetensi praktik PPLG dilaksanakan pekan depan sebelum pembekalan PKL.',
            timestampWib: 'Kemarin',
            isFromMe: false,
            isRead: true,
          ),
        ],
      ),
      ChatThread(
        id: 'chat-tbs',
        name: 'Ibu Rahma Hidayati, S.Pd',
        roleLabel: 'Wali Kelas X TBS 1 Putri',
        initials: 'RH',
        filterGroup: ChatFilter.waliKelas,
        isOnline: false,
        messages: [
          ChatMessage(
            id: 'm6',
            senderId: 'chat-tbs',
            senderName: 'Ibu Rahma Hidayati, S.Pd',
            text:
                'Ananda Siti Aisyah sudah masuk studio jahit TBS untuk praktik pola dasar hari ini.',
            timestampWib: 'Kemarin',
            isFromMe: false,
            isRead: true,
          ),
        ],
      ),
    ];

    permissions = [
      PermissionRequest(
        id: 'prm-1',
        type: 'Izin Sakit',
        dateRange: '09 Des 2026 (1 Hari)',
        reason: 'Demam tinggi dan pemeriksaan dokter klinik.',
        attachmentName: 'surat_dokter_randi.jpg',
        statusStep: 2,
        statusLabel: 'Disetujui & Sinkron Gerbang',
        submittedAtWib: '08 Des 2026 • 06:45 WIB',
      ),
      PermissionRequest(
        id: 'prm-2',
        type: 'Izin Keluarga',
        dateRange: '24 Nov 2026 (1 Hari)',
        reason: 'Menghadiri acara keluarga inti di luar kota.',
        attachmentName: 'surat_wali_murid.png',
        statusStep: 1,
        statusLabel: 'Ditinjau Wali Kelas',
        submittedAtWib: '23 Nov 2026 • 19:20 WIB',
      ),
    ];

    bkRisks = [
      BkStudentRisk(
        nisn: '0082231109',
        name: 'Ahmad Fathoni',
        rombel: 'XII PPLG 1',
        unitGroup: 'PPLG Putra',
        hCount: 16,
        tCount: 2,
        iCount: 0,
        sCount: 1,
        aCount: 3,
        consecutiveAlphaDays: 3,
        isCritical: true,
      ),
      BkStudentRisk(
        nisn: '0091145520',
        name: 'Nadia Kartika',
        rombel: 'XI TBS 2',
        unitGroup: 'TBS Putri',
        hCount: 15,
        tCount: 1,
        iCount: 1,
        sCount: 1,
        aCount: 4,
        consecutiveAlphaDays: 3,
        isCritical: true,
      ),
      BkStudentRisk(
        nisn: '0089982210',
        name: 'Faris Al-Ghifari',
        rombel: 'XI PPLG 2',
        unitGroup: 'PPLG Putra',
        hCount: 17,
        tCount: 5,
        iCount: 0,
        sCount: 0,
        aCount: 0,
        consecutiveAlphaDays: 0,
        isCritical: false,
      ),
      BkStudentRisk(
        nisn: '0095510042',
        name: 'Zahra Maulida',
        rombel: 'X PPLG 1',
        unitGroup: 'PPLG Putri',
        hCount: 16,
        tCount: 6,
        iCount: 0,
        sCount: 0,
        aCount: 0,
        consecutiveAlphaDays: 0,
        isCritical: false,
      ),
    ];

    journalEntries = [
      JournalStudentEntry(
        nisn: '0081234567',
        name: 'Randi Pangalila',
        gateStatus: 'Tap 06:34:12 WIB',
        meetingStatus: 'H',
      ),
      JournalStudentEntry(
        nisn: '0082231109',
        name: 'Ahmad Fathoni',
        gateStatus: 'Belum Tap (>08:30)',
        meetingStatus: 'H',
      ),
      JournalStudentEntry(
        nisn: '0084412290',
        name: 'Bagas Prakoso',
        gateStatus: 'Izin Disetujui',
        meetingStatus: 'H',
      ),
      JournalStudentEntry(
        nisn: '0087731002',
        name: 'Dimas Pratama',
        gateStatus: 'Tap 06:41:05 WIB',
        meetingStatus: 'H',
      ),
    ];
  }

  AppWorkspaceMode get workspaceMode => _workspaceMode;
  GuruSubRole get guruSubRole => _guruSubRole;
  int get waliTabIndex => _waliTabIndex;
  int get notificationsSubTab => _notificationsSubTab;
  int get selectedStudentIndex => _selectedStudentIndex;
  StudentProfile get activeStudent => students[_selectedStudentIndex];
  bool get autoChatEnabled => _autoChatEnabled;
  ChatMessage? get latestIncomingBanner => _latestIncomingBanner;
  String? get latestIncomingThreadId => _latestIncomingThreadId;
  bool get gatePulledForJournal => _gatePulledForJournal;
  bool get journalFinalized => _journalFinalized;

  int get unreadNotificationsCount =>
      notifications.where((n) => n.isUnread).length;

  int get unreadChatCount =>
      chatThreads.fold<int>(0, (sum, thread) => sum + thread.unreadCount);

  int get totalInboxUnreadCount => unreadNotificationsCount + unreadChatCount;

  void setWorkspaceMode(AppWorkspaceMode mode) {
    if (_workspaceMode == mode) return;
    _workspaceMode = mode;
    notifyListeners();
  }

  void setGuruSubRole(GuruSubRole role) {
    if (_guruSubRole == role) return;
    _guruSubRole = role;
    notifyListeners();
  }

  void setWaliTabIndex(int index) {
    _waliTabIndex = index;
    notifyListeners();
  }

  void openLiveChatTab() {
    _workspaceMode = AppWorkspaceMode.waliMurid;
    _waliTabIndex = 2;
    _notificationsSubTab = 1;
    notifyListeners();
  }

  void setNotificationsSubTab(int index) {
    _notificationsSubTab = index;
    notifyListeners();
  }

  void selectStudent(int index) {
    if (index < 0 || index >= students.length) return;
    _selectedStudentIndex = index;
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (final n in notifications) {
      n.isUnread = false;
    }
    notifyListeners();
  }

  void markNotificationRead(String id) {
    for (final n in notifications) {
      if (n.id == id) {
        n.isUnread = false;
        break;
      }
    }
    notifyListeners();
  }

  void confirmBkMeeting(String notificationId) {
    for (final n in notifications) {
      if (n.id == notificationId) {
        n.isBkConfirmed = true;
        n.isUnread = false;
        break;
      }
    }
    notifyListeners();
  }

  void submitPermission({
    required String type,
    required String dateRange,
    required String reason,
    required String attachmentName,
  }) {
    permissions.insert(
      0,
      PermissionRequest(
        id: 'prm-${DateTime.now().millisecondsSinceEpoch}',
        type: type,
        dateRange: dateRange,
        reason: reason,
        attachmentName: attachmentName,
        statusStep: 0,
        statusLabel: 'Dikirim ke Wali Kelas',
        submittedAtWib: 'Baru saja • ${_formattedNowWib()}',
      ),
    );
    notifyListeners();
  }

  void startAutoChatStream() {
    _autoChatEnabled = true;
    _initialBurstTimer?.cancel();
    _autoChatTimer?.cancel();

    // Pesan masuk otomatis pertama tiba setelah 5 detik agar user langsung melihat Live Chat bekerja.
    _initialBurstTimer = Timer(const Duration(seconds: 5), () {
      if (_autoChatEnabled) {
        triggerIncomingAutoMessage();
      }
    });

    _autoChatTimer = Timer.periodic(const Duration(seconds: 18), (_) {
      if (_autoChatEnabled) {
        triggerIncomingAutoMessage();
      }
    });
    notifyListeners();
  }

  void toggleAutoChat(bool enabled) {
    _autoChatEnabled = enabled;
    if (enabled) {
      startAutoChatStream();
    } else {
      _initialBurstTimer?.cancel();
      _autoChatTimer?.cancel();
      notifyListeners();
    }
  }

  /// Menerima pesan otomatis dari orang lain (Guru BK / Wali Kelas / Sistem Gerbang).
  void triggerIncomingAutoMessage({String? customThreadId, String? customText}) {
    final template =
        _autoIncomingScript[_autoMessageCursor % _autoIncomingScript.length];
    _autoMessageCursor++;

    final targetId = customThreadId ?? template.threadId;
    final threadIndex = chatThreads.indexWhere((t) => t.id == targetId);
    if (threadIndex == -1) return;

    final thread = chatThreads[threadIndex];
    final incoming = ChatMessage(
      id: 'auto-${DateTime.now().microsecondsSinceEpoch}',
      senderId: thread.id,
      senderName: thread.name,
      text: customText ?? template.text,
      timestampWib: _formattedNowWib(),
      isFromMe: false,
      isRead: false,
      isAutoIncoming: true,
    );

    thread.messages.add(incoming);
    // Pindahkan percakapan terbaru ke posisi paling atas daftar
    chatThreads.removeAt(threadIndex);
    chatThreads.insert(0, thread);

    _latestIncomingBanner = incoming;
    _latestIncomingThreadId = thread.id;
    notifyListeners();
  }

  void dismissIncomingBanner() {
    _latestIncomingBanner = null;
    _latestIncomingThreadId = null;
    notifyListeners();
  }

  void markThreadAsRead(String threadId) {
    final idx = chatThreads.indexWhere((t) => t.id == threadId);
    if (idx == -1) return;
    var changed = false;
    for (final msg in chatThreads[idx].messages) {
      if (!msg.isFromMe && !msg.isRead) {
        msg.isRead = true;
        changed = true;
      }
    }
    if (_latestIncomingThreadId == threadId) {
      _latestIncomingBanner = null;
      _latestIncomingThreadId = null;
      changed = true;
    }
    if (changed) {
      notifyListeners();
    }
  }

  void sendChatMessage(String threadId, String rawText) {
    final text = rawText.trim();
    if (text.isEmpty) return;

    final idx = chatThreads.indexWhere((t) => t.id == threadId);
    if (idx == -1) return;

    final thread = chatThreads[idx];
    thread.messages.add(
      ChatMessage(
        id: 'me-${DateTime.now().microsecondsSinceEpoch}',
        senderId: 'wali-user',
        senderName: 'Orang Tua / Wali Murid',
        text: text,
        timestampWib: _formattedNowWib(),
        isFromMe: true,
        isRead: true,
      ),
    );
    notifyListeners();

    // Simulasi balasan otomatis dari guru/sistem setelah wali mengirim pesan
    Timer(const Duration(milliseconds: 1100), () {
      final replyText =
          'Terima kasih Bapak/Ibu, pesan "$text" telah kami terima dan tercatat di sistem ${thread.roleLabel}.';
      triggerIncomingAutoMessage(
        customThreadId: threadId,
        customText: replyText,
      );
    });
  }

  void recordBkFollowUp(String nisn, String studentName) {
    for (final r in bkRisks) {
      if (r.nisn == nisn) {
        r.followedUp = true;
        break;
      }
    }

    notifications.insert(
      0,
      SchoolNotification(
        id: 'bk-${DateTime.now().millisecondsSinceEpoch}',
        category: NotificationCategory.panggilanBk,
        categoryLabel: 'Tindak Lanjut BK',
        title: 'Notifikasi Pembinaan BK — $studentName',
        body:
            'Guru BK telah mencatat tindak lanjut & mengirimkan panggilan resmi ke akun wali murid.',
        timestampWib: _formattedNowWib(),
        stripeColor: AppColors.stripeRose,
        icon: Icons.support_agent_rounded,
        isUnread: true,
        counselorName: 'Siti Aminah, S.Pd (Guru BK)',
        meetingSchedule: 'Besok • 09:00 WIB',
      ),
    );

    triggerIncomingAutoMessage(
      customThreadId: 'chat-bk',
      customText:
          '[Tindak Lanjut BK] Catatan pembinaan untuk $studentName (NISN $nisn) telah dikirim ke portal wali.',
    );
  }

  void pullGateStatusesToJournal() {
    for (final entry in journalEntries) {
      if (entry.gateStatus.startsWith('Belum Tap')) {
        entry.meetingStatus = 'A';
      } else if (entry.gateStatus.startsWith('Izin')) {
        entry.meetingStatus = 'I';
      } else {
        entry.meetingStatus = 'H';
      }
    }
    _gatePulledForJournal = true;
    _journalFinalized = false;
    notifyListeners();
  }

  void updateJournalStatus(String nisn, String status) {
    for (final entry in journalEntries) {
      if (entry.nisn == nisn) {
        entry.meetingStatus = status;
        break;
      }
    }
    notifyListeners();
  }

  void finalizeJournal() {
    _journalFinalized = true;
    notifyListeners();
  }

  String _formattedNowWib() {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    final ss = now.second.toString().padLeft(2, '0');
    return '$hh:$mm:$ss WIB';
  }

  @override
  void dispose() {
    _initialBurstTimer?.cancel();
    _autoChatTimer?.cancel();
    super.dispose();
  }
}
