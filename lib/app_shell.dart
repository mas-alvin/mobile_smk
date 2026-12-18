import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/state_views.dart';
import 'package:mobile_smk/features/auth/login_screen.dart';
import 'package:mobile_smk/features/wali/wali_academic_screen.dart';
import 'package:mobile_smk/features/wali/wali_attendance_screen.dart';
import 'package:mobile_smk/features/wali/wali_home_screen.dart';
import 'package:mobile_smk/features/wali/wali_notifications_screen.dart';
import 'package:mobile_smk/features/wali/wali_profile_screen.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Shell utama Portal Wali Siswa SMK Al-Mujtama':
/// menggunakan kanvas mesh Glassmorphism Hijau + Kuning AMT dan floating capsule bottom navbar.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.state,
    this.onShowWelcome,
  });

  final AppState state;
  final VoidCallback? onShowWelcome;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final bool isChatbotActive =
            state.waliTabIndex == 2 && state.agentSubTab == 1;

        final Widget rootScreen = !state.isAuthenticated
            ? LoginScreen(state: state, onBackToWelcome: onShowWelcome)
            : Scaffold(
                backgroundColor: AppColors.canvasMobile,
                extendBody: true,
                body: GlassMeshBackdrop(
                  child: Column(
                    children: [
                      if (state.isOffline)
                        SafeArea(
                          bottom: false,
                          child: OfflineBanner(
                            lastSyncTime: state.lastSyncedAt,
                            onRetry: () => state.setOffline(false),
                          ),
                        ),
                      Expanded(
                        child: IndexedStack(
                          index: state.waliTabIndex.clamp(0, 4),
                          children: [
                            RepaintBoundary(child: WaliHomeScreen(state: state)),
                            RepaintBoundary(
                              child: WaliAttendanceScreen(state: state),
                            ),
                            RepaintBoundary(
                              child: WaliNotificationsScreen(state: state),
                            ),
                            RepaintBoundary(
                              child: WaliAcademicScreen(state: state),
                            ),
                            RepaintBoundary(
                              child: WaliProfileScreen(state: state),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                bottomNavigationBar: isChatbotActive
                    ? null
                    : _FloatingPillBottomNavBar(
                        currentIndex: state.waliTabIndex,
                        unreadCount: state.unreadNotificationsCount,
                        onTap: state.setWaliTabIndex,
                      ),
              );

        final screenWidth = MediaQuery.of(context).size.width;
        if (screenWidth > 520) {
          return Container(
            color: AppColors.neutral200,
            alignment: Alignment.center,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 412, maxHeight: 884),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.hairline),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: AppSpacing.elevation2,
                ),
                clipBehavior: Clip.antiAlias,
                child: rootScreen,
              ),
            ),
          );
        }
        return rootScreen;
      },
    );
  }
}

/// Floating Dark-Emerald Glass Pill Bottom Navbar (5 ikon rapi sesuai gambar referensi,
/// sorot lingkaran kaca + ikon Kuning AMT saat aktif).
class _FloatingPillBottomNavBar extends StatelessWidget {
  const _FloatingPillBottomNavBar({
    required this.currentIndex,
    required this.unreadCount,
    required this.onTap,
  });

  final int currentIndex;
  final int unreadCount;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        index: 0,
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: 'Beranda',
      ),
      (
        index: 1,
        icon: Icons.fact_check_outlined,
        activeIcon: Icons.fact_check_rounded,
        label: 'Presensi',
      ),
      (
        index: 2,
        icon: Icons.support_agent_outlined,
        activeIcon: Icons.support_agent_rounded,
        label: 'Amt Agent',
      ),
      (
        index: 3,
        icon: Icons.menu_book_outlined,
        activeIcon: Icons.menu_book_rounded,
        label: 'Akademik',
      ),
      (
        index: 4,
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: 'Akun',
      ),
    ];

    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.s16,
        0,
        AppSpacing.s16,
        bottomPad + AppSpacing.s12,
      ),
      child: RepaintBoundary(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            boxShadow: const [
              BoxShadow(
                color: Color(0x38062C1E),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Container(
            height: 62,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xF20B442F),
                  Color(0xF7062B1D),
                ],
              ),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.22),
                width: 1,
              ),
            ),
            child: Row(
              children: items.map((item) {
                final active = item.index == currentIndex;
                final showUnreadDot = item.index == 2 && unreadCount > 0;
                return Expanded(
                  flex: active ? 26 : 10,
                  child: _SimplePillNavItem(
                    icon: item.icon,
                    activeIcon: item.activeIcon,
                    label: item.label,
                    active: active,
                    showUnreadDot: showUnreadDot,
                    unreadCount: unreadCount,
                    onTap: () => onTap(item.index),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}

/// Item navigasi bawah sederhana: ketuk langsung pindah tab dan sorot kapsul aktif.
class _SimplePillNavItem extends StatelessWidget {
  const _SimplePillNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.active,
    required this.showUnreadDot,
    required this.unreadCount,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool active;
  final bool showUnreadDot;
  final int unreadCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: active,
        label: showUnreadDot ? '$label, $unreadCount belum dibaca' : label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(999),
            splashColor: AppColors.brandAccentYellow.withValues(alpha: 0.16),
            highlightColor: Colors.transparent,
            child: Container(
              height: 44,
              padding: EdgeInsets.symmetric(horizontal: active ? 6 : 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: active
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.brandAccentYellow.withValues(alpha: 0.24),
                          Colors.white.withValues(alpha: 0.12),
                        ],
                      )
                    : null,
                border: active
                    ? Border.all(
                        color: AppColors.brandAccentYellow
                            .withValues(alpha: 0.50),
                        width: 1.1,
                      )
                    : null,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        active ? activeIcon : icon,
                        size: 18,
                        color: active
                            ? AppColors.brandAccentYellow
                            : Colors.white.withValues(alpha: 0.78),
                      ),
                      if (showUnreadDot)
                        Positioned(
                          top: -2,
                          right: -3,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: AppColors.brandAccentYellow,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.brandDarkPine,
                                width: 1.4,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (active) ...[
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.brandAccentYellow,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
