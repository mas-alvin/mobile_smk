import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/app_shell.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_theme.dart';
import 'package:mobile_smk/core/utils/prayer_time_calculator.dart';
import 'package:mobile_smk/core/widgets/colorful_quick_actions_card.dart';
import 'package:mobile_smk/core/widgets/smk_underline_tab_bar.dart';
import 'package:mobile_smk/core/widgets/state_views.dart';
import 'package:mobile_smk/features/wali/widgets/home_banner_carousel.dart';
import 'package:mobile_smk/features/wali/widgets/home_header_card.dart';
import 'package:mobile_smk/main.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'Splash -> Onboarding 3 Langkah (Lanjut/Mulai/Lewati + Prefs) -> Login (375px)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ESmkAmtApp());
      expect(find.text('Smart SMK'), findsOneWidget);
      expect(find.textContaining('Portal Siswa & Guru'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1100));
      await tester.pumpAndSettle();

      // Slide 1 Onboarding
      expect(find.text('Lewati'), findsOneWidget);
      expect(find.text('Pantau kehadiran anak'), findsOneWidget);
      expect(find.text('Lanjut'), findsOneWidget);

      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();

      // Slide 2 Onboarding
      expect(find.text('Ajukan izin dari HP'), findsOneWidget);
      expect(find.text('Lanjut'), findsOneWidget);

      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();

      // Slide 3 Onboarding -> Mulai
      expect(find.text('Terima informasi sekolah'), findsOneWidget);
      expect(find.text('Mulai'), findsOneWidget);

      await tester.tap(find.text('Mulai'));
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('smk_onboarding_seen_v1'), isTrue);

      expect(find.text('Masuk Akun'), findsOneWidget);
      expect(
        find.text('Masuk satu pintu • Siswa, Guru, Staf & Admin'),
        findsOneWidget,
      );
      expect(find.text('NISN / NIP / Email'), findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.byTooltip('Tema'), findsOneWidget);
      expect(find.text('Server SMK Pro'), findsNothing);
      expect(find.text('Pengaturan Server SMK Pro'), findsOneWidget);

      // Pastikan tombol ikon Tema di header Login membuka pemilih Tema Tampilan
      await tester.tap(find.byTooltip('Tema'));
      await tester.pumpAndSettle();
      expect(find.text('Tema Tampilan'), findsOneWidget);
      await tester.tapAt(const Offset(20, 40));
      await tester.pumpAndSettle();

      // Pastikan kolom login tidak terisi kredensial dummy dan validasi Form berjalan
      await tester.ensureVisible(find.text('Masuk'));
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();
      expect(find.text('NISN, NIP, atau email wajib diisi.'), findsOneWidget);
      expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);
    },
  );

  testWidgets('Onboarding hanya tampil sekali saat pertama kali dibuka', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({'smk_onboarding_seen_v1': true});
    await tester.pumpWidget(const ESmkAmtApp(showSplash: false));
    await tester.pumpAndSettle();

    expect(find.text('Pantau kehadiran anak'), findsNothing);
    expect(find.text('Masuk Akun'), findsOneWidget);
  });

  testWidgets(
    'Sesi aktif tersimpan: Splash -> langsung ke Dashboard tanpa onboarding/login',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({
        'smk_onboarding_seen_v1': true,
        'smk_auth_token': 'tok_saved_session',
        'smk_user_role': 'student',
        'smk_last_synced_at': '07:00 WIB',
        'smk_portal_cache_json': jsonEncode({
          'student': {
            'nisn': '0099887766',
            'name': 'Ahmad Firli',
            'rombel': 'XI RPL A',
          },
        }),
      });

      await tester.pumpWidget(const ESmkAmtApp());
      expect(find.text('Smart SMK'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1100));
      await tester.pumpAndSettle();

      expect(find.text('Pantau kehadiran anak'), findsNothing);
      expect(find.text('Masuk Akun'), findsNothing);
      expect(find.text('Assalamualaikum'), findsOneWidget);
      expect(find.text('Ahmad Firli'), findsWidgets);
    },
  );

  testWidgets(
    'Alur Wali tersinkron (Beranda, Presensi, Amt Agent, Akademik, Profil, Dark Mode)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = AppState(initialAuthenticated: true);
      addTearDown(state.dispose);

      state.applyPortalPayload({
        'student': {
          'nisn': '0099887766',
          'name': 'Muhammad Zainal Arifin',
          'short_name': 'Zainal',
          'rombel': 'XI TJKT B',
          'unit_label': 'Putra',
          'jurusan': 'Teknik Jaringan Komputer',
          'jurusan_code': 'TJKT',
          'rfid_uid': 'RFID-TJKT-09',
          'academic_year': '2026/2027',
          'semester': 'Ganjil',
          'today_status': 'Hadir Tepat Waktu',
          'today_time_wib': '06:40:00 WIB',
          'gate_name': 'Gerbang Selatan',
          'homeroom_teacher': 'Budi Hartono, S.Kom.',
          'bk_counselor': 'Rahmawati, S.Pd.',
          'attendance_percent': '100.0%',
          'present_days_count': 12,
          'effective_days_count': 12,
          'late_count': 0,
          'absent_count': 0,
          'achievement_points': 75,
          'violation_points': 0,
          'gpa': '91.5',
          'competency_predicate': 'Kompeten Sangat Baik — TJKT',
          'is_present_today': true,
        },
        'gate_logs': [
          {
            'date_label': 'Senin, 21 Des 2026',
            'day_number': 21,
            'status': 'hadir',
            'tap_in_wib': '06:40:00 WIB',
            'tap_out_wib': '15:00:00 WIB',
            'gate_name': 'Gerbang Selatan',
            'note': 'Tap masuk terverifikasi',
          },
        ],
        'report_grades': const <Map<String, dynamic>>[],
        'weekly_schedule': [
          {
            'day': 'SABTU',
            'jp_slot': 'JP 1-2',
            'time_range': '07:30 - 09:00',
            'subject_code': 'TJKT-01',
            'subject': 'Administrasi Infrastruktur Jaringan',
            'teacher': 'Budi Hartono, S.Kom.',
            'room': 'Lab Jaringan',
          },
        ],
        'notifications': [
          {
            'id': 'notif_1',
            'category': 'tepat_waktu',
            'category_label': 'Hadir Tepat Waktu',
            'title': 'Tap Gerbang Masuk Tercatat',
            'body': 'Siswa tiba tepat waktu pukul 06:40 WIB.',
            'timestamp_wib': '06:40 WIB',
            'is_unread': true,
          },
        ],
      }, syncedAt: '09:15 WIB');

      await tester.pumpWidget(
        ListenableBuilder(
          listenable: state,
          builder: (context, _) => MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: state.themeMode,
            home: AppShell(state: state),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Assalamualaikum'), findsOneWidget);
      expect(find.text('Status Gerbang Hari Ini'), findsNothing);
      expect(find.text('Muhammad Zainal Arifin'), findsWidgets);
      expect(find.text('KARTU TANDA PELAJAR'), findsOneWidget);
      expect(find.byType(ColorfulQuickActionsCard), findsOneWidget);
      expect(find.byType(HomeBannerCarousel), findsOneWidget);
      expect(find.text('Ajukan Izin'), findsWidgets);
      expect(
        find.text('Kehadiran Hari Ini • Hadir Tepat Waktu'),
        findsOneWidget,
      );
      expect(find.text('Cek Presensi'), findsOneWidget);
      expect(find.text('Jadwal Pelajaran Pekan Ini'), findsOneWidget);
      expect(find.text('Pembimbing & Info Kelas'), findsOneWidget);

      // Uji tap Kartu Pelajar -> Halaman Edit Profil (tanpa section Kata Sandi & 1 input per baris)
      await tester.tap(find.byType(SmkStudentIdCard));
      await tester.pumpAndSettle();
      expect(find.text('Edit Profil'), findsOneWidget);
      expect(find.text('Keamanan Akun'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Tanggal Lahir (YYYY-MM-DD)'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      final tempatLahirY = tester.getTopLeft(find.text('Tempat Lahir')).dy;
      final tanggalLahirY = tester
          .getTopLeft(find.text('Tanggal Lahir (YYYY-MM-DD)'))
          .dy;
      expect(tanggalLahirY, greaterThan(tempatLahirY + 40));
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();

      // Offline banner saat luring
      state.setOffline(true, lastSynced: '09:15 WIB');
      await tester.pumpAndSettle();
      expect(find.byType(OfflineBanner), findsOneWidget);
      state.setOffline(false);
      await tester.pumpAndSettle();

      // Uji Kompas Kiblat & geser horizontal untuk Waktu Azan lewat SmoothPageRoute
      await tester.tap(find.text('Kompas Kiblat'));
      await tester.pumpAndSettle();
      expect(find.text('Kompas Arah Kiblat'), findsOneWidget);
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();

      await tester.drag(
        find.descendant(
          of: find.byType(ColorfulQuickActionsCard),
          matching: find.byType(ListView),
        ),
        const Offset(-220, 0),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Waktu Azan'));
      await tester.pumpAndSettle();
      expect(find.text('Waktu Azan & Ibadah'), findsOneWidget);
      expect(find.text('Waktu Shalat Berikutnya'), findsOneWidget);
      expect(find.text('Catatan Shalat Fardhu (Hari Ini)'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Uji Pengingat Sekarang'),
        160,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(find.text('Uji Pengingat Sekarang'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Uji Pengingat Sekarang'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Pengingat aktif'), findsOneWidget);
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();

      // Uji tab Presensi, Amt Agent, Akademik, dan Akun (semuanya pakai SmkUnderlineTabBar)
      await tester.tap(find.byTooltip('Presensi'));
      await tester.pumpAndSettle();
      expect(find.text('Presensi & Perizinan'), findsOneWidget);
      expect(find.byType(SmkUnderlineTabBar), findsWidgets);

      await tester.tap(find.byTooltip('Amt Agent'));
      await tester.pumpAndSettle();
      expect(find.text('Tap Gerbang Masuk Tercatat'), findsOneWidget);
      expect(find.byType(SmkUnderlineTabBar), findsWidgets);

      await tester.tap(find.byTooltip('Akademik'));
      await tester.pumpAndSettle();
      expect(find.text('Data Nilai Rapor Belum Tersedia'), findsOneWidget);
      expect(find.byIcon(Icons.inbox_outlined), findsWidgets);
      expect(find.byType(SmkUnderlineTabBar), findsWidgets);
      await tester.tap(find.text('Jadwal'));
      await tester.pumpAndSettle();
      expect(find.text('Administrasi Infrastruktur Jaringan'), findsWidgets);
      await tester.tap(find.text('Sabtu'));
      await tester.pumpAndSettle();
      expect(find.text('Administrasi Infrastruktur Jaringan'), findsWidgets);

      // Uji Akun (Settings modern, Detail Profil, Edit Biodata vs Keamanan Akun terpisah, & Dark Mode)
      await tester.tap(find.byTooltip('Akun'));
      await tester.pumpAndSettle();
      expect(find.text('Akun Saya'), findsOneWidget);
      expect(find.text('Edit Biodata'), findsOneWidget);
      expect(find.text('Keamanan Akun & Kata Sandi'), findsOneWidget);
      expect(find.text('Pengaturan Umum'), findsOneWidget);
      expect(find.text('Mode Gelap'), findsOneWidget);

      await tester.tap(find.text('Keamanan Akun & Kata Sandi'));
      await tester.pumpAndSettle();
      expect(find.text('Keamanan Akun'), findsWidgets);
      expect(find.text('Identitas Masuk'), findsOneWidget);
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Detail Profil Siswa'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Profil'), findsOneWidget);
      expect(find.text('Biodata'), findsOneWidget);
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mode Gelap'));
      await tester.pumpAndSettle();
      expect(state.themeMode, ThemeMode.dark);
    },
  );

  test('AppState.applyPortalPayload & normalisasi HTTPS URL server', () {
    expect(AppColors.canvasMobile, const Color(0xFFF5F7F5));
    expect(AppColors.surfaceCard, const Color(0xFFFFFFFF));
    expect(AppColors.info, const Color(0xFF1D5D8C));

    final state = AppState(initialAuthenticated: true);
    state.setApiBaseUrl('smk.sobatpermata.my.id/');
    expect(state.apiBaseUrl, 'https://smk.sobatpermata.my.id');

    state.agentMessages.add(
      AgentMessage(
        id: 'u_test_1',
        text: 'Jadwal hari Sabtu?',
        timestampWib: '08:00 WIB',
        isFromUser: true,
      ),
    );
    state.applyPortalPayload({
      'student': {'nisn': '123456', 'name': 'Uji Siswa'},
    }, syncedAt: '08:05 WIB');
    expect(state.agentMessages.any((m) => m.id == 'u_test_1'), isTrue);

    final prmEmpty = PermissionRequest.fromJson({'id': 'PRM-1'});
    expect(prmEmpty.attachmentName, isEmpty);
    expect(prmEmpty.attachmentUrl, isNull);

    final pamekasanTimes = PrayerTimeCalculator.calculateForDate(
      date: DateTime(2026, 12, 30),
      city: PrayerTimeCalculator.presetById('pamekasan'),
      ihtiyatiMinutes: 2,
    );
    expect(pamekasanTimes.length, 7);
    for (var i = 1; i < pamekasanTimes.length; i++) {
      expect(
        pamekasanTimes[i].minuteOfDay,
        greaterThan(pamekasanTimes[i - 1].minuteOfDay),
      );
    }

    state.dispose();
  });

  testWidgets(
    'Single-door dynamic UI untuk peran Staf & Tendik (tab Beranda, Pantau, Presensi, Akun)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({
        'smk_onboarding_seen_v1': true,
        'smk_auth_token': 'tok_staff_demo',
        'smk_user_role': 'staff',
        'smk_last_synced_at': '07:15 WIB',
        'smk_portal_cache_json': jsonEncode({
          'profile': {
            'id': 12,
            'name': 'Hendra Wijaya, A.Md.',
            'nip': '19920410',
            'unit': 'TU Putra',
            'role_label': 'Staf Tata Usaha',
            'position_title': 'Staf Administrasi',
            'work_unit': 'Tata Usaha',
            'campus_location': 'Kampus Utama',
            'rfid_uid': 'STF-001',
            'has_person_record': true,
          },
          'school_summary': {
            'total_students': 240,
            'present_students_today': 230,
            'late_students_today': 4,
            'total_teachers': 24,
            'present_teachers_today': 23,
            'total_staff': 8,
            'active_classes': 10,
            'pending_permits': 2,
            'approved_permits': 5,
            'total_taps_today': 253,
            'active_gates': 2,
            'institution_name': "SMK Al-Mujtama'",
          },
        }),
      });

      await tester.pumpWidget(const ESmkAmtApp(showSplash: false));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      // Beranda Staf memakai Kartu Identitas Pegawai & Tab dinamis tanpa Jurnal
      expect(find.text('KARTU IDENTITAS PEGAWAI'), findsOneWidget);
      expect(find.byTooltip('Beranda'), findsOneWidget);
      expect(find.byTooltip('Pantau'), findsOneWidget);
      expect(find.byTooltip('Presensi'), findsOneWidget);
      expect(find.byTooltip('Akun'), findsOneWidget);
      expect(find.byTooltip('Jurnal'), findsNothing);

      await tester.tap(find.byTooltip('Pantau'));
      await tester.pumpAndSettle();
      expect(find.text('Pantau Sekolah'), findsOneWidget);
      expect(find.text('Feed Gerbang'), findsWidgets);
      expect(find.text('Persetujuan Izin'), findsOneWidget);

      await tester.tap(find.byTooltip('Presensi'));
      await tester.pumpAndSettle();
      expect(find.text('Presensi Gerbang Staf'), findsOneWidget);

      await tester.tap(find.byTooltip('Akun'));
      await tester.pumpAndSettle();
      expect(find.text('Akun Staf'), findsOneWidget);
      expect(find.text('Keamanan Akun & Kata Sandi'), findsOneWidget);

      await tester.ensureVisible(find.text('Detail Profil Akun'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Detail Profil Akun'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Profil'), findsOneWidget);
      expect(find.text('Biodata'), findsOneWidget);
      expect(find.text('Penugasan & Unit'), findsOneWidget);
    },
  );

  testWidgets(
    'Single-door dynamic UI untuk peran Administrator (tab Beranda, Jurnal, Pantau, Akun)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({
        'smk_onboarding_seen_v1': true,
        'smk_auth_token': 'tok_admin_demo',
        'smk_user_role': 'admin',
        'smk_last_synced_at': '07:20 WIB',
        'smk_portal_cache_json': jsonEncode({
          'profile': {
            'id': 2,
            'name': 'Administrator Pusat',
            'username': 'admin',
            'unit': 'Semua Unit',
            'role_label': 'Administrator Pusat',
            'position_title': 'Administrator',
            'work_unit': 'Manajemen Pusat',
            'campus_location': 'SMKS Al-Mujtama',
            'has_person_record': false,
          },
          'school_summary': {
            'total_students': 240,
            'present_students_today': 230,
            'late_students_today': 4,
            'total_teachers': 24,
            'present_teachers_today': 23,
            'total_staff': 8,
            'active_classes': 10,
            'pending_permits': 0,
            'approved_permits': 5,
            'total_taps_today': 253,
            'active_gates': 2,
            'institution_name': "SMK Al-Mujtama'",
          },
        }),
      });

      await tester.pumpWidget(const ESmkAmtApp(showSplash: false));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      // Beranda Admin memakai Kartu Identitas Admin & Tab dinamis tanpa Presensi pribadi
      expect(find.text('KARTU IDENTITAS ADMIN'), findsOneWidget);
      expect(find.byTooltip('Beranda'), findsOneWidget);
      expect(find.byTooltip('Jurnal'), findsOneWidget);
      expect(find.byTooltip('Pantau'), findsOneWidget);
      expect(find.byTooltip('Akun'), findsOneWidget);
      expect(find.byTooltip('Presensi'), findsNothing);

      await tester.tap(find.byTooltip('Akun'));
      await tester.pumpAndSettle();
      expect(find.text('Akun Admin'), findsOneWidget);
    },
  );

  testWidgets(
    'Single-door dynamic UI untuk peran Guru (Kartu Pendidik, Jurnal, Presensi, Profil)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({
        'smk_onboarding_seen_v1': true,
        'smk_auth_token': 'tok_teacher_demo',
        'smk_user_role': 'teacher',
        'smk_last_synced_at': '07:25 WIB',
        'smk_portal_cache_json': jsonEncode({
          'teacher': {
            'name': 'Ust. Ahmad Fauzi, S.Pd.',
            'nip': '19880512',
            'unit': 'Putra',
            'main_subject': 'Matematika',
            'role_title': 'Guru Pengampu',
            'employment_status': 'GTY',
            'rfid_uid': 'GRU-019',
          },
        }),
      });

      await tester.pumpWidget(const ESmkAmtApp(showSplash: false));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      // Beranda Guru memakai Kartu Tanda Pendidik & banner carousel alami
      expect(find.text('KARTU TANDA PENDIDIK'), findsOneWidget);
      expect(find.byTooltip('Beranda'), findsOneWidget);
      expect(find.byTooltip('Jurnal'), findsOneWidget);
      expect(find.byTooltip('Presensi'), findsOneWidget);
      expect(find.byTooltip('Profil'), findsOneWidget);

      await tester.tap(find.byTooltip('Presensi'));
      await tester.pumpAndSettle();
      expect(find.text('Presensi Gerbang Guru'), findsOneWidget);

      await tester.tap(find.byTooltip('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Detail Profil Guru'), findsOneWidget);
      expect(find.text('Keamanan Akun & Kata Sandi'), findsOneWidget);

      await tester.ensureVisible(find.text('Detail Profil Guru'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Detail Profil Guru'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Profil'), findsOneWidget);
      expect(find.text('Biodata'), findsOneWidget);
    },
  );
}
