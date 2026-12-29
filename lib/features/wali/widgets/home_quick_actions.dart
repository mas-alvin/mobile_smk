import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/widgets/colorful_quick_actions_card.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/features/wali/adzan_schedule_screen.dart';
import 'package:mobile_smk/features/wali/qibla_compass_screen.dart';
import 'package:mobile_smk/features/wali/widgets/home_permission_sheet.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Akses Cepat Beranda Siswa / Wali dengan harmoni tonal Split-Complementary
/// (Emerald, Academic Sapphire, & Satin Gold) tanpa badge teks dekoratif berlebih.
class HomeQuickActions extends StatelessWidget {
  const HomeQuickActions({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final unread = state.unreadNotificationsCount;
    final items = [
      QuickActionItem(
        icon: Icons.assignment_turned_in_rounded,
        label: 'Ajukan Izin',
        accentColor: AppColors.brandPrimary,
        style: QuickActionStyle.solidGradient,
        onTap: () => showAjukanIzinSheet(context, state),
      ),
      QuickActionItem(
        icon: Icons.workspace_premium_outlined,
        label: 'Nilai Rapor',
        accentColor: AppColors.accentSapphire,
        style: QuickActionStyle.softTinted,
        onTap: () => state.openAcademicSubTab(0),
      ),
      QuickActionItem(
        icon: Icons.event_note_outlined,
        label: 'Jadwal Mapel',
        accentColor: AppColors.accentSapphire,
        style: QuickActionStyle.softTinted,
        onTap: () => state.openAcademicSubTab(1),
      ),
      QuickActionItem(
        icon: Icons.calendar_month_outlined,
        label: 'Kalender Sekolah',
        accentColor: AppColors.brandAccentGoldText,
        style: QuickActionStyle.softTinted,
        onTap: () => state.openAcademicSubTab(2),
      ),
      QuickActionItem(
        icon: Icons.explore_outlined,
        label: 'Kompas Kiblat',
        accentColor: AppColors.brandEmerald,
        style: QuickActionStyle.cleanOutlined,
        onTap: () => Navigator.of(context).push(
          SmoothPageRoute<void>(
            builder: (_) => const QiblaCompassScreen(),
          ),
        ),
      ),
      QuickActionItem(
        icon: Icons.mosque_outlined,
        label: 'Waktu Azan',
        accentColor: AppColors.brandAccentGoldText,
        style: QuickActionStyle.cleanOutlined,
        onTap: () => Navigator.of(context).push(
          SmoothPageRoute<void>(
            builder: (_) => const AdzanScheduleScreen(),
          ),
        ),
      ),
      QuickActionItem(
        icon: Icons.forum_outlined,
        label: 'Tanya Agent',
        accentColor: AppColors.brandEmerald,
        style: QuickActionStyle.softTinted,
        topRightDotColor: unread > 0 ? AppColors.accentTerracotta : null,
        onTap: () => state.openAmtAgent(subTab: 1),
      ),
    ];

    return ColorfulQuickActionsCard(items: items);
  }
}
