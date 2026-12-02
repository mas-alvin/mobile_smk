import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/status_badge.dart';
import 'package:mobile_smk/core/widgets/stripe_card.dart';
import 'package:mobile_smk/models/school_models.dart';
import 'package:mobile_smk/state/app_state.dart';

/// WL-PRF-01: Profil Anak, Pengaturan Live Chat & Switcher Mode Guru/BK.
class WaliProfileScreen extends StatelessWidget {
  const WaliProfileScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final student = state.activeStudent;

    return Column(
      children: [
        Container(
          width: double.infinity,
          color: AppColors.brandPrimary,
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + AppSpacing.md,
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            bottom: AppSpacing.lg,
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.ctaPrimary,
                child: Text(
                  student.name.substring(0, 1),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.switcherLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'NISN ${student.nisn} • Kartu RFID Aktif',
                      style: AppTypography.mono.copyWith(
                        color: AppColors.brandAccentLime,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Text('DATA AKADEMIK & KONTAK', style: AppTypography.sectionLabel),
              const SizedBox(height: AppSpacing.sm),
              StripeCard(
                stripeColor: AppColors.brandPrimary,
                child: Column(
                  children: [
                    _InfoRow(label: 'Unit Sekolah', value: 'SMK ${student.unitLabel}'),
                    const Divider(),
                    _InfoRow(label: 'Kompetensi Keahlian', value: student.jurusan),
                    const Divider(),
                    _InfoRow(label: 'Wali Kelas', value: student.homeroomTeacher),
                    const Divider(),
                    _InfoRow(label: 'Guru BK Pendamping', value: student.bkCounselor),
                    const Divider(),
                    _InfoRow(label: 'Terminal Gerbang', value: student.gateName),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('PENGATURAN LIVE CHAT OTOMATIS', style: AppTypography.sectionLabel),
              const SizedBox(height: AppSpacing.sm),
              StripeCard(
                stripeColor: AppColors.stripeEmerald,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Terima Pesan Masuk Otomatis',
                        style: AppTypography.title,
                      ),
                      subtitle: Text(
                        'Aktifkan simulasi stream pesan otomatis dari Guru BK, Wali Kelas & Gerbang RFID.',
                        style: AppTypography.caption,
                      ),
                      value: state.autoChatEnabled,
                      activeThumbColor: AppColors.ctaPrimary,
                      onChanged: state.toggleAutoChat,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          state.triggerIncomingAutoMessage();
                          state.openLiveChatTab();
                        },
                        icon: const Icon(Icons.mark_chat_unread_outlined, size: 17),
                        label: const Text('Kirim Tes Pesan Otomatis Sekarang'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('SWITCH PERAN APLIKASI (SSO)', style: AppTypography.sectionLabel),
              const SizedBox(height: AppSpacing.sm),
              StripeCard(
                stripeColor: AppColors.stripeBlue,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Workspace Guru Mapel, Wali Kelas & Guru BK',
                            style: AppTypography.title,
                          ),
                        ),
                        const StatusBadge(
                          label: 'GR-HOME-01',
                          textColor: AppColors.semanticInfoText,
                          backgroundColor: AppColors.semanticInfoBg,
                          isMono: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Buka layar operasional Guru: Triage Siswa Kritis Alpa ≥ 3 Hari, Form Jurnal P1-P16, dan Tarik Status Gerbang.',
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            state.setWorkspaceMode(AppWorkspaceMode.guru),
                        icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                        label: const Text('Beralih ke Workspace Guru & BK'),
                      ),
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(label, style: AppTypography.caption),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.title.copyWith(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
