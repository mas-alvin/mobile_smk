import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/main.dart';

void main() {
  testWidgets('Wali Home renders key E-SMK AMT content and 5 bottom tabs',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ESmkAmtApp(enableAutoChatStream: false));
    await tester.pumpAndSettle();

    expect(find.text('Randi Pangalila • XII PPLG 1 Putra'), findsOneWidget);
    expect(find.textContaining('0081234567'), findsWidgets);
    expect(find.textContaining('Gate Utama Putra #01'), findsWidgets);
    expect(find.text('96.8%'), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Presensi'), findsOneWidget);
    expect(find.text('Notifikasi'), findsOneWidget);
    expect(find.text('Akademik'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
  });

  testWidgets('Live Chat receives automated incoming message and marks as read',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ESmkAmtApp(enableAutoChatStream: false));
    await tester.pumpAndSettle();

    // Tap quick action Live Chat
    await tester.tap(find.text('Live Chat'));
    await tester.pumpAndSettle();

    expect(find.text('Live Chat Otomatis Aktif'), findsOneWidget);

    // Trigger automated incoming message
    await tester.tap(find.text('Tes Pesan'));
    await tester.pumpAndSettle();

    // Banner pesan masuk otomatis muncul
    expect(find.text('Baca'), findsOneWidget);

    // Buka thread via tombol Baca
    await tester.tap(find.text('Baca'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Laporan harian BK hari ini'), findsOneWidget);
    expect(find.text('Dibaca'), findsWidgets);
  });

  testWidgets('Presensi calendar, Akademik, and Guru/BK workspace work cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ESmkAmtApp(enableAutoChatStream: false));
    await tester.pumpAndSettle();

    // Presensi & Kalender Desember 2026
    await tester.tap(find.text('Presensi'));
    await tester.pumpAndSettle();
    expect(find.text('Desember 2026'), findsOneWidget);

    // Akademik & Nilai
    await tester.tap(find.text('Akademik'));
    await tester.pumpAndSettle();
    expect(find.text('89.4'), findsOneWidget);
    expect(find.text('Pemrograman Web & Mobile'), findsOneWidget);

    // Switch ke Workspace Guru & BK via Profil
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Beralih ke Workspace Guru & BK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beralih ke Workspace Guru & BK'));
    await tester.pumpAndSettle();

    expect(find.text('Workspace Guru & BK'), findsOneWidget);
    expect(find.text('Ahmad Fathoni'), findsOneWidget);

    // Pindah ke tab Guru Mapel & uji Tarik Status Gerbang & Izin
    await tester.tap(find.text('Guru Mapel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tarik Status Gerbang & Izin'));
    await tester.pumpAndSettle();
    expect(find.text('Tersinkron Gerbang'), findsOneWidget);
  });
}
