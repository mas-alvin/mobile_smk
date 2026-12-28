import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';

/// Banner kecil kondisi koneksi terputus: konten yang sudah dimuat tetap terlihat.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({
    super.key,
    required this.lastSyncTime,
    this.onRetry,
  });

  final String lastSyncTime;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF2D220A) : AppColors.warningBg;
    final fg = isDark ? const Color(0xFFFBBF24) : AppColors.warning;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: bg,
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.hairlineDark : AppColors.neutral200,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.wifi_off_rounded, size: 16, color: fg),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: Text(
              lastSyncTime.isEmpty
                  ? 'Tidak ada koneksi internet.'
                  : 'Mode luring • Data terakhir: $lastSyncTime.',
              style: AppTypography.caption.copyWith(
                fontSize: 12,
                color: fg,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                foregroundColor: fg,
                minimumSize: const Size(48, 36),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: const Text('Muat ulang'),
            ),
        ],
      ),
    );
  }
}

/// Skeleton screen beranimasi Shimmer menyerupai kartu konten (adaptif Light/Dark mode).
class SkeletonListView extends StatelessWidget {
  const SkeletonListView({super.key, this.itemCount = 3});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? const Color(0xFF172F25) : const Color(0xFFE2E8F0);
    final highlightColor =
        isDark ? const Color(0xFF234738) : const Color(0xFFF8FAFC);
    final cardColor = isDark ? AppColors.surfaceDark : AppColors.surfaceCard;
    final borderColor = isDark ? AppColors.hairlineDark : AppColors.neutral200;

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      period: const Duration(milliseconds: 1300),
      child: Column(
        children: List.generate(itemCount, (index) {
          return Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.s12),
            padding: const EdgeInsets.all(AppSpacing.s16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _SkeletonBox(
                      width: 42,
                      height: 42,
                      radius: 10,
                      color: baseColor,
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SkeletonBox(width: 110, height: 12, color: baseColor),
                          const SizedBox(height: AppSpacing.s8),
                          _SkeletonBox(width: 190, height: 15, color: baseColor),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s12),
                _SkeletonBox(width: double.infinity, height: 12, color: baseColor),
                const SizedBox(height: AppSpacing.s8),
                _SkeletonBox(width: 160, height: 12, color: baseColor),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({
    required this.width,
    required this.height,
    this.radius = 6,
    required this.color,
  });

  final double width;
  final double height;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Empty state informatif beranimasi Lottie (bekerja offline).
class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    super.key,
    required this.title,
    required this.description,
    this.icon = Icons.inbox_outlined,
    this.useLottie = true,
    this.actionLabel,
    this.onActionTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final bool useLottie;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.surfaceDark : AppColors.surfaceCard;
    final borderColor = isDark ? AppColors.hairlineDark : AppColors.neutral200;
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final descColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          SizedBox(
            width: 84,
            height: 84,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (useLottie)
                  Lottie.asset(
                    'assets/lottie/empty_state.json',
                    width: 84,
                    height: 84,
                    repeat: false,
                    fit: BoxFit.contain,
                  )
                else
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.surfaceElevatedDark
                          : AppColors.brandSoft,
                      shape: BoxShape.circle,
                    ),
                  ),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.surfaceElevatedDark
                        : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark
                          ? AppColors.hairlineDark
                          : AppColors.brandSoftBorder,
                    ),
                    boxShadow: isDark ? const [] : AppSpacing.elevation1,
                  ),
                  child: Icon(
                    icon,
                    color: isDark
                        ? AppColors.brandAccentYellow
                        : AppColors.brandPrimary,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          Text(
            title,
            style: AppTypography.h2.copyWith(color: titleColor),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            description,
            style: AppTypography.caption.copyWith(fontSize: 13, color: descColor),
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onActionTap != null) ...[
            const SizedBox(height: AppSpacing.s16),
            TactilePress(
              onTap: onActionTap,
              borderRadius: AppSpacing.radiusButton,
              child: OutlinedButton(
                onPressed: onActionTap,
                child: Text(actionLabel!),
              ),
            ),
          ],
        ],
      ),
    ).animateStaggered(0);
  }
}

/// Error state dengan penjelasan sumber kesalahan dan aksi coba lagi.
class ErrorStateCard extends StatelessWidget {
  const ErrorStateCard({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF2B1214) : AppColors.dangerBg;
    final fg = isDark ? const Color(0xFFFCA5A5) : AppColors.danger;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s20),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        border: Border.all(color: fg.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Icon(Icons.error_outline_rounded, color: fg, size: 30),
          const SizedBox(height: AppSpacing.s8),
          Text(
            'Gagal Memuat Data',
            style: AppTypography.title.copyWith(color: fg),
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            message,
            style: AppTypography.caption.copyWith(
              color: isDark ? AppColors.textDarkSecondary : AppColors.neutral700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s12),
          TactilePress(
            onTap: onRetry,
            borderRadius: AppSpacing.radiusButton,
            child: ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Coba Lagi'),
            ),
          ),
        ],
      ),
    ).animateStaggered(0);
  }
}

/// Dialog konfirmasi sukses beranimasi Lottie (muncul singkat 1.4 detik atau tutup klik).
Future<void> showSuccessLottieDialog(
  BuildContext context, {
  required String title,
  String? subtitle,
}) async {
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) {
      Future<void>.delayed(const Duration(milliseconds: 1450), () {
        if (ctx.mounted && Navigator.canPop(ctx)) {
          Navigator.pop(ctx);
        }
      });
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      return Dialog(
        backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusModal),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 88,
                height: 88,
                child: Lottie.asset(
                  'assets/lottie/success_check.json',
                  repeat: false,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.h2.copyWith(
                  color: isDark ? AppColors.textDarkPrimary : AppColors.neutral900,
                ),
              ),
              if (subtitle != null && subtitle.trim().isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s4),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: AppTypography.caption.copyWith(
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.neutral500,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}
