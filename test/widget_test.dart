import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/app_shell.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_theme.dart';
import 'package:mobile_smk/core/widgets/colorful_quick_actions_card.dart';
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
    'Splash Smart SMK -> Welcome -> Validasi Form Login kosong (375px)',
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

      expect(find.text('Selamat Datang di Smart SMK'), findsOneWidget);
      expect(find.text('Masuk ke Akun'), findsOneWidget);
      await tester.tap(find.text('Masuk ke Akun'));
      await tester.pumpAndSettle();

      expect(find.text('Masuk Akun'), findsOneWidget);
      expect(find.text('NISN / NIP / Email'), findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);

      // Pastikan kolom login tidak terisi kredensial dummy dan validasi Form berjalan
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();
      expect(find.text('NISN, NIP, atau email wajib diisi.'), findsOneWidget);
      expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);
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
      expect(find.text('Ajukan Izin'), findsOneWidget);
      expect(find.text('CEK PRESENSI'), findsOneWidget);
      expect(find.text('Jadwal Pelajaran Pekan Ini'), findsOneWidget);
      expect(find.text('Pembimbing & Info Kelas'), findsOneWidget);

      // Uji tap Kartu Pelajar -> Halaman Edit Profil (top bar rata minimal + 1 input per baris)
      await tester.tap(find.byType(SmkStudentIdCard));
      await tester.pumpAndSettle();
      expect(find.text('Edit Profil'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Tanggal Lahir (YYYY-MM-DD)'),
        100,
      );
      await tester.pumpAndSettle();
      final tempatLahirY = tester.getTopLeft(find.text('Tempat Lahir')).dy;
      final tanggalLahirY =
          tester.getTopLeft(find.text('Tanggal Lahir (YYYY-MM-DD)')).dy;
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
      expect(find.text('Pengingat Waktu Azan'), findsOneWidget);
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();

      // Uji tab Presensi, Amt Agent, Akademik, dan Akun
      await tester.tap(find.byTooltip('Presensi'));
      await tester.pumpAndSettle();
      expect(find.text('Presensi & Perizinan'), findsOneWidget);

      await tester.tap(find.byTooltip('Amt Agent'));
      await tester.pumpAndSettle();
      expect(find.text('Tap Gerbang Masuk Tercatat'), findsOneWidget);

      await tester.tap(find.byTooltip('Akademik'));
      await tester.pumpAndSettle();
      expect(find.text('Data Nilai Rapor Belum Tersedia'), findsOneWidget);
      await tester.tap(find.text('Jadwal'));
      await tester.pumpAndSettle();
      expect(find.text('Administrasi Infrastruktur Jaringan'), findsWidgets);
      await tester.tap(find.text('Sabtu'));
      await tester.pumpAndSettle();
      expect(find.text('Administrasi Infrastruktur Jaringan'), findsWidgets);

      // Uji Akun (Settings modern, Detail Profil Overview, & Switch Mode Gelap)
      await tester.tap(find.byTooltip('Akun'));
      await tester.pumpAndSettle();
      expect(find.text('Akun Saya'), findsOneWidget);
      expect(find.text('Pengaturan Umum'), findsOneWidget);
      expect(find.text('Mode Gelap'), findsOneWidget);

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
    expect(AppColors.canvasMobile, const Color(0xFFFFFFFF));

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

    state.dispose();
  });
}
