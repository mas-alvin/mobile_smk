import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/notification_stripe_card.dart';
import 'package:mobile_smk/core/widgets/status_badge.dart';
import 'package:mobile_smk/core/widgets/stripe_card.dart';
import 'package:mobile_smk/features/chat/live_chat_inbox_view.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/state/app_state.dart';

/// WL-NTF-01 & WL-NTF-02: Kotak Masuk Notifikasi Real-Time, Detail Panggilan BK, + Live Chat.
class WaliNotificationsScreen extends StatefulWidget {
  const WaliNotificationsScreen({super.key, required this.state});

  final AppState state;

  @override
  State<WaliNotificationsScreen> createState() =>
      _WaliNotificationsScreenState();
}

class _WaliNotificationsScreenState extends State<WaliNotificationsScreen> {
  NotificationCategory _filter = NotificationCategory.semua;

  @override
  Widget build(BuildContext context) {
    final subTab = widget.state.notificationsSubTab;

    return Column(
      children: [
        Container(
          width: double.infinity,
          color: AppColors.brandPrimary,
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + AppSpacing.md,
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            bottom: AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Notifikasi & Live Chat',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (subTab == 0)
                    TextButton(
                      onPressed: widget.state.markAllNotificationsRead,
                      child: const Text(
                        'Tandai Semua Dibaca',
                        style: TextStyle(
                          color: AppColors.brandAccentLime,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              PrecisionSegmentedControl(
                labels: [
                  'Notifikasi (${widget.state.unreadNotificationsCount})',
                  'Live Chat (${widget.state.unreadChatCount})',
                ],
                selectedIndex: subTab,
                onChanged: widget.state.setNotificationsSubTab,
              ),
            ],
          ),
        ),
        Expanded(
          child: subTab == 1
              ? LiveChatInboxView(state: widget.state)
              : _buildNotificationsFeed(context),
        ),
      ],
    );
  }

  Widget _buildNotificationsFeed(BuildContext context) {
    final items = widget.state.notifications.where((item) {
      if (_filter == NotificationCategory.semua) return true;
      return item.category == _filter;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterChip(
                label: 'Semua',
                selected: _filter == NotificationCategory.semua,
                onTap: () =>
                    setState(() => _filter = NotificationCategory.semua),
              ),
              const SizedBox(width: 6),
              _FilterChip(
                label: 'Tap Gerbang',
                selected: _filter == NotificationCategory.tapGerbang,
                onTap: () =>
                    setState(() => _filter = NotificationCategory.tapGerbang),
              ),
              const SizedBox(width: 6),
              _FilterChip(
                label: 'Terlambat/Alpa',
                selected: _filter == NotificationCategory.terlambatAlpa,
                onTap: () => setState(
                  () => _filter = NotificationCategory.terlambatAlpa,
                ),
              ),
              const SizedBox(width: 6),
              _FilterChip(
                label: 'Perizinan',
                selected: _filter == NotificationCategory.perizinan,
                onTap: () =>
                    setState(() => _filter = NotificationCategory.perizinan),
              ),
              const SizedBox(width: 6),
              _FilterChip(
                label: 'Panggilan BK',
                selected: _filter == NotificationCategory.panggilanBk,
                onTap: () =>
                    setState(() => _filter = NotificationCategory.panggilanBk),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (final item in items) ...[
          if (item.category == NotificationCategory.panggilanBk)
            _BkCallDetailCard(
              notification: item,
              onConfirm: () => _showBkDetailSheet(context, item),
            )
          else
            NotificationStripeCard(
              title: item.title,
              body: item.body,
              categoryLabel: item.categoryLabel,
              timestampWib: item.timestampWib,
              stripeColor: item.stripeColor,
              icon: item.icon,
              isUnread: item.isUnread,
              onTap: () => widget.state.markNotificationRead(item.id),
            ),
          const SizedBox(height: AppSpacing.sm + 2),
        ],
      ],
    );
  }

  void _showBkDetailSheet(BuildContext context, SchoolNotification item) {
    widget.state.markNotificationRead(item.id);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusSheet),
        ),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const StatusBadge(
                label: 'WL-NTF-02 • DETAIL PANGGILAN BK',
                textColor: AppColors.stripeRose,
                backgroundColor: AppColors.semanticAbsentBg,
                isMono: true,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(item.title, style: AppTypography.h2),
              const SizedBox(height: 6),
              Text(item.body, style: AppTypography.body),
              const SizedBox(height: AppSpacing.md),
              StripeCard(
                stripeColor: AppColors.stripeRose,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Konselor: ${item.counselorName ?? "Siti Aminah, S.Pd"}',
                      style: AppTypography.title,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Jadwal: ${item.meetingSchedule ?? "Kamis, 04 Des 2026 • 09:00 WIB"}',
                      style: AppTypography.mono,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: item.isBkConfirmed
                      ? null
                      : () {
                          widget.state.confirmBkMeeting(item.id);
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Konfirmasi hadir terkirim ke Guru BK.',
                              ),
                            ),
                          );
                        },
                  child: Text(
                    item.isBkConfirmed
                        ? 'Kehadiran Sudah Dikonfirmasi'
                        : 'Konfirmasi Hadir',
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BkCallDetailCard extends StatelessWidget {
  const _BkCallDetailCard({
    required this.notification,
    required this.onConfirm,
  });

  final SchoolNotification notification;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return StripeCard(
      stripeColor: AppColors.stripeRose,
      onTap: onConfirm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: StatusBadge(
                  label: notification.categoryLabel,
                  textColor: AppColors.stripeRose,
                  backgroundColor: AppColors.semanticAbsentBg,
                  icon: Icons.warning_amber_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                notification.timestampWib,
                style: AppTypography.mono.copyWith(fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(notification.title, style: AppTypography.title),
          const SizedBox(height: 4),
          Text(notification.body, style: AppTypography.body),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.surfaceCanvas,
              borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.person_outline_rounded,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${notification.counselorName ?? "Guru BK"} • ${notification.meetingSchedule ?? ""}',
                    style: AppTypography.caption,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onConfirm,
              child: Text(
                notification.isBkConfirmed
                    ? 'Kehadiran Dikonfirmasi ✓'
                    : 'Konfirmasi Hadir',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandPrimary : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
          border: Border.all(
            color: selected ? AppColors.brandPrimary : AppColors.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.caption.copyWith(
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textBody,
          ),
        ),
      ),
    );
  }
}
