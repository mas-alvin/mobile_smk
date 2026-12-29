import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/services/smk_api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// State utama aplikasi Smart SMK (Siswa & Guru) terhubung penuh ke backend smk-pro.
class AppState extends ChangeNotifier {
  AppState({bool initialAuthenticated = false, SmkApiService? apiService})
    : _isAuthenticated = initialAuthenticated,
      _apiService = apiService ?? SmkApiService();

  static const String _prefTokenKey = 'smk_auth_token';
  static const String _prefRoleKey = 'smk_user_role';
  static const String _prefBaseUrlKey = 'smk_api_base_url';
  static const String _prefSyncedAtKey = 'smk_last_synced_at';
  static const String _prefPortalCacheKey = 'smk_portal_cache_json';
  static const String _prefThemeModeKey = 'smk_theme_mode';
  static const String _prefAgentChatPrefix = 'smk_agent_chat_v1_';

  final SmkApiService _apiService;
  String? _authToken;
  String _userRole = 'student'; // 'student' | 'teacher' | 'staff' | 'admin'
  PortalCapabilities capabilities = PortalCapabilities.studentDefault();
  bool _isConnectedToBackend = false;
  String? _lastSyncError;

  bool _isAuthenticated;
  bool _isSigningIn = false;
  int _waliTabIndex = 0;
  int _teacherTabIndex = 0;
  int _opsTabIndex = 0;
  int _opsMonitorSubTab = 0;
  int _agentSubTab = 0;
  int _tabBeforeChatbot = 2;
  int _academicSubTab = 0;
  ThemeMode _themeMode = ThemeMode.system;

  bool _isLoading = false;
  bool _isOffline = false;
  String _lastSyncedAt = '';

  bool _notifyOnTime = true;
  bool _notifyLate = true;
  bool _notifyAbsent = true;
  bool _notifyPermission = true;

  // Data Siswa nyata dari server
  StudentProfile student = StudentProfile.empty();
  List<SchoolNotification> notifications = [];
  List<AgentMessage> agentMessages = [];
  List<PermissionRequest> permissions = [];
  List<PermissionTypeOption> permissionTypes = [];
  Map<int, AttendanceStatus> decemberCalendarStatuses = {};
  List<GateAttendanceLog> gateLogs = [];
  List<SubjectAttendanceLog> subjectLogs = [];
  List<SubjectGrade> reportGrades = [];
  List<LessonScheduleItem> weeklySchedule = [];
  List<AcademicCalendarEvent> academicEvents = [];

  // Data Guru nyata dari server
  TeacherProfile teacher = TeacherProfile.empty();
  List<LessonScheduleItem> teacherWeeklySchedules = [];
  List<GateAttendanceLog> teacherGateLogs = [];
  List<TeacherScheduleRecord> teacherSchedules = [];
  bool _loadingTeacherSchedules = false;
  String? _teacherSchedulesError;
  String _academicYearLabel = '-';
  String _semesterLabel = '-';

  // Data Staf / Admin / Multi-role Operasional nyata dari server
  OperationsProfile operationsProfile = OperationsProfile.empty();
  SchoolOperationsSummary? schoolSummary;
  List<LiveGateEventItem> liveGateFeed = [];
  List<StaffPermitQueueItem> staffPermitQueue = [];
  bool _loadingOperations = false;

  // Getters
  SmkApiService get apiService => _apiService;
  String? get authToken => _authToken;
  String get userRole => _userRole;
  bool get isStudent => _userRole == 'student';
  bool get isTeacher => _userRole == 'teacher';
  bool get isStaff => _userRole == 'staff';
  bool get isAdmin => _userRole == 'admin';
  bool get isOperationsRole => _userRole == 'staff' || _userRole == 'admin';
  bool get isAuthenticated => _isAuthenticated;
  bool get isSigningIn => _isSigningIn;
  int get waliTabIndex => _waliTabIndex;
  int get teacherTabIndex => _teacherTabIndex;
  int get opsTabIndex => _opsTabIndex;
  int get opsMonitorSubTab => _opsMonitorSubTab;
  int get agentSubTab => _agentSubTab;
  int get academicSubTab => _academicSubTab;
  ThemeMode get themeMode => _themeMode;
  bool get isLoading => _isLoading;
  bool get loadingOperations => _loadingOperations;
  bool get isOffline => _isOffline;
  bool get isConnectedToBackend => _isConnectedToBackend;
  String get apiBaseUrl => _apiService.baseUrl;
  String? get lastSyncError => _lastSyncError;
  String get lastSyncedAt => _lastSyncedAt;
  bool get loadingTeacherSchedules => _loadingTeacherSchedules;
  String? get teacherSchedulesError => _teacherSchedulesError;
  String get academicYearLabel => _academicYearLabel;
  String get semesterLabel => _semesterLabel;

