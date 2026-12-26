import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/state_views.dart';
import 'package:mobile_smk/state/app_state.dart';

String themeModeLabel(ThemeMode mode) => switch (mode) {
      ThemeMode.light => 'Mode Terang',
      ThemeMode.dark => 'Mode Gelap',
      ThemeMode.system => 'Ikuti Sistem',
    };

/// Modal bottom sheet frosted adaptif Light & Dark Mode beserta SafeArea.
Future<void> showAdaptiveFrostedSheet({
  required BuildContext context,
  required Widget child,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    constraints: const BoxConstraints(minWidth: double.infinity),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) {
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: Container(
            width: double.infinity,
            color: isDark
                ? AppColors.surfaceDark.withValues(alpha: 0.98)
                : Colors.white.withValues(alpha: 0.98),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s20,
                  AppSpacing.s12,
                  AppSpacing.s20,
                  AppSpacing.s24,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: AppSpacing.s16),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.hairlineDark
                              : AppColors.neutral200,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    child,
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

void showThemePickerSheet(BuildContext context, AppState state) {
  showAdaptiveFrostedSheet(
    context: context,
    child: ListenableBuilder(
      listenable: state,
      builder: (sheetCtx, _) {
        final isDark = Theme.of(sheetCtx).brightness == Brightness.dark;
        final titleColor =
            isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
        final subColor =
            isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

        Widget buildOption({
          required ThemeMode mode,
          required String title,
          required String subtitle,
          required IconData icon,
        }) {
          final selected = state.themeMode == mode;
          return TactilePress(
            onTap: () {
              state.setThemeMode(mode);
              Navigator.pop(sheetCtx);
            },
            borderRadius: AppSpacing.radiusButton,
            child: Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.s8),
              padding: const EdgeInsets.all(AppSpacing.s12),
              decoration: BoxDecoration(
                color: selected
                    ? (isDark
                        ? AppColors.brandPrimary.withValues(alpha: 0.4)
                        : AppColors.brandSoft)
                    : (isDark
                        ? AppColors.surfaceElevatedDark
                        : AppColors.surfaceSubtle),
                borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
                border: Border.all(
                  color: selected
                      ? (isDark
                          ? AppColors.brandAccentYellow
                          : AppColors.brandPrimary)
                      : (isDark ? AppColors.hairlineDark : AppColors.hairline),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    icon,
                    color: selected
                        ? (isDark
                            ? AppColors.brandAccentYellow
                            : AppColors.brandPrimary)
                        : subColor,
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppTypography.title.copyWith(color: titleColor),
                        ),
                        Text(
                          subtitle,
                          style: AppTypography.caption.copyWith(color: subColor),
                        ),
                      ],
                    ),
                  ),
                  if (selected)
                    Icon(
                      Icons.check_circle_rounded,
                      color: isDark
                          ? AppColors.brandAccentYellow
                          : AppColors.brandPrimary,
                    ),
                ],
              ),
            ),
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tema Tampilan',
              style: AppTypography.h2.copyWith(color: titleColor),
            ),
            const SizedBox(height: 4),
            Text(
              'Pilih tampilan aplikasi yang paling nyaman untuk mata Anda.',
              style: AppTypography.caption.copyWith(color: subColor),
            ),
            const SizedBox(height: AppSpacing.s16),
            buildOption(
              mode: ThemeMode.system,
              title: 'Ikuti Pengaturan Sistem',
              subtitle: 'Otomatis mengikuti mode terang/gelap ponsel',
              icon: Icons.brightness_auto_outlined,
            ),
            buildOption(
              mode: ThemeMode.light,
              title: 'Mode Terang',
              subtitle: 'Glassmorphism zamrud terang klasik',
              icon: Icons.light_mode_outlined,
            ),
            buildOption(
              mode: ThemeMode.dark,
              title: 'Mode Gelap',
              subtitle: 'Nuansa zamrud malam hemat daya',
              icon: Icons.dark_mode_outlined,
            ),
          ],
        );
      },
    ),
  );
}

void showServerSyncSheet({
  required BuildContext context,
  required AppState state,
  required String subtitle,
  required String addressLabel,
}) {
  final urlController = TextEditingController(text: state.apiBaseUrl);
  showAdaptiveFrostedSheet(
    context: context,
    child: ListenableBuilder(
      listenable: state,
      builder: (sheetCtx, _) {
        final isDark = Theme.of(sheetCtx).brightness == Brightness.dark;
        final titleColor =
            isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
        final subColor =
            isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
        final divColor = isDark ? AppColors.hairlineDark : AppColors.hairline;

        Widget infoRow(String label, String value) => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    label,
                    style: AppTypography.caption.copyWith(
                      fontSize: 13,
                      color: subColor,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  flex: 3,
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: AppTypography.title.copyWith(
                      fontSize: 13,
                      color: titleColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            );

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sinkronisasi & Server SMK Pro',
              style: AppTypography.h2.copyWith(color: titleColor),
            ),
            const SizedBox(height: 2),
            Text(subtitle, style: AppTypography.caption.copyWith(color: subColor)),
            const SizedBox(height: AppSpacing.s16),
            infoRow(
              'Status Koneksi',
              state.isConnectedToBackend && !state.isOffline
                  ? 'Terhubung Langsung'
                  : 'Mode Offline (Cache Lokal)',
            ),
            Divider(color: divColor, height: 16),
            infoRow(
              'Sinkronisasi Terakhir',
              state.lastSyncedAt.isEmpty ? '-' : state.lastSyncedAt,
            ),
            Divider(color: divColor, height: 16),
            infoRow('Lokasi', addressLabel),
            const SizedBox(height: AppSpacing.s16),
            Text(
              'URL Backend SMK Pro',
              style: AppTypography.label.copyWith(color: titleColor),
            ),
            const SizedBox(height: AppSpacing.s8),
            TextField(
              controller: urlController,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                hintText: 'https://smk.sobatpermata.my.id',
                prefixIcon: Icon(Icons.dns_outlined, size: 18),
              ),
            ),
            const SizedBox(height: AppSpacing.s12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      state.setApiBaseUrl(urlController.text);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('URL server disimpan: ${state.apiBaseUrl}'),
                        ),
                      );
                    },
                    child: const Text('Simpan URL'),
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: state.isLoading
                        ? null
                        : () async {
                            state.setApiBaseUrl(urlController.text);
                            final ok = await state.syncFromServer();
                            if (!sheetCtx.mounted) return;
                            Navigator.pop(sheetCtx);
                            if (ok && context.mounted) {
                              await showSuccessLottieDialog(
                                context,
                                title: 'Sinkronisasi Berhasil',
                                subtitle: 'Data portal terbaru telah dimuat.',
                              );
                            } else if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    state.lastSyncError ??
                                        'Server belum terjangkau, memakai cache lokal.',
                                  ),
                                ),
                              );
                            }
                          },
                    child: Text(
                      state.isLoading ? 'Menyinkronkan...' : 'Sinkronkan',
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    ),
  );
}
