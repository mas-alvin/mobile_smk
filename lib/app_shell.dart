import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/features/chat/live_chat_thread_screen.dart';
import 'package:mobile_smk/features/guru/guru_workspace_screen.dart';
import 'package:mobile_smk/features/wali/wali_academic_screen.dart';
import 'package:mobile_smk/features/wali/wali_attendance_screen.dart';
import 'package:mobile_smk/features/wali/wali_home_screen.dart';
import 'package:mobile_smk/features/wali/wali_notifications_screen.dart';
import 'package:mobile_smk/features/wali/wali_profile_screen.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Shell utama aplikasi E-SMK AMT Mobile dengan 5 tab Wali Murid, Mode Guru/BK,
/// dan banner penerima pesan masuk otomatis Live Chat.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final isGuruMode = state.workspaceMode == AppWorkspaceMode.guru;
        final bannerMessage = state.latestIncomingBanner;
        final bannerThreadId = state.latestIncomingThreadId;

        Widget activeContent = isGuruMode
            ? GuruWorkspaceScreen(state: state)
            : IndexedStack(
                index: state.waliTabIndex,
                children: [
                  WaliHomeScreen(state: state),
                  WaliAttendanceScreen(state: state),
                  WaliNotificationsScreen(state: state),
                  WaliAcademicScreen(state: state),
                  WaliProfileScreen(state: state),
                ],
              );

        final scaffold = Scaffold(
          backgroundColor: AppColors.surfaceCanvas,
          body: Stack(
            children: [
              activeContent,
              if (bannerMessage != null && bannerThreadId != null)
                Positioned(
                  top: MediaQuery.of(context).padding.top + 8,
                  left: 12,
                  right: 12,
                  child: _IncomingLiveChatBanner(
                    message: bannerMessage,
                    onRead: () {
                      state.markThreadAsRead(bannerThreadId);
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => LiveChatThreadScreen(
                            state: state,
                            threadId: bannerThreadId,
                          ),
                        ),
                      );
                    },
                    onDismiss: state.dismissIncomingBanner,
                  ),
                ),
            ],
          ),
          bottomNavigationBar: isGuruMode
              ? null
              : _WaliBottomNavBar(
                  currentIndex: state.waliTabIndex,
                  unreadCount: state.totalInboxUnreadCount,
                  onTap: state.setWaliTabIndex,
                ),
        );

        final screenWidth = MediaQuery.of(context).size.width;
        if (screenWidth > 520) {
          return Container(
            color: const Color(0xFFE2E8F0),
            alignment: Alignment.center,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 412, maxHeight: 860),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.borderSubtle),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSheet),
                ),
                clipBehavior: Clip.antiAlias,
                child: scaffold,
              ),
            ),
          );
        }
        return scaffold;
      },
    );
  }
}

class _IncomingLiveChatBanner extends StatelessWidget {
  const _IncomingLiveChatBanner({
    required this.message,
    required this.onRead,
    required this.onDismiss,
  });

  final ChatMessage message;
  final VoidCallback onRead;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.brandPrimaryHover,
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          border: Border.all(color: AppColors.brandAccentLime, width: 1.2),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.mark_chat_unread_rounded,
              color: AppColors.brandAccentLime,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pesan Masuk Otomatis • ${message.senderName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.brandAccentLime,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message.text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: onRead,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.ctaPrimary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                minimumSize: Size.zero,
              ),
              child: const Text('Baca', style: TextStyle(fontSize: 11.5)),
            ),
            const SizedBox(width: 4),
            InkWell(
              onTap: onDismiss,
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(Icons.close, color: Colors.white70, size: 16),
              ),
            ),
          ],
        ),
      ),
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
    final items = [
      (icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Beranda'),
      (
        icon: Icons.fact_check_outlined,
        activeIcon: Icons.fact_check_rounded,
        label: 'Presensi',
      ),
      (
        icon: Icons.notifications_none_rounded,
        activeIcon: Icons.notifications_rounded,
        label: 'Notifikasi',
      ),
      (
        icon: Icons.menu_book_outlined,
        activeIcon: Icons.menu_book_rounded,
        label: 'Akademik',
      ),
      (
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: 'Profil',
      ),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        border: Border(top: BorderSide(color: AppColors.borderSubtle)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom,
      ),
      child: SizedBox(
        height: 62,
        child: Row(
          children: List.generate(items.length, (idx) {
            final item = items[idx];
            final active = idx == currentIndex;
            return Expanded(
              child: InkWell(
                onTap: () => onTap(idx),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Icon(
                          active ? item.activeIcon : item.icon,
                          size: 22,
                          color: active
                              ? AppColors.brandPrimary
                              : AppColors.textSecondary,
                        ),
                        if (idx == 2 && unreadCount > 0)
                          Positioned(
                            right: -7,
                            top: -4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.stripeRose,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '$unreadCount',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.label,
                      style: AppTypography.caption.copyWith(
                        fontSize: 11,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        color: active
                            ? AppColors.brandPrimary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
