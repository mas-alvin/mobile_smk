import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';

/// Gelembung chat standar: pesan guru/sistem di kiri dengan avatar,
/// pesan wali di kanan dengan latar brand #1B5E37, dan penanda ringkas "Otomatis".
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.text,
    required this.timestamp,
    required this.isFromMe,
    this.isAutoSystem = false,
    this.isRead = true,
    this.senderInitials = 'GR',
  });

  final String text;
  final String timestamp;
  final bool isFromMe;
  final bool isAutoSystem;
  final bool isRead;
  final String senderInitials;

  @override
  Widget build(BuildContext context) {
    final bubble = Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.74,
      ),
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: isFromMe ? AppColors.brandPrimary : AppColors.surfaceCard,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(isFromMe ? AppSpacing.radiusCard : 4),
          topRight: Radius.circular(isFromMe ? 4 : AppSpacing.radiusCard),
          bottomLeft: const Radius.circular(AppSpacing.radiusCard),
          bottomRight: const Radius.circular(AppSpacing.radiusCard),
        ),
        border: Border.all(
          color: isFromMe ? AppColors.brandPrimary : AppColors.neutral200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isFromMe && isAutoSystem) ...[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.sync_rounded,
                  size: 13,
                  color: AppColors.info,
                ),
                const SizedBox(width: 4),
                Text(
                  'Otomatis',
                  style: AppTypography.minLabel.copyWith(
                    color: AppColors.info,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s4),
          ],
          Text(
            text,
            style: AppTypography.body.copyWith(
              color: isFromMe ? Colors.white : AppColors.neutral900,
            ),
          ),
          const SizedBox(height: AppSpacing.s4 + 2),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                timestamp,
                style: AppTypography.mono.copyWith(
                  fontSize: 11,
                  color: isFromMe ? AppColors.brandSoft : AppColors.neutral500,
                ),
              ),
              const SizedBox(width: AppSpacing.s4),
              Icon(
                Icons.done_all_rounded,
                size: 14,
                color: isFromMe
                    ? AppColors.brandSoft
                    : (isRead ? AppColors.success : AppColors.neutral400),
              ),
              if (!isFromMe && isRead) ...[
                const SizedBox(width: 4),
                Text(
                  'Dibaca',
                  style: AppTypography.minLabel.copyWith(
                    color: AppColors.success,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );

    if (isFromMe) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.s12),
        child: Align(
          alignment: Alignment.centerRight,
          child: bubble,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.brandSoft,
            child: Text(
              senderInitials,
              style: const TextStyle(
                color: AppColors.brandPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          Flexible(child: bubble),
        ],
      ),
    );
  }
}
