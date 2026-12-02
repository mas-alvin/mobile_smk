import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/status_badge.dart';
import 'package:mobile_smk/core/widgets/stripe_card.dart';
import 'package:mobile_smk/features/chat/live_chat_thread_screen.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Tampilan daftar Live Chat (terinspirasi layar Message di referensi gambar)
/// dengan penerima pesan otomatis real-time.
class LiveChatInboxView extends StatefulWidget {
  const LiveChatInboxView({super.key, required this.state});

  final AppState state;

  @override
  State<LiveChatInboxView> createState() => _LiveChatInboxViewState();
}

class _LiveChatInboxViewState extends State<LiveChatInboxView> {
  final TextEditingController _searchController = TextEditingController();
  ChatFilter _activeFilter = ChatFilter.semua;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filteredThreads = widget.state.chatThreads.where((thread) {
      final matchesFilter = switch (_activeFilter) {
        ChatFilter.semua => true,
        ChatFilter.guruBk => thread.filterGroup == ChatFilter.guruBk,
        ChatFilter.waliKelas => thread.filterGroup == ChatFilter.waliKelas,
        ChatFilter.belumDibaca => thread.unreadCount > 0,
      };
      final matchesQuery = query.isEmpty ||
          thread.name.toLowerCase().contains(query) ||
          thread.roleLabel.toLowerCase().contains(query);
      return matchesFilter && matchesQuery;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        // Banner Live Auto-Message Status + tombol simulasi pesan masuk otomatis
        StripeCard(
          stripeColor: AppColors.stripeEmerald,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: widget.state.autoChatEnabled
                      ? AppColors.stripeEmerald
                      : AppColors.textSecondary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.state.autoChatEnabled
                          ? 'Live Chat Otomatis Aktif'
                          : 'Live Chat Otomatis Dijeda',
                      style: AppTypography.title.copyWith(fontSize: 13),
                    ),
                    Text(
                      'Menerima pesan otomatis dari Guru BK, Wali Kelas & Sistem RFID.',
                      style: AppTypography.caption.copyWith(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: widget.state.triggerIncomingAutoMessage,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                ),
                child: const Text(
                  'Tes Pesan',
                  style: TextStyle(fontSize: 11.5),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Search bar + filter icon (mengikuti layout tengah referensi gambar)
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Cari nama guru, BK, atau sistem...',
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: IconButton(
                tooltip: 'Filter Belum Dibaca',
                onPressed: () {
                  setState(() {
                    _activeFilter = _activeFilter == ChatFilter.belumDibaca
                        ? ChatFilter.semua
                        : ChatFilter.belumDibaca;
                  });
                },
                icon: Icon(
                  Icons.tune_rounded,
                  size: 19,
                  color: _activeFilter == ChatFilter.belumDibaca
                      ? AppColors.ctaPrimary
                      : AppColors.textBody,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm + 2),

        // Filter Chips (Semua, Guru & BK, Wali Kelas, Belum Dibaca)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _ChatFilterChip(
                label: 'Semua',
                selected: _activeFilter == ChatFilter.semua,
                onTap: () => setState(() => _activeFilter = ChatFilter.semua),
              ),
              const SizedBox(width: 6),
              _ChatFilterChip(
                label: 'Guru & BK',
                selected: _activeFilter == ChatFilter.guruBk,
                onTap: () => setState(() => _activeFilter = ChatFilter.guruBk),
              ),
              const SizedBox(width: 6),
              _ChatFilterChip(
                label: 'Wali Kelas',
                selected: _activeFilter == ChatFilter.waliKelas,
                onTap: () =>
                    setState(() => _activeFilter = ChatFilter.waliKelas),
              ),
              const SizedBox(width: 6),
              _ChatFilterChip(
                label: 'Belum Dibaca (${widget.state.unreadChatCount})',
                selected: _activeFilter == ChatFilter.belumDibaca,
                onTap: () =>
                    setState(() => _activeFilter = ChatFilter.belumDibaca),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        if (filteredThreads.isEmpty)
          StripeCard(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  'Tidak ada percakapan sesuai filter.',
                  style: AppTypography.caption,
                ),
              ),
            ),
          )
        else
          for (final thread in filteredThreads) ...[
            _ChatThreadCard(
              thread: thread,
              onTap: () async {
                widget.state.markThreadAsRead(thread.id);
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => LiveChatThreadScreen(
                      state: widget.state,
                      threadId: thread.id,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }
}

class _ChatFilterChip extends StatelessWidget {
  const _ChatFilterChip({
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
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

class _ChatThreadCard extends StatelessWidget {
  const _ChatThreadCard({required this.thread, required this.onTap});

  final ChatThread thread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lastMsg = thread.lastMessage;
    final unread = thread.unreadCount;

    return StripeCard(
      stripeColor: unread > 0
          ? AppColors.stripeEmerald
          : AppColors.borderSubtle,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: AppColors.brandPrimary,
                child: Text(
                  thread.initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              if (thread.isOnline)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.onlineIndicator,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        thread.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.title.copyWith(
                          fontWeight:
                              unread > 0 ? FontWeight.w700 : FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      lastMsg?.timestampWib ?? '',
                      style: AppTypography.mono.copyWith(
                        fontSize: 10.5,
                        color: unread > 0
                            ? AppColors.ctaPrimary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                Text(
                  thread.roleLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(fontSize: 11),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        lastMsg?.text ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body.copyWith(
                          fontSize: 12.5,
                          fontWeight:
                              unread > 0 ? FontWeight.w600 : FontWeight.w400,
                          color: unread > 0
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                    if (unread > 0) ...[
                      const SizedBox(width: 8),
                      StatusBadge(
                        label: '$unread baru',
                        textColor: Colors.white,
                        backgroundColor: AppColors.ctaPrimary,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
