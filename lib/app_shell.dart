import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/state_views.dart';
import 'package:mobile_smk/features/auth/login_screen.dart';
import 'package:mobile_smk/features/wali/wali_academic_screen.dart';
import 'package:mobile_smk/features/wali/wali_attendance_screen.dart';
import 'package:mobile_smk/features/wali/wali_home_screen.dart';
import 'package:mobile_smk/features/wali/wali_notifications_screen.dart';
import 'package:mobile_smk/features/wali/wali_profile_screen.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Shell utama Portal Wali Siswa SMK Al-Mujtama':
/// login akun siswa -> 5 tab bawah (Beranda, Presensi, Amt Agent, Akademik, Akun) tanpa hamburger menu.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final Widget rootScreen = !state.isAuthenticated
            ? LoginScreen(state: state)
            : Scaffold(
                backgroundColor: AppColors.canvasMobile,
                body: Column(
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
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeOutCubic,
                        transitionBuilder: (child, animation) {
                          final slide = Tween<Offset>(
                            begin: const Offset(0, 0.02),
                            end: Offset.zero,
                          ).animate(animation);
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(position: slide, child: child),
                          );
                        },
                        child: KeyedSubtree(
                          key: ValueKey<int>(state.waliTabIndex),
                          child: switch (state.waliTabIndex) {
                            0 => WaliHomeScreen(state: state),
                            1 => WaliAttendanceScreen(state: state),
                            2 => WaliNotificationsScreen(state: state),
                            3 => WaliAcademicScreen(state: state),
                            _ => WaliProfileScreen(state: state),
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                bottomNavigationBar: _WaliBottomNavBar(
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
                  borderRadius: BorderRadius.circular(AppSpacing.radiusModal),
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

class _WaliBottomNavBar extends StatelessWidget {
  const _WaliBottomNavBar({
    required this.currentIndex,
    required this.unreadCount,
    required this.onTap,
  });

  final int currentIndex;
  final int unreadCount;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final sideItems = [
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

    Widget buildNavItem(({
      int index,
      IconData icon,
      IconData activeIcon,
      String label,
    }) item) {
      final active = item.index == currentIndex;
      return Expanded(
        child: Semantics(
          button: true,
          selected: active,
          label: item.label,
          child: InkWell(
            onTap: () => onTap(item.index),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  curve: Curves.easeOutCubic,
                  width: 36,
                  height: 32,
                  decoration: BoxDecoration(
                    color: active ? AppColors.brandSoft : Colors.transparent,
                    borderRadius:
                        BorderRadius.circular(AppSpacing.radiusButton),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    active ? item.activeIcon : item.icon,
                    size: 20,
                    color:
                        active ? AppColors.brandPrimary : AppColors.neutral500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.minLabel.copyWith(
                    fontSize: 11,
                    letterSpacing: 0,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                    color:
                        active ? AppColors.brandPrimary : AppColors.neutral500,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        border: Border(top: BorderSide(color: AppColors.hairline)),
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 12,
            offset: Offset(0, -2),
          ),
        ],
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          SizedBox(
            height: 64,
            child: Row(
              children: [
                buildNavItem(sideItems[0]),
                buildNavItem(sideItems[1]),
                const SizedBox(width: 80),
                buildNavItem(sideItems[2]),
                buildNavItem(sideItems[3]),
              ],
            ),
          ),
          Positioned(
            top: -12,
            child: Semantics(
              button: true,
              selected: currentIndex == 2,
              label: unreadCount > 0
                  ? 'Amt Agent, $unreadCount pesan belum dibaca'
                  : 'Amt Agent',
              child: InkWell(
                onTap: () => onTap(2),
                customBorder: const CircleBorder(),
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: AppColors.surfaceCard,
                        shape: BoxShape.circle,
                        border: Border.fromBorderSide(
                          BorderSide(color: AppColors.hairline),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x14000000),
                            blurRadius: 16,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.brandPrimary,
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.support_agent_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Amt Agent',
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0,
                                height: 1.05,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (unreadCount > 0)
                      Positioned(
                        top: 2,
                        right: 2,
                        child: Container(
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.danger,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusChip,
                            ),
                            border: Border.all(
                              color: Colors.white,
                              width: 1.5,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '$unreadCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
