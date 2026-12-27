import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/widgets/colorful_quick_actions_card.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/features/wali/adzan_schedule_screen.dart';
import 'package:mobile_smk/features/wali/qibla_compass_screen.dart';
import 'package:mobile_smk/features/wali/widgets/home_permission_sheet.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Akses Cepat horizontal multi-warna untuk Beranda Siswa / Wali,
/// mengikuti tata letak 5 ikon terlihat penuh + item ke-6 mengintip + indikator gulir kapsul.
class HomeQuickActions extends StatelessWidget {
  const HomeQuickActions({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final items = [
      QuickActionItem(
        icon: Icons.assignment_turned_in_rounded,
        label: 'Ajukan Izin',
        accentColor: const Color(0xFFEE4D2D),
        secondaryColor: const Color(0xFFFF7337),
        style: QuickActionStyle.solidGradient,
        badgeText: 'ONLINE',
        badgeColor: const Color(0xFFB91C1C),
        onTap: () => showAjukanIzinSheet(context, state),
      ),
      QuickActionItem(
        icon: Icons.workspace_premium_rounded,
        label: 'Nilai Rapor',
        accentColor: const Color(0xFF00897B),
        style: QuickActionStyle.cleanOutlined,
        topRightDotColor: const Color(0xFFF59E0B),
        onTap: () => state.openAcademicSubTab(0),
      ),
      QuickActionItem(
        icon: Icons.event_note_rounded,
        label: 'Jadwal Mapel',
        accentColor: const Color(0xFF2563EB),
        style: QuickActionStyle.softTinted,
        onTap: () => state.openAcademicSubTab(1),
      ),
      QuickActionItem(
        icon: Icons.calendar_month_rounded,
        label: 'Kalender Sekolah',
        accentColor: const Color(0xFFD97706),
        secondaryColor: const Color(0xFFF59E0B),
        style: QuickActionStyle.solidGradient,
        onTap: () => state.openAcademicSubTab(2),
      ),
      QuickActionItem(
        icon: Icons.explore_rounded,
        label: 'Kompas Kiblat',
        accentColor: const Color(0xFF7C3AED),
        style: QuickActionStyle.softTinted,
        onTap: () => Navigator.of(context).push(
          SmoothPageRoute<void>(
            builder: (_) => const QiblaCompassScreen(),
          ),
        ),
      ),
      QuickActionItem(
        icon: Icons.mosque_rounded,
        label: 'Waktu Azan',
        accentColor: const Color(0xFFE11D48),
        secondaryColor: const Color(0xFFF43F5E),
        style: QuickActionStyle.solidGradient,
        badgeText: '5 WAKTU',
        badgeColor: const Color(0xFF881337),
        onTap: () => Navigator.of(context).push(
          SmoothPageRoute<void>(
            builder: (_) => const AdzanScheduleScreen(),
          ),
        ),
      ),
      QuickActionItem(
        icon: Icons.smart_toy_rounded,
        label: 'Tanya Agent',
        accentColor: const Color(0xFF0284C7),
        style: QuickActionStyle.cleanOutlined,
        badgeText: 'LIVE',
        badgeColor: const Color(0xFF047857),
        onTap: () => state.openAmtAgent(subTab: 1),
      ),
    ];

    return ColorfulQuickActionsCard(items: items);
  }
}
