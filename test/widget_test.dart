import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/app_shell.dart';
import 'package:mobile_smk/core/theme/app_theme.dart';
import 'package:mobile_smk/core/widgets/attendance_status_card.dart';
import 'package:mobile_smk/core/widgets/notification_card.dart';
import 'package:mobile_smk/core/widgets/score_chip.dart';
import 'package:mobile_smk/core/widgets/state_views.dart';
import 'package:mobile_smk/main.dart';
import 'package:mobile_smk/state/app_state.dart';

void main() {
  testWidgets(
      'Splash logo SMK -> Login akun siswa -> Beranda Unslop tanpa hamburger menu (375px)',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ESmkAmtApp());
    // Splash tampil dengan logo & nama aplikasi
    expect(find.text('e-SMK Al-Mujtama\''), findsOneWidget);
    expect(find.text('Portal Wali Siswa'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    // Layar Awalan (Welcome / Onboarding) sebelum Login
    expect(find.text('Selamat Datang di e-SMK'), findsOneWidget);
    expect(find.text('Masuk ke Akun'), findsOneWidget);
    await tester.tap(find.text('Masuk ke Akun'));
    await tester.pumpAndSettle();

    // Layar Login Minimalis + tombol Continue with Google
    expect(find.text('Masuk Akun'), findsOneWidget);
    expect(find.text('NISN / Username'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    // Beranda Wali Siswa: Kartu Pelajar ringkas tanpa NISN/RFID/Unit & Akses Cepat 6 menu
    expect(find.byIcon(Icons.menu_rounded), findsNothing);
    expect(find.byType(AttendanceStatusCard), findsNothing);
    expect(find.text('Alfiansyah'), findsWidgets);
    expect(find.text('Pengembangan Perangkat Lunak & Gim'), findsOneWidget);
    expect(find.text('Rapor 89.4'), findsOneWidget);
    expect(find.text('0081234567'), findsNothing);
    expect(find.text('RFID-SMK-001'), findsNothing);
    expect(find.text('Akses Cepat'), findsOneWidget);
    expect(find.text('Nilai Rapor'), findsOneWidget);
    expect(find.text('Jadwal'), findsOneWidget);
    expect(find.text('Kalender'), findsOneWidget);
    expect(find.text('Kompas'), findsOneWidget);
    expect(find.text('Waktu Azan'), findsOneWidget);

    // Buka Halaman Penuh Kompas & Pengingat Waktu Azan
    await tester.tap(find.text('Kompas'));
    await tester.pumpAndSettle();
    expect(find.text('Kompas Arah Kiblat'), findsOneWidget);
    expect(find.text('Arahkan ke Kiblat'), findsOneWidget);
    await tester.tap(find.text('Arahkan ke Kiblat'));
    await tester.pumpAndSettle();
    expect(find.textContaining('tepat ke arah Kiblat'), findsOneWidget);
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Waktu Azan'));
    await tester.pumpAndSettle();
    expect(find.text('Pengingat Waktu Azan'), findsOneWidget);
    expect(find.text('Jadwal Shalat Harian'), findsOneWidget);
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();

    // Floating navbar: item aktif memunculkan nama menunya ('Beranda'), item non-aktif ikon saja
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.byTooltip('Beranda'), findsOneWidget);
    expect(find.byTooltip('Presensi'), findsOneWidget);
    expect(find.byTooltip('Amt Agent'), findsOneWidget);
    expect(find.byTooltip('Akademik'), findsOneWidget);
    expect(find.byTooltip('Akun'), findsOneWidget);

    // Pastikan sisa konten template lama sudah bersih
    expect(find.textContaining('MA èMAS'), findsNothing);
    expect(find.textContaining('An Nur Agent'), findsNothing);
    expect(find.text('Masuk sebagai Guru'), findsNothing);

    // Gulir ke bagian Kehadiran & Pesan Sistem Sekolah
    await tester.drag(find.byType(ListView).first, const Offset(0, -450));
    await tester.pumpAndSettle();
    expect(find.text('Kehadiran Desember 2026'), findsOneWidget);
    expect(find.text('Gerbang Sekolah RFID'), findsOneWidget);
    expect(find.text('Pesan Sistem Sekolah'), findsOneWidget);
  });

  testWidgets(
      'Alur Presensi & Izin, Amt Agent, Akademik (Rapor/Jadwal/Kalender), dan Akun (360dp + dynamic type)',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState(initialAuthenticated: true);
    addTearDown(state.dispose);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.2)),
        child: MaterialApp(
          theme: AppTheme.light,
          home: AppShell(state: state),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Banner offline
    state.setOffline(true, lastSynced: '08:14 WIB');
    await tester.pumpAndSettle();
    expect(find.byType(OfflineBanner), findsOneWidget);

    // Tab Presensi & Form Ajukan Izin
    await tester.tap(find.byTooltip('Presensi'));
    await tester.pumpAndSettle();
    expect(find.text('Scan Masuk'), findsOneWidget);
    await tester.tap(find.text('Ajukan Izin'));
    await tester.pumpAndSettle();
    expect(find.text('Ajukan Izin / Sakit'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField).last,
      'Demam sejak malam dan perlu istirahat.',
    );
    await tester.ensureVisible(find.text('Kirim Pengajuan Izin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kirim Pengajuan Izin'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Tab Amt Agent: Pesan Absen & Tanya Amt Agent
    await tester.tap(find.byTooltip('Amt Agent'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationCard), findsWidgets);
    expect(find.text('Tepat Waktu'), findsWidgets);
    expect(find.text('Terlambat'), findsWidgets);
    expect(find.text('Tidak Hadir'), findsWidgets);

    await tester.tap(find.text('Tanya Amt Agent'));
    await tester.pumpAndSettle();
    // Saat di halaman chatbot, navbar bawah tersembunyi dan muncul tombol Kembali di pojok kiri atas
    expect(find.byTooltip('Akademik'), findsNothing);
    expect(find.byTooltip('Kembali'), findsOneWidget);
    await tester.tap(find.text('Status absen hari ini'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Gerbang Utama Putra #01'), findsWidgets);

    // Ketuk tombol Kembali di pojok kiri atas untuk memunculkan kembali navbar bawah
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Akademik'), findsOneWidget);

    // Tab Akademik: Nilai Rapor, Jadwal, Kalender
    await tester.tap(find.byTooltip('Akademik'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.byType(ScoreChip), findsWidgets);

    await tester.tap(find.text('Jadwal'));
    await tester.pumpAndSettle();
    expect(find.text('Pemrograman Web & API'), findsWidgets);

    await tester.tap(find.text('Kalender'));
    await tester.pumpAndSettle();
    expect(find.text('Desember 2026'), findsOneWidget);
    expect(find.text('Penilaian Akhir Semester (PAS) Ganjil'), findsOneWidget);

    // Tab Akun (header gelombang 'Profil Siswa', menu daftar vertikal, & Logout)
    await tester.tap(find.byTooltip('Akun'));
    await tester.pumpAndSettle();
    expect(find.text('Profil Siswa'), findsOneWidget);
    expect(find.text('Data Akademik Siswa'), findsOneWidget);
    await tester.tap(find.text('Data Akademik Siswa'));
    await tester.pumpAndSettle();
    expect(find.text('Ahmad Fauzi, S.Kom., M.T.'), findsOneWidget);
    Navigator.of(tester.element(find.text('Ahmad Fauzi, S.Kom., M.T.'))).pop();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Keluar dari Akun Siswa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar dari Akun Siswa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk Akun'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
  });

  test('AppState.applyPortalPayload menghidrasi data nyata SMK Pro & normalisasi Server URL', () {
    final state = AppState(initialAuthenticated: true);
    state.setApiBaseUrl('smk.sobatpermata.my.id/');
    expect(state.apiBaseUrl, 'http://smk.sobatpermata.my.id');

    state.applyPortalPayload({
      'student': {
        'nisn': '0099887766',
        'name': 'Muhammad Zainal Arifin',
        'short_name': 'Zainal',
        'rombel': 'XI TKJ B',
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
          'date_label': 'Jumat, 18 Des 2026',
          'day_number': 18,
          'status': 'hadir',
          'tap_in_wib': '06:40:00 WIB',
          'tap_out_wib': '15:00:00 WIB',
          'gate_name': 'Gerbang Selatan',
          'note': 'Tap masuk terverifikasi',
        },
      ],
      'permission_types': [
        {'id': 7, 'code': 'SAKIT', 'name': 'Sakit Rawat Jalan'},
      ],
    }, syncedAt: '09:15 WIB');

    expect(state.activeStudent.name, 'Muhammad Zainal Arifin');
    expect(state.activeStudent.nisn, '0099887766');
    expect(state.activeStudent.rombel, 'XI TKJ B');
    expect(state.gateLogs.single.gateName, 'Gerbang Selatan');
    expect(state.permissionTypes.single.id, 7);
    expect(state.lastSyncedAt, '09:15 WIB');
    state.dispose();
  });
}
