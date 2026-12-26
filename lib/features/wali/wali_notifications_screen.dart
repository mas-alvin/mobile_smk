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

/// Tab Amt Agent:
/// 0 -> Pusat Pesan Sistem Sekolah (Hadir, Terlambat, Tidak Hadir, Konfirmasi BK)
/// 1 -> Ruang Obrolan Interaktif Amt Agent dengan Dark Mode & anti-overflow keyboard.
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

  String _todayChipLabel() {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agt',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final now = DateTime.now();
    return 'Hari Ini • ${now.day} ${months[now.month - 1]} ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subTab = widget.state.agentSubTab;

    return Column(
      children: [
        SmkRoundedHeader(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (subTab == 1) ...[
                    Tooltip(
                      message: 'Kembali ke Pesan',
                      child: Material(
                        color: Colors.transparent,
                        child: InkResponse(
                          onTap: widget.state.exitChatbot,
                          radius: 20,
                          splashColor: Colors.white.withValues(alpha: 0.2),
                          child: const SizedBox(
                            width: 34,
                            height: 34,
                            child: Icon(
                              Icons.arrow_back_rounded,
                              size: 21,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Stack(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.amtYellowGradient,
                          ),
                          child: const Icon(
                            Icons.support_agent_rounded,
                            size: 22,
                            color: AppColors.brandDarkPine,
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 11,
                            height: 11,
                            decoration: BoxDecoration(
                              color: const Color(0xFF4ADE80),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.brandDarkPine,
                                width: 1.8,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ] else
                    SizedBox(
                      width: 34,
                      height: 34,
                      child: Image.asset(
                        'assets/images/logo_al_mujtama.png',
                        fit: BoxFit.contain,
                        cacheWidth: 120,
                        gaplessPlayback: true,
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
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 1),
                        if (subTab == 1)
                          Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF4ADE80),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  'Online • Asisten Sekolah',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.caption.copyWith(
                                    color: Colors.white.withValues(alpha: 0.88),
                                    fontSize: 11.5,
                                  ),
                                ),
                              ),
                            ],
                          )
                        else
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
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.24),
                        ),
                      ),
                      child: const Text(
                        'Bot Aktif',
                        style: TextStyle(
                          color: AppColors.brandAccentYellow,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              if (subTab == 0) ...[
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
            ],
          ),
        ),
        Expanded(
          child: subTab == 1
              ? _buildAgentAssistantView(context, isDark)
              : _buildNotificationsFeed(context, isDark),
        ),
      ],
    );
  }

  Widget _buildNotificationsFeed(BuildContext context, bool isDark) {
    final isInitialLoading =
        widget.state.isLoading && !widget.state.isConnectedToBackend;
    final hasError = widget.state.lastSyncError != null &&
        !widget.state.isConnectedToBackend &&
        widget.state.notifications.isEmpty;
    final items = widget.state.notifications.where((item) {
      if (_filter == NotificationCategory.semua) return true;
      return item.category == _filter;
    }).toList();

    return RefreshIndicator(
      color: AppColors.brandPrimary,
      onRefresh: widget.state.syncFromServer,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s16,
          AppSpacing.s16,
          AppSpacing.s16,
          116,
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
                  onTap: () => setState(
                    () => _filter = NotificationCategory.tepatWaktu,
                  ),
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
                  onTap: () => setState(
                    () => _filter = NotificationCategory.tidakHadir,
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                _FilterChip(
                  label: 'Perizinan',
                  selected: _filter == NotificationCategory.perizinan,
                  onTap: () => setState(
                    () => _filter = NotificationCategory.perizinan,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          if (isInitialLoading)
            const SkeletonListView(itemCount: 3)
          else if (hasError)
            ErrorStateCard(
              message: widget.state.lastSyncError!,
              onRetry: widget.state.syncFromServer,
            )
          else if (items.isEmpty)
            EmptyStateCard(
              title: 'Belum Ada Pesan',
              description:
                  'Pesan kehadiran tepat waktu, keterlambatan, tidak hadir, dan izin akan tampil di sini.',
              actionLabel: 'Lihat Semua Kategori',
              onActionTap: () =>
                  setState(() => _filter = NotificationCategory.semua),
            )
          else
            for (var i = 0; i < items.length; i++) ...[
              NotificationCard(
                title: items[i].title,
                description: items[i].body,
                categoryLabel: items[i].categoryLabel,
                timestamp: items[i].timestampWib,
                tone: items[i].category == NotificationCategory.tidakHadir
                    ? NotificationTone.critical
                    : (items[i].category == NotificationCategory.terlambat
                        ? NotificationTone.warning
                        : NotificationTone.info),
                icon: items[i].icon,
                isUnread: items[i].isUnread,
                actionLabel: items[i].counselorName != null
                    ? (items[i].isBkConfirmed
                        ? 'Konfirmasi Diterima'
                        : 'Konfirmasi ke Wali / BK')
                    : null,
                actionContextHint: items[i].counselorName != null
                    ? '${items[i].counselorName} • ${items[i].meetingSchedule ?? ""}'
                    : null,
                onActionTap: items[i].counselorName != null
                    ? () {
                        widget.state.confirmBkNotification(items[i].id);
                        showSuccessLottieDialog(
                          context,
                          title: 'Konfirmasi Tercatat',
                          subtitle:
                              'Konfirmasi wali telah dikirim ke Wali Kelas & BK.',
                        );
                      }
                    : null,
                onTap: () => widget.state.markNotificationRead(items[i].id),
              ).animateStaggered(i),
              const SizedBox(height: AppSpacing.s12),
            ],
        ],
      ),
    );
  }

  Widget _buildAgentAssistantView(BuildContext context, bool isDark) {
    final quickPrompts = [
      'Status absen hari ini',
      'Nilai rapor sementara',
      'Jadwal mapel hari ini',
      'Cara ajukan izin sakit',
    ];

    void sendCurrentQuery() {
      if (_queryController.text.trim().isEmpty) return;
      widget.state.askAmtAgent(_queryController.text);
      _queryController.clear();
    }

    final bubbleSurface = isDark
        ? AppColors.surfaceElevatedDark
        : Colors.white.withValues(alpha: 0.96);
    final bubbleTextColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final mutedColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final borderColor = isDark ? AppColors.hairlineDark : AppColors.hairline;

    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _ChatWallpaperPainter(isDark: isDark),
          ),
        ),
        SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s12,
                    AppSpacing.s16,
                    AppSpacing.s12,
                    AppSpacing.s12,
                  ),
                  children: [
                    Center(
                      child: Container(
                        margin: const EdgeInsets.only(bottom: AppSpacing.s16),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: bubbleSurface,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: borderColor),
                          boxShadow: isDark ? const [] : AppSpacing.elevation1,
                        ),
                        child: Text(
                          _todayChipLabel(),
                          style: AppTypography.minLabel.copyWith(
                            color: mutedColor,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ),
                    if (widget.state.agentMessages.isEmpty)
                      const EmptyStateCard(
                        title: 'Mulai Percakapan',
                        description:
                            'Tanyakan status kehadiran, jadwal pelajaran, atau nilai siswa ke Amt Agent.',
                      )
                    else
                      for (var i = 0;
                          i < widget.state.agentMessages.length;
                          i++) ...[
                        Align(
                          alignment: widget.state.agentMessages[i].isFromUser
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            constraints: const BoxConstraints(maxWidth: 300),
                            padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                            decoration: BoxDecoration(
                              gradient: widget.state.agentMessages[i].isFromUser
                                  ? const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFF0E6C48),
                                        Color(0xFF084B32),
                                      ],
                                    )
                                  : null,
                              color: widget.state.agentMessages[i].isFromUser
                                  ? null
                                  : bubbleSurface,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(
                                  widget.state.agentMessages[i].isFromUser
                                      ? 18
                                      : 4,
                                ),
                                topRight: Radius.circular(
                                  widget.state.agentMessages[i].isFromUser
                                      ? 4
                                      : 18,
                                ),
                                bottomLeft: const Radius.circular(18),
                                bottomRight: const Radius.circular(18),
                              ),
                              border: widget.state.agentMessages[i].isFromUser
                                  ? null
                                  : Border.all(color: borderColor),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (!widget.state.agentMessages[i].isFromUser) ...[
                                  Text(
                                    'Amt Agent',
                                    style: TextStyle(
                                      color: isDark
                                          ? AppColors.brandAccentYellow
                                          : AppColors.brandEmerald,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                ],
                                Text(
                                  widget.state.agentMessages[i].text,
                                  style: AppTypography.body.copyWith(
                                    fontSize: 13.5,
                                    height: 1.4,
                                    color: widget.state.agentMessages[i]
                                            .isFromUser
                                        ? Colors.white
                                        : bubbleTextColor,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      widget.state.agentMessages[i].timestampWib,
                                      style: AppTypography.minLabel.copyWith(
                                        fontSize: 10,
                                        color: widget.state.agentMessages[i]
                                                .isFromUser
                                            ? Colors.white
                                                .withValues(alpha: 0.78)
                                            : mutedColor,
                                        letterSpacing: 0,
                                      ),
                                    ),
                                    if (widget.state.agentMessages[i]
                                        .isFromUser) ...[
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.done_all_rounded,
                                        size: 14,
                                        color: AppColors.brandAccentYellow,
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ).animateStaggered(i),
                        const SizedBox(height: AppSpacing.s12),
                      ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s12,
                  AppSpacing.s4,
                  AppSpacing.s12,
                  AppSpacing.s12,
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
                              avatar: Icon(
                                Icons.bolt_rounded,
                                size: 15,
                                color: isDark
                                    ? AppColors.brandAccentYellow
                                    : AppColors.brandPrimary,
                              ),
                              label: Text(
                                prompt,
                                style: AppTypography.caption.copyWith(
                                  color: isDark
                                      ? AppColors.textDarkPrimary
                                      : AppColors.brandPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              backgroundColor: bubbleSurface,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                              side: BorderSide(
                                color: isDark
                                    ? AppColors.hairlineDark
                                    : AppColors.brandSoftBorder,
                              ),
                              onPressed: () => widget.state.askAmtAgent(prompt),
                            ),
                            const SizedBox(width: AppSpacing.s8),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: bubbleSurface,
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(color: borderColor),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.auto_awesome_outlined,
                                  size: 19,
                                  color: isDark
                                      ? AppColors.brandAccentYellow
                                      : AppColors.brandEmerald,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    controller: _queryController,
                                    minLines: 1,
                                    maxLines: 3,
                                    style: TextStyle(color: bubbleTextColor),
                                    onSubmitted: (_) => sendCurrentQuery(),
                                    decoration: InputDecoration(
                                      hintText: 'Ketik pesan ke Amt Agent...',
                                      hintStyle: TextStyle(color: mutedColor),
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      filled: false,
                                      contentPadding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        TactilePress(
                          onTap: sendCurrentQuery,
                          borderRadius: 999,
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AppColors.headerEmeraldGradient,
                            ),
                            child: const Icon(
                              Icons.send_rounded,
                              size: 20,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChatWallpaperPainter extends CustomPainter {
  _ChatWallpaperPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..color = isDark ? AppColors.canvasDark : const Color(0xFFEAEFE9);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final dotPaint = Paint()
      ..color = (isDark ? AppColors.brandAccentYellow : AppColors.brandPrimary)
          .withValues(alpha: isDark ? 0.04 : 0.055)
      ..style = PaintingStyle.fill;

    const spacing = 36.0;
    for (double y = 16; y < size.height; y += spacing) {
      for (double x = 16; x < size.width; x += spacing) {
        final offsetX = ((y ~/ spacing).isEven ? 0.0 : spacing / 2);
        canvas.drawCircle(Offset(x + offsetX, y), 2.0, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ChatWallpaperPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TactilePress(
      onTap: onTap,
      borderRadius: 999,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s8,
        ),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.headerEmeraldGradient : null,
          color: selected
              ? null
              : (isDark
                  ? AppColors.surfaceElevatedDark
                  : Colors.white.withValues(alpha: 0.72)),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? AppColors.brandAccentYellow.withValues(alpha: 0.45)
                : (isDark ? AppColors.hairlineDark : AppColors.glassBorderLight),
          ),
        ),
        child: Text(
          label,
          style: AppTypography.label.copyWith(
            fontSize: 12,
            color: selected
                ? Colors.white
                : (isDark ? AppColors.textDarkSecondary : AppColors.neutral700),
          ),
        ),
      ),
    );
  }
}
