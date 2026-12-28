import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/notification_card.dart';
import 'package:mobile_smk/core/widgets/smk_underline_tab_bar.dart';
import 'package:mobile_smk/core/widgets/state_views.dart';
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
  final ScrollController _chatScrollController = ScrollController();
  int _lastChatCount = 0;

  @override
  void initState() {
    super.initState();
    _queryController.addListener(_onQueryChanged);
  }

  void _onQueryChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _queryController.removeListener(_onQueryChanged);
    _queryController.dispose();
    _chatScrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScrollController.hasClients) {
        _chatScrollController.animateTo(
          _chatScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        );
      }
    });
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
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + AppSpacing.s12,
            left: AppSpacing.s16,
            right: AppSpacing.s16,
            bottom: subTab == 0 ? 0 : AppSpacing.s16,
          ),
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
                const SizedBox(height: AppSpacing.s8),
                SmkUnderlineTabBar(
                  onDarkHeader: true,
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
                accentColor: switch (items[i].category) {
                  NotificationCategory.terlambat => AppColors.warning,
                  NotificationCategory.tidakHadir => AppColors.danger,
                  NotificationCategory.perizinan => const Color(0xFF2563EB),
                  _ => AppColors.success,
                },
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

    final msgCount = widget.state.agentMessages.length;
    if (msgCount != _lastChatCount) {
      _lastChatCount = msgCount;
      _scrollToBottom();
    }

    final hasInput = _queryController.text.trim().isNotEmpty;

    void sendCurrentQuery() {
      if (!hasInput) return;
      widget.state.askAmtAgent(_queryController.text);
      _queryController.clear();
      _scrollToBottom();
    }

    final canvasBg =
        isDark ? AppColors.canvasDark : const Color(0xFFF8FAFC);
    final bubbleSurface =
        isDark ? AppColors.surfaceElevatedDark : Colors.white;
    final composerBg = isDark ? AppColors.surfaceDark : Colors.white;
    final bubbleTextColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final mutedColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final borderColor =
        isDark ? AppColors.hairlineDark : AppColors.neutral200;

    return Container(
      color: canvasBg,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                controller: _chatScrollController,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s16,
                  AppSpacing.s16,
                  AppSpacing.s16,
                  AppSpacing.s16,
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
                          'Tanyakan status kehadiran, jadwal pelajaran, atau perizinan siswa ke Amt Agent.',
                    )
                  else
                    for (var i = 0;
                        i < widget.state.agentMessages.length;
                        i++) ...[
                      _ProfessionalChatBubble(
                        message: widget.state.agentMessages[i],
                        isDark: isDark,
                        bubbleSurface: bubbleSurface,
                        bubbleTextColor: bubbleTextColor,
                        mutedColor: mutedColor,
                        borderColor: borderColor,
                      ).animateStaggered(i),
                      const SizedBox(height: AppSpacing.s12),
                    ],
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: composerBg,
                border: Border(top: BorderSide(color: borderColor)),
              ),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s12,
                AppSpacing.s8,
                AppSpacing.s12,
                AppSpacing.s12,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final prompt in quickPrompts) ...[
                          ActionChip(
                            avatar: Icon(
                              Icons.auto_awesome_rounded,
                              size: 14,
                              color: isDark
                                  ? AppColors.brandAccentYellow
                                  : AppColors.brandPrimary,
                            ),
                            label: Text(
                              prompt,
                              style: AppTypography.caption.copyWith(
                                color: isDark
                                    ? AppColors.textDarkPrimary
                                    : AppColors.neutral900,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            backgroundColor: isDark
                                ? AppColors.surfaceElevatedDark
                                : AppColors.neutral50,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                            side: BorderSide(color: borderColor),
                            onPressed: () {
                              widget.state.askAmtAgent(prompt);
                              _scrollToBottom();
                            },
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
                            color: isDark
                                ? AppColors.surfaceElevatedDark
                                : AppColors.neutral50,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: borderColor),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 2,
                          ),
                          child: TextField(
                            controller: _queryController,
                            minLines: 1,
                            maxLines: 4,
                            textInputAction: TextInputAction.send,
                            style: TextStyle(
                              color: bubbleTextColor,
                              fontSize: 13.5,
                            ),
                            onSubmitted: (_) => sendCurrentQuery(),
                            decoration: InputDecoration(
                              hintText: 'Tulis pertanyaan untuk Amt Agent...',
                              hintStyle: TextStyle(
                                color: mutedColor,
                                fontSize: 13.5,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 11,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      TactilePress(
                        enabled: hasInput,
                        onTap: hasInput ? sendCurrentQuery : null,
                        borderRadius: 999,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: hasInput
                                ? AppColors.headerEmeraldGradient
                                : null,
                            color: hasInput
                                ? null
                                : (isDark
                                    ? AppColors.surfaceElevatedDark
                                    : AppColors.neutral200),
                          ),
                          child: Icon(
                            Icons.arrow_upward_rounded,
                            size: 20,
                            color: hasInput ? Colors.white : mutedColor,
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
    );
  }
}

class _ProfessionalChatBubble extends StatelessWidget {
  const _ProfessionalChatBubble({
    required this.message,
    required this.isDark,
    required this.bubbleSurface,
    required this.bubbleTextColor,
    required this.mutedColor,
    required this.borderColor,
  });

  final AgentMessage message;
  final bool isDark;
  final Color bubbleSurface;
  final Color bubbleTextColor;
  final Color mutedColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isFromUser;

    if (isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 296),
          padding: const EdgeInsets.fromLTRB(14, 11, 14, 9),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF0E6C48),
                Color(0xFF084B32),
              ],
            ),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(6),
              bottomLeft: Radius.circular(18),
              bottomRight: Radius.circular(18),
            ),
            boxShadow: isDark ? const [] : AppSpacing.elevation1,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                message.text,
                style: AppTypography.body.copyWith(
                  fontSize: 13.5,
                  height: 1.48,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 5),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message.timestampWib,
                    style: AppTypography.minLabel.copyWith(
                      fontSize: 10,
                      color: Colors.white.withValues(alpha: 0.78),
                      letterSpacing: 0,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.done_all_rounded,
                    size: 14,
                    color: AppColors.brandAccentYellow,
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 30,
          height: 30,
          margin: const EdgeInsets.only(top: 2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.headerEmeraldGradient,
            border: Border.all(
              color: AppColors.brandAccentYellow.withValues(alpha: 0.55),
              width: 1,
            ),
          ),
          child: const Icon(
            Icons.support_agent_rounded,
            size: 16,
            color: AppColors.brandAccentYellow,
          ),
        ),
        const SizedBox(width: AppSpacing.s8),
        Flexible(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 296),
            padding: const EdgeInsets.fromLTRB(14, 11, 14, 10),
            decoration: BoxDecoration(
              color: bubbleSurface,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(6),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(18),
              ),
              border: Border.all(color: borderColor),
              boxShadow: isDark ? const [] : AppSpacing.elevation1,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Amt Agent',
                      style: TextStyle(
                        color: isDark
                            ? AppColors.brandAccentYellow
                            : AppColors.brandPrimary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.surfaceDark
                            : AppColors.brandSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'AI Sekolah',
                        style: TextStyle(
                          color: isDark
                              ? AppColors.brandAccentYellow
                              : AppColors.brandPrimary,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  message.text,
                  style: AppTypography.body.copyWith(
                    fontSize: 13.5,
                    height: 1.48,
                    color: bubbleTextColor,
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    message.timestampWib,
                    style: AppTypography.minLabel.copyWith(
                      fontSize: 10,
                      color: mutedColor,
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ],
            ),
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
                  : Colors.white),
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
