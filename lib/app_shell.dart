import 'dart:ui';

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
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeOutCubic,
                          transitionBuilder: (child, animation) {
                            final slide = Tween<Offset>(
                              begin: const Offset(0, 0.02),
                              end: Offset.zero,
                            ).animate(animation);
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: slide,
                                child: child,
                              ),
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
                ),
                bottomNavigationBar: _FloatingPillBottomNavBar(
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
        AppSpacing.s20,
        0,
        AppSpacing.s20,
        bottomPad + AppSpacing.s12,
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33062C1E),
              blurRadius: 24,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xEA0B442F),
                    Color(0xF0062B1D),
                  ],
                ),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.18),
                  width: 1,
                ),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final slotWidth = constraints.maxWidth / items.length;
                  const indicatorSize = 46.0;
                  final leftOffset =
                      (currentIndex * slotWidth) + (slotWidth - indicatorSize) / 2;

                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Sorot lingkaran kaca aktif yang meluncur mulus saat tab berpindah
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutCubic,
                        left: leftOffset,
                        top: (64 - indicatorSize) / 2,
                        width: indicatorSize,
                        height: indicatorSize,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColors.brandAccentYellow
                                    .withValues(alpha: 0.22),
                                Colors.white.withValues(alpha: 0.10),
                              ],
                            ),
                            border: Border.all(
                              color: AppColors.brandAccentYellow
                                  .withValues(alpha: 0.45),
                              width: 1.1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.brandAccentYellow
                                    .withValues(alpha: 0.20),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: items.map((item) {
                          final active = item.index == currentIndex;
                          final showUnreadDot =
                              item.index == 2 && unreadCount > 0;
                          return Expanded(
                            child: _AnimatedPillNavItem(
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
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Item ikon bottom bar dengan animasi tekan, pantulan pegas (spring bounce),
/// serta pendar cincin kuning AMT saat diklik.
class _AnimatedPillNavItem extends StatefulWidget {
  const _AnimatedPillNavItem({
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
  State<_AnimatedPillNavItem> createState() => _AnimatedPillNavItemState();
}

class _AnimatedPillNavItemState extends State<_AnimatedPillNavItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clickCtrl;
  late final Animation<double> _bounceScale;
  late final Animation<double> _rippleScale;
  late final Animation<double> _rippleOpacity;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _clickCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
    _bounceScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.84)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 22,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 0.84, end: 1.20)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 46,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.20, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 32,
      ),
    ]).animate(_clickCtrl);
    _rippleScale = Tween<double>(begin: 0.72, end: 1.38).animate(
      CurvedAnimation(parent: _clickCtrl, curve: Curves.easeOutCubic),
    );
    _rippleOpacity = Tween<double>(begin: 0.55, end: 0.0).animate(
      CurvedAnimation(parent: _clickCtrl, curve: Curves.easeOut),
    );
  }

  @override
  void didUpdateWidget(covariant _AnimatedPillNavItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active && !_clickCtrl.isAnimating) {
      _clickCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _clickCtrl.dispose();
    super.dispose();
  }

  void _handleTap() {
    setState(() => _pressed = false);
    _clickCtrl.forward(from: 0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.label,
      child: Semantics(
        button: true,
        selected: widget.active,
        label: widget.showUnreadDot
            ? '${widget.label}, ${widget.unreadCount} belum dibaca'
            : widget.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: _handleTap,
          child: Center(
            child: AnimatedScale(
              scale: _pressed ? 0.86 : 1.0,
              duration: const Duration(milliseconds: 80),
              curve: Curves.easeOut,
              child: AnimatedBuilder(
                animation: _clickCtrl,
                builder: (context, child) {
                  return Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      if (_clickCtrl.isAnimating)
                        Transform.scale(
                          scale: _rippleScale.value,
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.brandAccentYellow.withValues(
                                  alpha: _rippleOpacity.value,
                                ),
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      Transform.scale(
                        scale: _clickCtrl.isAnimating ? _bounceScale.value : 1.0,
                        child: child,
                      ),
                    ],
                  );
                },
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Icon(
                          widget.active ? widget.activeIcon : widget.icon,
                          key: ValueKey<bool>(widget.active),
                          size: 22,
                          color: widget.active
                              ? AppColors.brandAccentYellow
                              : Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                      if (widget.showUnreadDot)
                        Positioned(
                          top: 6,
                          right: 6,
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: AppColors.brandAccentYellow,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.brandDarkPine,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
