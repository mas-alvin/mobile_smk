import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/notification_card.dart';
import 'package:mobile_smk/core/widgets/state_views.dart';
import 'package:mobile_smk/core/widgets/status_badge.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Halaman Amt Agent: kotak masuk resmi pesan sistem absensi sekolah
/// (Hadir Tepat Waktu, Terlambat, Tidak Hadir, Perizinan) serta tanya-jawab cepat seputar siswa.
class WaliNotificationsScreen extends StatefulWidget {
  const WaliNotificationsScreen({super.key, required this.state});

  final AppState state;

  @override
  State<WaliNotificationsScreen> createState() =>
      _WaliNotificationsScreenState();
}

class _WaliNotificationsScreenState extends State<WaliNotificationsScreen> {
  NotificationCategory _filter = NotificationCategory.semua;
  final TextEditingController _queryController = TextEditingController();

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subTab = widget.state.agentSubTab;

    return Column(
      children: [
        SmkRoundedHeader(
          bottomRadius: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    padding: const EdgeInsets.all(AppSpacing.s4),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusButton),
                    ),
                    child: Image.asset(
                      'assets/images/logo_al_mujtama.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Amt Agent',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Pesan Sistem Sekolah & Info Siswa',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (subTab == 0)
                    TextButton(
                      onPressed: widget.state.markAllNotificationsRead,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s8,
                        ),
                        minimumSize: const Size(48, 40),
                      ),
                      child: const Text(
                        'Tandai Dibaca',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.s12),
              PrecisionSegmentedControl(
                darkSurface: true,
                labels: [
                  'Pesan Absen (${widget.state.unreadNotificationsCount})',
                  'Tanya Amt Agent',
                ],
                selectedIndex: subTab,
                onChanged: widget.state.setAgentSubTab,
              ),
            ],
          ),
        ),
        Expanded(
          child: subTab == 1
              ? _buildAgentAssistantView(context)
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
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s16,
        AppSpacing.s16,
        108,
      ),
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
              const SizedBox(width: AppSpacing.s8),
              _FilterChip(
                label: 'Tepat Waktu',
                selected: _filter == NotificationCategory.tepatWaktu,
                onTap: () =>
                    setState(() => _filter = NotificationCategory.tepatWaktu),
              ),
              const SizedBox(width: AppSpacing.s8),
              _FilterChip(
                label: 'Terlambat',
                selected: _filter == NotificationCategory.terlambat,
                onTap: () =>
                    setState(() => _filter = NotificationCategory.terlambat),
              ),
              const SizedBox(width: AppSpacing.s8),
              _FilterChip(
                label: 'Tidak Hadir',
                selected: _filter == NotificationCategory.tidakHadir,
                onTap: () =>
                    setState(() => _filter = NotificationCategory.tidakHadir),
              ),
              const SizedBox(width: AppSpacing.s8),
              _FilterChip(
                label: 'Perizinan',
                selected: _filter == NotificationCategory.perizinan,
                onTap: () =>
                    setState(() => _filter = NotificationCategory.perizinan),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s16),
        if (items.isEmpty)
          EmptyStateCard(
            title: 'Belum Ada Pesan',
            description:
                'Pesan kehadiran tepat waktu, keterlambatan, tidak hadir, dan izin akan tampil di sini.',
            icon: Icons.notifications_none_rounded,
            actionLabel: 'Lihat Semua Kategori',
            onActionTap: () =>
                setState(() => _filter = NotificationCategory.semua),
          )
        else
          SmoothEntrance(
            child: Column(
              children: [
                for (final item in items) ...[
                  NotificationCard(
                    title: item.title,
                    description: item.body,
                    categoryLabel: item.categoryLabel,
                    timestamp: item.timestampWib,
                    tone: item.category == NotificationCategory.tidakHadir
                        ? NotificationTone.critical
                        : (item.category == NotificationCategory.terlambat
                            ? NotificationTone.warning
                            : NotificationTone.info),
                    icon: item.icon,
                    isUnread: item.isUnread,
                    actionLabel: item.counselorName != null
                        ? (item.isBkConfirmed
                            ? 'Konfirmasi Diterima'
                            : 'Konfirmasi ke Wali / BK')
                        : null,
                    actionContextHint: item.counselorName != null
                        ? '${item.counselorName} • ${item.meetingSchedule ?? ""}'
                        : null,
                    onActionTap: item.counselorName != null
                        ? () {
                            widget.state.confirmBkNotification(item.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Konfirmasi wali telah dicatat ke sistem sekolah.',
                                ),
                              ),
                            );
                          }
                        : null,
                    onTap: () => widget.state.markNotificationRead(item.id),
                  ),
                  const SizedBox(height: AppSpacing.s12),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildAgentAssistantView(BuildContext context) {
    final quickPrompts = [
      'Status absen hari ini',
      'Nilai rapor sementara',
      'Jadwal mapel hari ini',
      'Cara ajukan izin sakit',
    ];

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.s16),
            children: [
              for (final msg in widget.state.agentMessages) ...[
                Align(
                  alignment: msg.isFromUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 300),
                    padding: const EdgeInsets.all(AppSpacing.s12),
                    decoration: BoxDecoration(
                      color: msg.isFromUser
                          ? AppColors.brandPrimary
                          : AppColors.surfaceCard,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusCard),
                      border: msg.isFromUser
                          ? null
                          : Border.all(color: AppColors.hairline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          msg.text,
                          style: AppTypography.body.copyWith(
                            color: msg.isFromUser
                                ? Colors.white
                                : AppColors.neutral900,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        Text(
                          msg.timestampWib,
                          style: AppTypography.minLabel.copyWith(
                            color: msg.isFromUser
                                ? Colors.white.withValues(alpha: 0.78)
                                : AppColors.neutral500,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s12),
              ],
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s16,
            AppSpacing.s8,
            AppSpacing.s16,
            108,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.78),
            border: const Border(top: BorderSide(color: AppColors.glassBorderLight)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final prompt in quickPrompts) ...[
                      ActionChip(
                        label: Text(
                          prompt,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.brandPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        backgroundColor: AppColors.brandSoft,
                        side: const BorderSide(color: AppColors.brandSoftBorder),
                        onPressed: () => widget.state.askAmtAgent(prompt),
                      ),
                      const SizedBox(width: AppSpacing.s8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _queryController,
                      onSubmitted: (val) {
                        widget.state.askAmtAgent(val);
                        _queryController.clear();
                      },
                      decoration: const InputDecoration(
                        hintText: 'Tanya info absen, jadwal, atau rapor...',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        widget.state.askAmtAgent(_queryController.text);
                        _queryController.clear();
                      },
                      child: const Icon(Icons.send_rounded, size: 18),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s12,
          vertical: AppSpacing.s8,
        ),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.headerEmeraldGradient : null,
          color: selected ? null : Colors.white.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
          border: Border.all(
            color: selected
                ? AppColors.brandAccentYellow.withValues(alpha: 0.45)
                : AppColors.glassBorderLight,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.label.copyWith(
            fontSize: 12,
            color: selected ? Colors.white : AppColors.neutral700,
          ),
        ),
      ),
    );
  }
}
