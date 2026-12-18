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
          bottomRadius: subTab == 1 ? 20 : 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (subTab == 1) ...[
                    Tooltip(
                      message: 'Kembali',
                      child: Material(
                        color: Colors.transparent,
                        child: InkResponse(
                          onTap: widget.state.exitChatbot,
                          radius: 22,
                          splashColor: Colors.white.withValues(alpha: 0.2),
                          child: const SizedBox(
                            width: 34,
                            height: 36,
                            child: Icon(
                              Icons.arrow_back_rounded,
                              size: 22,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.amtYellowGradient,
                            boxShadow: AppSpacing.elevation1,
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
                        Text(
                          'Amt Agent',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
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
                                    color:
                                        Colors.white.withValues(alpha: 0.88),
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

    void sendCurrentQuery() {
      if (_queryController.text.trim().isEmpty) return;
      widget.state.askAmtAgent(_queryController.text);
      _queryController.clear();
    }

    return Stack(
      children: [
        // Latar pola khas WhatsApp lembut bernuansa hijau-pine transparan
        Positioned.fill(
          child: CustomPaint(
            painter: _ChatWallpaperPainter(),
          ),
        ),
        Column(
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
                        color: Colors.white.withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.hairline),
                        boxShadow: AppSpacing.elevation1,
                      ),
                      child: Text(
                        'Hari Ini • 17 Des 2026',
                        style: AppTypography.minLabel.copyWith(
                          color: AppColors.neutral700,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                  for (final msg in widget.state.agentMessages) ...[
                    Align(
                      alignment: msg.isFromUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 300),
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                        decoration: BoxDecoration(
                          gradient: msg.isFromUser
                              ? const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFF0E6C48),
                                    Color(0xFF084B32),
                                  ],
                                )
                              : null,
                          color: msg.isFromUser
                              ? null
                              : Colors.white.withValues(alpha: 0.96),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(msg.isFromUser ? 18 : 4),
                            topRight: Radius.circular(msg.isFromUser ? 4 : 18),
                            bottomLeft: const Radius.circular(18),
                            bottomRight: const Radius.circular(18),
                          ),
                          border: msg.isFromUser
                              ? null
                              : Border.all(color: AppColors.hairline),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!msg.isFromUser) ...[
                              const Text(
                                'Amt Agent',
                                style: TextStyle(
                                  color: AppColors.brandEmerald,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 3),
                            ],
                            Text(
                              msg.text,
                              style: AppTypography.body.copyWith(
                                fontSize: 13.5,
                                height: 1.4,
                                color: msg.isFromUser
                                    ? Colors.white
                                    : AppColors.neutral900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  msg.timestampWib,
                                  style: AppTypography.minLabel.copyWith(
                                    fontSize: 10,
                                    color: msg.isFromUser
                                        ? Colors.white.withValues(alpha: 0.78)
                                        : AppColors.neutral400,
                                    letterSpacing: 0,
                                  ),
                                ),
                                if (msg.isFromUser) ...[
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
                    ),
                    const SizedBox(height: AppSpacing.s12),
                  ],
                ],
              ),
            ),

            // Kotak Chat & Chip Prompt ala WhatsApp Modern
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.s12,
                AppSpacing.s4,
                AppSpacing.s12,
                MediaQuery.of(context).padding.bottom + AppSpacing.s12,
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
                            avatar: const Icon(
                              Icons.bolt_rounded,
                              size: 15,
                              color: AppColors.brandPrimary,
                            ),
                            label: Text(
                              prompt,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.brandPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.92),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                            side: const BorderSide(
                              color: AppColors.brandSoftBorder,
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
                            color: Colors.white.withValues(alpha: 0.96),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: AppColors.hairline),
                            boxShadow: AppSpacing.elevation1,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.auto_awesome_outlined,
                                size: 19,
                                color: AppColors.brandEmerald,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _queryController,
                                  minLines: 1,
                                  maxLines: 3,
                                  onSubmitted: (_) => sendCurrentQuery(),
                                  decoration: const InputDecoration(
                                    hintText: 'Ketik pesan ke Amt Agent...',
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    filled: false,
                                    contentPadding: EdgeInsets.symmetric(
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
                      Tooltip(
                        message: 'Kirim pesan',
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: sendCurrentQuery,
                            customBorder: const CircleBorder(),
                            child: Ink(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppColors.headerEmeraldGradient,
                                boxShadow: AppSpacing.elevation1,
                              ),
                              child: const Icon(
                                Icons.send_rounded,
                                size: 20,
                                color: Colors.white,
                              ),
                            ),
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
      ],
    );
  }
}

/// Painter latar pola geometri tipis khas ruang chat WhatsApp bernuansa hijau AMT.
class _ChatWallpaperPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFFEAEFE9);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final dotPaint = Paint()
      ..color = AppColors.brandPrimary.withValues(alpha: 0.055)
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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s8,
        ),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.headerEmeraldGradient : null,
          color: selected ? null : Colors.white.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(999),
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
