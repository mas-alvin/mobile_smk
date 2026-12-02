import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/status_badge.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Ruang percakapan Live Chat untuk membaca pesan masuk otomatis & membalas.
class LiveChatThreadScreen extends StatefulWidget {
  const LiveChatThreadScreen({
    super.key,
    required this.state,
    required this.threadId,
  });

  final AppState state;
  final String threadId;

  @override
  State<LiveChatThreadScreen> createState() => _LiveChatThreadScreenState();
}

class _LiveChatThreadScreenState extends State<LiveChatThreadScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_onStateChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.state.markThreadAsRead(widget.threadId);
      _scrollToBottom();
    });
  }

  void _onStateChanged() {
    if (!mounted) return;
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.state.markThreadAsRead(widget.threadId);
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    widget.state.removeListener(_onStateChanged);
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    widget.state.sendChatMessage(widget.threadId, text);
    _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final thread = widget.state.chatThreads.firstWhere(
      (t) => t.id == widget.threadId,
    );

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.brandPrimary,
        foregroundColor: Colors.white,
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 17,
              backgroundColor: AppColors.ctaPrimary,
              child: Text(
                thread.initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    thread.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: thread.isOnline
                              ? AppColors.onlineIndicator
                              : AppColors.textSecondary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          thread.roleLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.brandAccentLime,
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
        actions: [
          IconButton(
            tooltip: 'Simulasi Pesan Masuk Otomatis',
            onPressed: () {
              widget.state.triggerIncomingAutoMessage(
                customThreadId: thread.id,
                customText:
                    '[Pesan Otomatis Masuk] Update terbaru dari ${thread.name}: mohon cek laporan kehadiran hari ini.',
              );
            },
            icon: const Icon(Icons.bolt_rounded, color: AppColors.brandAccentLime),
          ),
        ],
      ),
      body: Column(
        children: [
          // Banner informasi sinkronisasi otomatis
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            color: AppColors.semanticPresentBg,
            child: Row(
              children: [
                const Icon(
                  Icons.sync_rounded,
                  size: 14,
                  color: AppColors.semanticPresentText,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Pesan otomatis dari ${thread.name} langsung masuk & ditandai terbaca saat dibuka.',
                    style: AppTypography.caption.copyWith(
                      fontSize: 11,
                      color: AppColors.semanticPresentText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: thread.messages.length,
              itemBuilder: (context, index) {
                final msg = thread.messages[index];
                return _MessageBubble(message: msg);
              },
            ),
          ),
          Container(
            padding: EdgeInsets.only(
              left: AppSpacing.md,
              right: AppSpacing.md,
              top: AppSpacing.sm,
              bottom: MediaQuery.of(context).padding.bottom + AppSpacing.sm,
            ),
            decoration: const BoxDecoration(
              color: AppColors.surfaceCard,
              border: Border(
                top: BorderSide(color: AppColors.borderSubtle),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: const InputDecoration(
                      hintText: 'Tulis balasan untuk guru / BK...',
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                ElevatedButton(
                  onPressed: _send,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                  ),
                  child: const Icon(Icons.send_rounded, size: 18),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isMe = message.isFromMe;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isMe ? AppColors.brandPrimary : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          border: Border.all(
            color: isMe ? AppColors.brandPrimary : AppColors.borderSubtle,
          ),
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!isMe && message.isAutoIncoming) ...[
              const StatusBadge(
                label: 'Pesan Masuk Otomatis',
                textColor: AppColors.semanticInfoText,
                backgroundColor: AppColors.semanticInfoBg,
                icon: Icons.mark_chat_read_outlined,
              ),
              const SizedBox(height: 6),
            ],
            Text(
              message.text,
              style: AppTypography.body.copyWith(
                color: isMe ? Colors.white : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 5),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message.timestampWib,
                  style: AppTypography.mono.copyWith(
                    fontSize: 10.5,
                    color: isMe
                        ? AppColors.brandAccentLime
                        : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  isMe ? 'Terkirim' : 'Dibaca',
                  style: AppTypography.caption.copyWith(
                    fontSize: 10.5,
                    color: isMe
                        ? Colors.white.withValues(alpha: 0.75)
                        : AppColors.semanticPresentText,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
