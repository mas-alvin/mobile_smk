import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/widgets/change_password_card.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/profile_ui_kit.dart';
import 'package:mobile_smk/core/widgets/standard_form_fields.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Halaman khusus Keamanan Akun & Pengubahan Kata Sandi (terpisah dari Edit Biodata)
/// untuk peran Siswa/Wali maupun Guru.
class AccountSecurityScreen extends StatelessWidget {
  const AccountSecurityScreen({
    super.key,
    required this.state,
  });

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isTeacher = state.isTeacher;
    final accountName =
        isTeacher ? state.activeTeacher.name : state.activeStudent.name;
    final identityLabel = isTeacher ? 'NIP / NIY' : 'NISN';
    final identityValue =
        isTeacher ? state.activeTeacher.nip : state.activeStudent.nisn;
    final ssoAccount = isTeacher
        ? state.activeTeacher.ssoAccount
        : state.activeStudent.ssoAccount;

    return Scaffold(
      backgroundColor: isDark ? AppColors.canvasDark : AppColors.canvasMobile,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            const ProfileMinimalAppBar(title: 'Keamanan Akun'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s16,
                  AppSpacing.s12,
                  AppSpacing.s16,
                  AppSpacing.s32,
                ),
                children: [
                  StandardFormSectionCard(
                    title: 'Identitas Masuk',
                    subtitle:
                        'Akun dan kredensial login yang terhubung ke portal Smart SMK.',
                    icon: Icons.verified_user_outlined,
                    children: [
                      StandardReadOnlyInfoList(
                        rows: [
                          (
                            label: 'Nama Pemilik Akun',
                            value: accountName,
                            mono: false,
                          ),
                          (
                            label: identityLabel,
                            value: identityValue,
                            mono: true,
                          ),
                          (
                            label: 'Email / Akun SSO',
                            value: ssoAccount,
                            mono: false,
                          ),
                          (
                            label: 'Peran Portal',
                            value: isTeacher ? 'Guru / Pendidik' : 'Siswa / Wali',
                            mono: false,
                          ),
                        ],
                      ),
                    ],
                  ).animateStaggered(0),
                  const SizedBox(height: AppSpacing.s16),
                  ChangePasswordCard(state: state).animateStaggered(1),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