  bool get notifyOnTime => _notifyOnTime;
  bool get notifyLate => _notifyLate;
  bool get notifyAbsent => _notifyAbsent;
  bool get notifyPermission => _notifyPermission;

  StudentProfile get activeStudent => student;
  TeacherProfile get activeTeacher => teacher;
  OperationsProfile get activeOperationsProfile => operationsProfile;

  int get unreadNotificationsCount =>
      notifications.where((n) => n.isUnread).length;

  void _clearInMemoryData() {
    capabilities = PortalCapabilities.forRole(_userRole);
    student = StudentProfile.empty();
    notifications = [];
    agentMessages = [];
    permissions = [];
    permissionTypes = [];
    decemberCalendarStatuses = {};
    gateLogs = [];
    subjectLogs = [];
    reportGrades = [];
    weeklySchedule = [];
    academicEvents = [];

    teacher = TeacherProfile.empty();
    teacherWeeklySchedules = [];
    teacherGateLogs = [];
    teacherSchedules = [];
    _teacherSchedulesError = null;

    operationsProfile = OperationsProfile.empty();
    schoolSummary = null;
    liveGateFeed = [];
    staffPermitQueue = [];
    _lastSyncedAt = '';
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefThemeModeKey, mode.name);
    } catch (_) {}
  }

  Future<void> restoreSession() async {
    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
    } catch (_) {
      notifyListeners();
      return;
    }
    final savedTheme = prefs.getString(_prefThemeModeKey);
    if (savedTheme == ThemeMode.dark.name) {
      _themeMode = ThemeMode.dark;
    } else if (savedTheme == ThemeMode.light.name) {
      _themeMode = ThemeMode.light;
    } else {
      _themeMode = ThemeMode.system;
    }

    final savedUrl = prefs.getString(_prefBaseUrlKey);
    if (savedUrl != null && savedUrl.trim().isNotEmpty) {
      _apiService.baseUrl = savedUrl;
    }

    final savedToken = prefs.getString(_prefTokenKey);
    if (savedToken == null || savedToken.trim().isEmpty) {
      notifyListeners();
      return;
    }

    _authToken = savedToken.trim();
    _userRole = prefs.getString(_prefRoleKey) ?? 'student';
    capabilities = PortalCapabilities.forRole(_userRole);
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
          final capMap = decoded['capabilities'];
          if (capMap is Map<String, dynamic>) {
            capabilities = PortalCapabilities.fromJson(
              capMap,
              fallbackRole: _userRole,
            );
          }
          if (_userRole == 'teacher') {
            applyTeacherPortalPayload(decoded, syncedAt: _lastSyncedAt);
          } else if (_userRole == 'staff' || _userRole == 'admin') {
            applyOperationsPortalPayload(decoded, syncedAt: _lastSyncedAt);
          } else {
            applyPortalPayload(decoded, syncedAt: _lastSyncedAt);
            await _restoreAgentChatHistory(prefs);
          }
        }
      } catch (_) {}
    }

    notifyListeners();
    // Refresh jaringan berjalan di latar belakang agar layar splash langsung masuk Dashboard dari cache.
    unawaited(syncFromServer());
  }

  String _agentChatStorageKey() {
    final nisn = student.nisn.trim();
    if (nisn.isEmpty || nisn == '-') {
      return '${_prefAgentChatPrefix}default';
    }
    return '$_prefAgentChatPrefix$nisn';
  }

  Future<void> _restoreAgentChatHistory([SharedPreferences? existingPrefs]) async {
    try {
      final prefs = existingPrefs ?? await SharedPreferences.getInstance();
      final raw = prefs.getString(_agentChatStorageKey());
      if (raw == null || raw.trim().isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      final parsed = decoded
          .whereType<Map<String, dynamic>>()
          .map(AgentMessage.fromJson)
          .where((m) => m.text.trim().isNotEmpty)
          .toList();
      if (parsed.isNotEmpty) {
        agentMessages = parsed;
      }
    } catch (_) {}
  }

  Future<void> _saveAgentChatHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final trimmed = agentMessages.length > 80
          ? agentMessages.sublist(agentMessages.length - 80)
          : agentMessages;
      await prefs.setString(
        _agentChatStorageKey(),
        jsonEncode(trimmed.map((m) => m.toJson()).toList()),
      );
    } catch (_) {}
  }

  Future<void> _persistSession({Map<String, dynamic>? portal}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefBaseUrlKey, _apiService.baseUrl);
    await prefs.setString(_prefRoleKey, _userRole);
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
    await prefs.remove(_prefRoleKey);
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

  Future<String?> signInWithStudentAccount({
    required String nisnOrUsername,
    required String password,
  }) async {
    final cleanId = nisnOrUsername.trim();
    final cleanPw = password.trim();

    if (cleanId.isEmpty) {
      return 'NISN, NIP, atau email akun wajib diisi.';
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
      await _applyServerAuthResponse(res, resetTabs: true);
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

  Future<String?> signInWithGoogle({String? email}) async {
    _isSigningIn = true;
    _lastSyncError = null;
    notifyListeners();

    try {
      final res = await _apiService.loginWithGoogle(email: email);
      _authToken = res['token']?.toString();
      await _applyServerAuthResponse(res, resetTabs: true);
      return null;
    } on SmkApiResponseException catch (e) {
      _isSigningIn = false;
      _lastSyncError = e.message;
      notifyListeners();
      return e.message;
    } on SmkApiConnectionException catch (e) {
      _isSigningIn = false;
      _lastSyncError = e.message;
      _isOffline = true;
      _isConnectedToBackend = false;
      notifyListeners();
      return e.message;
    }
  }

  Future<void> _applyServerAuthResponse(
    Map<String, dynamic> res, {
    bool resetTabs = false,
  }) async {
    _userRole = (res['role'] ?? 'student').toString().toLowerCase();
    final capMap = res['capabilities'];
    if (capMap is Map<String, dynamic>) {
      capabilities = PortalCapabilities.fromJson(
        capMap,
        fallbackRole: _userRole,
      );
    } else {
      capabilities = PortalCapabilities.forRole(_userRole);
    }

    final portal = res['portal'];
    if (portal is Map<String, dynamic>) {
      final portalCapMap = portal['capabilities'];
      if (portalCapMap is Map<String, dynamic>) {
        capabilities = PortalCapabilities.fromJson(
          portalCapMap,
          fallbackRole: _userRole,
        );
      }
      final syncedAt = res['synced_at']?.toString();
      if (_userRole == 'teacher') {
        applyTeacherPortalPayload(portal, syncedAt: syncedAt);
      } else if (_userRole == 'staff' || _userRole == 'admin') {
        applyOperationsPortalPayload(portal, syncedAt: syncedAt);
      } else {
        applyPortalPayload(portal, syncedAt: syncedAt);
        await _restoreAgentChatHistory();
      }
    }

    _isOffline = false;
    _isConnectedToBackend = true;
    _isSigningIn = false;
    _isAuthenticated = true;
    if (resetTabs) {
      _waliTabIndex = 0;
      _teacherTabIndex = 0;
      _opsTabIndex = 0;
      _opsMonitorSubTab = 0;
    }
    await _persistSession(
      portal: portal is Map<String, dynamic> ? portal : null,
    );
    notifyListeners();
    if (capabilities.canViewTeachingJournals) {
      unawaited(loadTeacherSchedules());
    }
  }

  void signOut() {
    _authToken = null;
    _userRole = 'student';
    _isConnectedToBackend = false;
    _lastSyncError = null;
    _isOffline = false;
    _clearPersistedSession();
    _clearInMemoryData();
    _isAuthenticated = false;
    _waliTabIndex = 0;
    _teacherTabIndex = 0;
    _opsTabIndex = 0;
    _opsMonitorSubTab = 0;
    notifyListeners();
  }

  void applyPortalPayload(Map<String, dynamic> portal, {String? syncedAt}) {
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
    if (rawGrades is List) {
      reportGrades = rawGrades
          .whereType<Map<String, dynamic>>()
          .map(SubjectGrade.fromJson)
          .toList();
    }

    final rawSchedules = portal['weekly_schedule'];
    if (rawSchedules is List) {
      weeklySchedule = rawSchedules
          .whereType<Map<String, dynamic>>()
          .map(LessonScheduleItem.fromJson)
          .toList();
    }

    final rawEvents = portal['academic_events'];
    if (rawEvents is List) {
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
    if (rawPermTypes is List) {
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
    final hasConversation = agentMessages.any((m) => m.isFromUser);
    if (agentMessages.isEmpty || !hasConversation) {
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
          text: 'Data tersinkron langsung dari server SMK Pro. Silakan tanyakan kehadiran, jadwal, atau ajukan izin.',
          timestampWib: _lastSyncedAt,
          isFromUser: false,
        ),
      ];
    }
    notifyListeners();
  }

  void applyTeacherPortalPayload(
    Map<String, dynamic> portal, {
    String? syncedAt,
  }) {
    final capMap = portal['capabilities'];
    if (capMap is Map<String, dynamic>) {
      capabilities = PortalCapabilities.fromJson(
        capMap,
        fallbackRole: _userRole,
      );
    }

    final teacherMap = portal['teacher'];
    if (teacherMap is Map<String, dynamic>) {
      teacher = TeacherProfile.fromJson(teacherMap);
    }

    final rawSchedules = portal['weekly_schedule'];
    if (rawSchedules is List) {
      teacherWeeklySchedules = rawSchedules
          .whereType<Map<String, dynamic>>()
          .map(LessonScheduleItem.fromJson)
          .toList();
    }

    final rawGateLogs = portal['gate_logs'];
    if (rawGateLogs is List) {
      teacherGateLogs = rawGateLogs
          .whereType<Map<String, dynamic>>()
          .map(GateAttendanceLog.fromJson)
          .toList();
    }

    final rawOps = portal['operations'];
    if (rawOps is Map<String, dynamic>) {
      _parseOperationsCollections(rawOps);
    }

    _academicYearLabel = (portal['academic_year'] ?? '-').toString();
    _semesterLabel = (portal['semester'] ?? '-').toString();

    if (syncedAt != null && syncedAt.trim().isNotEmpty) {
      _lastSyncedAt = syncedAt.trim();
    }
    notifyListeners();
  }

  void applyOperationsPortalPayload(
    Map<String, dynamic> portal, {
    String? syncedAt,
  }) {
    final capMap = portal['capabilities'];
    if (capMap is Map<String, dynamic>) {
      capabilities = PortalCapabilities.fromJson(
        capMap,
        fallbackRole: _userRole,
      );
    }

    final profileMap = portal['profile'];
    if (profileMap is Map<String, dynamic>) {
      operationsProfile = OperationsProfile.fromJson(profileMap);
    }

    final rawGateLogs = portal['gate_logs'];
    if (rawGateLogs is List) {
      teacherGateLogs = rawGateLogs
          .whereType<Map<String, dynamic>>()
          .map(GateAttendanceLog.fromJson)
          .toList();
    }

    _parseOperationsCollections(portal);

    _academicYearLabel = (portal['academic_year'] ?? '-').toString();
    _semesterLabel = (portal['semester'] ?? '-').toString();

    if (syncedAt != null && syncedAt.trim().isNotEmpty) {
      _lastSyncedAt = syncedAt.trim();
    }
    notifyListeners();
  }

  void _parseOperationsCollections(Map<String, dynamic> source) {
    final summaryMap = source['school_summary'];
    if (summaryMap is Map<String, dynamic>) {
      schoolSummary = SchoolOperationsSummary.fromJson(summaryMap);
    }

    final rawFeed = source['live_gate_feed'];
    if (rawFeed is List) {
      liveGateFeed = rawFeed
          .whereType<Map<String, dynamic>>()
          .map(LiveGateEventItem.fromJson)
          .toList();
    }

    final rawPerms = source['pending_permissions'];
    if (rawPerms is List) {
      staffPermitQueue = rawPerms
          .whereType<Map<String, dynamic>>()
          .map(StaffPermitQueueItem.fromJson)
          .toList();
    }
  }

  Future<bool> syncFromServer() async {
    if (_authToken == null) return false;

    _isLoading = true;
    notifyListeners();

    try {
      final res = await _apiService.fetchPortal(token: _authToken!);
      await _applyServerAuthResponse(res);
      _isLoading = false;
      notifyListeners();
      return true;
    } on SmkApiResponseException catch (e) {
      _isLoading = false;
      _lastSyncError = e.message;
      if (e.statusCode == 401) {
        signOut();
      } else {
        notifyListeners();
      }
      return false;
    } on SmkApiConnectionException catch (e) {
      _isLoading = false;
      _isOffline = true;
      _lastSyncError = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> refreshOperationsOverview() async {
    if (_authToken == null) return false;
    _loadingOperations = true;
    notifyListeners();
    try {
      final res = await _apiService.fetchOperationsOverview(token: _authToken!);
      final ops = res['operations'];
      if (ops is Map<String, dynamic>) {
        applyOperationsPortalPayload(
          ops,
          syncedAt: res['synced_at']?.toString(),
        );
      }
      _isOffline = false;
      _isConnectedToBackend = true;
      return true;
    } on SmkApiResponseException catch (e) {
      _lastSyncError = e.message;
      return false;
    } on SmkApiConnectionException catch (e) {
      _isOffline = true;
      _lastSyncError = e.message;
      return false;
    } finally {
      _loadingOperations = false;
      notifyListeners();
    }
  }

  Future<String?> decideStudentPermission({
    required int permissionId,
    required String status,
    String? notes,
  }) async {
    if (_authToken == null) return 'Sesi tidak valid. Silakan login kembali.';
    try {
      final res = await _apiService.decidePermission(
        token: _authToken!,
        permissionId: permissionId,
        status: status,
        notes: notes,
      );
      final ops = res['operations'];
      if (ops is Map<String, dynamic>) {
        _parseOperationsCollections(ops);
        if (ops['school_summary'] is Map<String, dynamic>) {
          schoolSummary = SchoolOperationsSummary.fromJson(
            ops['school_summary'] as Map<String, dynamic>,
          );
        }
      }
      final syncedAt = res['synced_at']?.toString();
      if (syncedAt != null && syncedAt.isNotEmpty) {
        _lastSyncedAt = syncedAt;
      }
      _isOffline = false;
      notifyListeners();
      return null;
    } on SmkApiResponseException catch (e) {
      return e.message;
    } on SmkApiConnectionException catch (e) {
      _isOffline = true;
      notifyListeners();
      return e.message;
    }
  }

  Future<void> loadTeacherSchedules() async {
    if (_authToken == null) return;
    _loadingTeacherSchedules = true;
    _teacherSchedulesError = null;
    notifyListeners();
    try {
      final res = await _apiService.fetchTeacherSchedules(token: _authToken!);
      final list = (res['data'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(TeacherScheduleRecord.fromJson)
          .toList();
      teacherSchedules = list;
      _isOffline = false;
    } on SmkApiResponseException catch (e) {
      _teacherSchedulesError = e.message;
    } on SmkApiConnectionException catch (e) {
      _teacherSchedulesError = e.message;
      _isOffline = true;
    } finally {
      _loadingTeacherSchedules = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> fetchDetailedProfile() async {
    if (_authToken == null) return null;
    try {
      final res = await _apiService.fetchProfile(token: _authToken!);
      final rawProfile = res['profile'];
      if (rawProfile is Map<String, dynamic>) {
        if (_userRole == 'teacher') {
          teacher = teacher.copyWithBiodata(rawProfile);
        } else if (_userRole == 'staff' || _userRole == 'admin') {
          operationsProfile = operationsProfile.copyWithBiodata(rawProfile);
        } else {
          student = student.copyWithBiodata(rawProfile);
        }
        _isOffline = false;
        notifyListeners();
        return rawProfile;
      }
      return null;
    } on SmkApiResponseException {
      return null;
    } on SmkApiConnectionException {
      return null;
    }
  }

  Future<String?> updateUserProfile(Map<String, dynamic> payload) async {
    if (_authToken == null) return 'Sesi tidak valid. Silakan login kembali.';
    try {
      final res = await _apiService.updateProfile(
        token: _authToken!,
        payload: payload,
      );
      final portal = res['portal'];
      if (portal is Map<String, dynamic>) {
        if (_userRole == 'teacher') {
          applyTeacherPortalPayload(
            portal,
            syncedAt: res['synced_at']?.toString(),
          );
        } else if (_userRole == 'staff' || _userRole == 'admin') {
          applyOperationsPortalPayload(
            portal,
            syncedAt: res['synced_at']?.toString(),
          );
        } else {
          applyPortalPayload(portal, syncedAt: res['synced_at']?.toString());
          await _restoreAgentChatHistory();
        }
        await _persistSession(portal: portal);
      }
      _isOffline = false;
      notifyListeners();
      return null;
    } on SmkApiResponseException catch (e) {
      return e.message;
    } on SmkApiConnectionException catch (e) {
      _isOffline = true;
      notifyListeners();
      return e.message;
    }
  }

  Future<String?> updateUserPassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    if (_authToken == null) return 'Sesi tidak valid. Silakan login kembali.';
    try {
      await _apiService.updatePassword(
        token: _authToken!,
        currentPassword: currentPassword,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      return null;
    } on SmkApiResponseException catch (e) {
      return e.message;
    } on SmkApiConnectionException catch (e) {
      return e.message;
    }
  }

  void setWaliTabIndex(int index) {
    _waliTabIndex = index;
    notifyListeners();
  }

  void setTeacherTabIndex(int index) {
    _teacherTabIndex = index;
    notifyListeners();
  }

  void setOpsTabIndex(int index) {
    _opsTabIndex = index;
    notifyListeners();
  }

  void openOperationsMonitor({int subTab = 0}) {
    _opsMonitorSubTab = subTab;
    _opsTabIndex = capabilities.canViewTeachingJournals ? 2 : 1;
    notifyListeners();
  }

  void setOpsMonitorSubTab(int subTab) {
    _opsMonitorSubTab = subTab;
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
    syncFromServer();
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
          })
          .catchError((_) {});
    }
  }

  void askAmtAgent(String rawQuery) {
    final q = rawQuery.trim();
    if (q.isEmpty || _authToken == null) return;

    agentMessages.add(
      AgentMessage(
        id: 'u_${DateTime.now().microsecondsSinceEpoch}',
        text: q,
        timestampWib: 'Mengirim...',
        isFromUser: true,
      ),
    );
    notifyListeners();
    _saveAgentChatHistory();

    _apiService
        .askAgent(token: _authToken!, query: q)
        .then((res) {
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
            _saveAgentChatHistory();
            notifyListeners();
          }
        })
        .catchError((_) {
          agentMessages.add(
            AgentMessage(
              id: 'err_${DateTime.now().microsecondsSinceEpoch}',
              text: 'Gagal terhubung ke server SMK Pro. Silakan coba lagi.',
              timestampWib: 'Gagal',
              isFromUser: false,
            ),
          );
          _saveAgentChatHistory();
          notifyListeners();
        });
  }

  Future<bool> submitPermission({
    required String type,
    required String dateRange,
    required String reason,
    required String attachmentName,
    String? attachmentBase64,
    DateTime? startDate,
    DateTime? endDate,
    int? permissionTypeId,
  }) async {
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
        attachmentBase64: attachmentBase64,
      );
      final portal = res['portal'];
      if (portal is Map<String, dynamic>) {
        applyPortalPayload(portal, syncedAt: res['synced_at']?.toString());
        await _persistSession(portal: portal);
      }
      _isOffline = false;
      _isConnectedToBackend = true;
      notifyListeners();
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
