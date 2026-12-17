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

    // Layar Login Akun Siswa
    expect(find.text('Masuk Akun Siswa'), findsOneWidget);
    expect(find.text('NISN atau Username Siswa'), findsOneWidget);
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    // Beranda Wali Siswa SMK Al-Mujtama'
    expect(find.byIcon(Icons.menu_rounded), findsNothing);
    expect(find.byType(AttendanceStatusCard), findsOneWidget);
    expect(find.text('Ahmad Raziqin'), findsOneWidget);
    expect(find.text('Akses Cepat'), findsOneWidget);
    expect(find.text('Nilai Rapor'), findsOneWidget);
    expect(find.text('Jadwal'), findsOneWidget);
    expect(find.text('Kalender'), findsOneWidget);

    // Bottom navigation 5 item (floating pill glassmorphic icon bar)
    expect(find.byTooltip('Beranda'), findsOneWidget);
    expect(find.byTooltip('Presensi'), findsOneWidget);
    expect(find.byTooltip('Amt Agent'), findsOneWidget);
    expect(find.byTooltip('Akademik'), findsOneWidget);
    expect(find.byTooltip('Akun'), findsOneWidget);

    // Pastikan sisa konten template lama sudah bersih
    expect(find.textContaining('MA èMAS'), findsNothing);
    expect(find.textContaining('An Nur Agent'), findsNothing);
    expect(find.text('Masuk sebagai Guru'), findsNothing);

    // Toggle Kartu Pelajar Digital (tombol berganti ke 'Status Tap' tanpa terpotong)
    await tester.tap(find.text('Kartu Pelajar'));
    await tester.pumpAndSettle();
    expect(find.text('Status Tap'), findsOneWidget);
    expect(find.text('Kartu Pelajar Digital'), findsOneWidget);
    expect(find.text('0081234567'), findsOneWidget);
    expect(find.text('RFID-SMK-001'), findsOneWidget);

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
    await tester.tap(find.text('Status absen hari ini'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Gerbang Utama Putra #01'), findsWidgets);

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

    expect(find.text('Masuk Akun Siswa'), findsOneWidget);
  });
}
