import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Halaman Login produksi tanpa data dummy bawaan,
/// dilengkapi validasi Form, SafeArea, state tombol ditekan/nonaktif, dan dukungan Dark Mode.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.state,
    this.onBackToWelcome,
  });

  final AppState state;
  final VoidCallback? onBackToWelcome;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _submittedOnce = false;
  String? _errorMessage;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _submittedOnce = true;
      _errorMessage = null;
    });

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final err = await widget.state.signInWithStudentAccount(
      nisnOrUsername: _usernameController.text,
      password: _passwordController.text,
    );

    if (mounted && err != null) {
      setState(() => _errorMessage = err);
    }
  }

  Future<void> _openGoogleLoginSheet() async {
    final googleFormKey = GlobalKey<FormState>();
    final emailCtrl = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark
        ? AppColors.surfaceDark.withValues(alpha: 0.98)
        : Colors.white.withValues(alpha: 0.98);
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

    final String? enteredEmail = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(minWidth: double.infinity),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: Container(
            width: double.infinity,
            color: sheetBg,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s20,
                  AppSpacing.s16,
                  AppSpacing.s20,
                  AppSpacing.s24,
                ),
                child: Form(
                  key: googleFormKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.hairlineDark
                                : AppColors.neutral200,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      Text(
                        'Masuk dengan Email Google',
                        style: AppTypography.h2.copyWith(color: titleColor),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Masukkan alamat email Google yang terdaftar pada akun siswa atau guru Anda di SMK Pro.',
                        style: AppTypography.caption.copyWith(color: subColor),
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      TextFormField(
                        controller: emailCtrl,
                        autofocus: true,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          labelText: 'Email Google Terdaftar',
                          hintText: 'nama@gmail.com',
                          prefixIcon: Icon(Icons.alternate_email_rounded, size: 18),
                        ),
                        validator: (val) {
                          final v = (val ?? '').trim();
                          if (v.isEmpty) {
                            return 'Email Google wajib diisi.';
                          }
                          if (!v.contains('@') || !v.contains('.')) {
                            return 'Format email tidak valid.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      ElevatedButton(
                        onPressed: () {
                          if (googleFormKey.currentState?.validate() ?? false) {
                            Navigator.pop(ctx, emailCtrl.text.trim());
                          }
                        },
                        child: const Text('Lanjutkan Masuk'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    emailCtrl.dispose();
    if (enteredEmail == null || !mounted) return;

    setState(() => _errorMessage = null);
    final err = await widget.state.signInWithGoogle(email: enteredEmail);
    if (mounted && err != null) {
      setState(() => _errorMessage = err);
    }
  }

  void _openServerConfigSheet(BuildContext context) {
    final configKey = GlobalKey<FormState>();
    final urlController =
        TextEditingController(text: widget.state.apiBaseUrl);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark
        ? AppColors.surfaceDark.withValues(alpha: 0.98)
        : Colors.white.withValues(alpha: 0.98);
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(minWidth: double.infinity),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: Container(
            width: double.infinity,
            color: sheetBg,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s20,
                  AppSpacing.s16,
                  AppSpacing.s20,
                  AppSpacing.s24,
                ),
                child: Form(
                  key: configKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Alamat Server SMK Pro',
                        style: AppTypography.h2.copyWith(color: titleColor),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Sesuaikan URL backend Laravel smk-pro (domain produksi, emulator, atau server lokal).',
                        style: AppTypography.caption.copyWith(color: subColor),
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      TextFormField(
                        controller: urlController,
                        keyboardType: TextInputType.url,
                        decoration: const InputDecoration(
                          hintText: 'https://smk.sobatpermata.my.id',
                          prefixIcon: Icon(Icons.dns_outlined, size: 18),
                        ),
                        validator: (val) {
                          final v = (val ?? '').trim();
                          if (v.isEmpty) return 'Alamat server wajib diisi.';
                          if (!v.startsWith('http://') &&
                              !v.startsWith('https://')) {
                            return 'Gunakan awalan http:// atau https://';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      Wrap(
                        spacing: AppSpacing.s8,
                        runSpacing: AppSpacing.s8,
                        children: [
                          ActionChip(
                            label: const Text('smk.sobatpermata.my.id'),
                            onPressed: () => urlController.text =
                                'https://smk.sobatpermata.my.id',
                          ),
                          ActionChip(
                            label: const Text('Emulator (10.0.2.2:5253)'),
                            onPressed: () =>
                                urlController.text = 'http://10.0.2.2:5253',
                          ),
                          ActionChip(
                            label: const Text('Localhost (:5253)'),
                            onPressed: () =>
                                urlController.text = 'http://localhost:5253',
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            if (configKey.currentState?.validate() ?? false) {
                              widget.state.setApiBaseUrl(urlController.text);
                              Navigator.pop(ctx);
                            }
                          },
                          child: const Text('Simpan Alamat Server'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ).whenComplete(urlController.dispose);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final labelColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral700;
    final subColor =
        isDark ? AppColors.textDarkSecondary : AppColors.neutral500;
    final accentColor =
        isDark ? AppColors.brandAccentYellow : AppColors.brandPrimary;
    final dividerColor = isDark ? AppColors.hairlineDark : AppColors.hairline;
    final isBusy = widget.state.isSigningIn;

    return Scaffold(
      backgroundColor: isDark ? AppColors.canvasDark : AppColors.canvasMobile,
      body: GlassMeshBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s8,
                  AppSpacing.s4,
                  AppSpacing.s12,
                  0,
                ),
                child: Row(
                  children: [
                    if (widget.onBackToWelcome != null)
                      IconButton(
                        tooltip: 'Kembali ke beranda awal',
                        onPressed: widget.onBackToWelcome,
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          color: titleColor,
                        ),
                      )
                    else
                      const SizedBox(width: AppSpacing.s8),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => _openServerConfigSheet(context),
                      icon: Icon(
                        Icons.dns_outlined,
                        size: 16,
                        color: accentColor,
                      ),
                      label: Text(
                        'Server SMK Pro',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: accentColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s20,
                      vertical: AppSpacing.s16,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 400),
                      child: SmoothEntrance(
                        offsetY: 10,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Column(
                              children: [
                                Image.asset(
                                  'assets/images/logo_al_mujtama.png',
                                  width: 58,
                                  height: 58,
                                  fit: BoxFit.contain,
                                  cacheWidth: 180,
                                  gaplessPlayback: true,
                                ),
                                const SizedBox(height: AppSpacing.s12),
                                Text(
                                  'Masuk Akun',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.h1.copyWith(
                                    fontSize: 22,
                                    color: titleColor,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s4),
                                Text(
                                  'Smart SMK • Portal Siswa & Guru',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.caption.copyWith(
                                    color: subColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.s24),

                            GlassContainer(
                              padding: const EdgeInsets.all(AppSpacing.s20),
                              borderRadius: 24,
                              fillColor: Colors.white.withValues(alpha: 0.84),
                              child: Form(
                                key: _formKey,
                                autovalidateMode: _submittedOnce
                                    ? AutovalidateMode.onUserInteraction
                                    : AutovalidateMode.disabled,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'NISN / NIP / Email',
                                      style: AppTypography.label.copyWith(
                                        color: labelColor,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.s8),
                                    TextFormField(
                                      controller: _usernameController,
                                      enabled: !isBusy,
                                      textInputAction: TextInputAction.next,
                                      keyboardType: TextInputType.emailAddress,
                                      decoration: InputDecoration(
                                        hintText: 'Masukkan NISN, NIP, atau email',
                                        prefixIcon: Icon(
                                          Icons.person_outline,
                                          size: 18,
                                          color: subColor,
                                        ),
                                      ),
                                      validator: (value) {
                                        final v = (value ?? '').trim();
                                        if (v.isEmpty) {
                                          return 'NISN, NIP, atau email wajib diisi.';
                                        }
                                        if (v.length < 3) {
                                          return 'Minimal 3 karakter.';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: AppSpacing.s16),
                                    Text(
                                      'Kata Sandi',
                                      style: AppTypography.label.copyWith(
                                        color: labelColor,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.s8),
                                    TextFormField(
                                      controller: _passwordController,
                                      enabled: !isBusy,
                                      obscureText: _obscurePassword,
                                      textInputAction: TextInputAction.done,
                                      onFieldSubmitted: (_) {
                                        if (!isBusy) _submit();
                                      },
                                      decoration: InputDecoration(
                                        hintText: 'Masukkan kata sandi',
                                        prefixIcon: Icon(
                                          Icons.lock_outline_rounded,
                                          size: 18,
                                          color: subColor,
                                        ),
                                        suffixIcon: IconButton(
                                          tooltip: _obscurePassword
                                              ? 'Tampilkan sandi'
                                              : 'Sembunyikan sandi',
                                          onPressed: () => setState(
                                            () => _obscurePassword =
                                                !_obscurePassword,
                                          ),
                                          icon: Icon(
                                            _obscurePassword
                                                ? Icons.visibility_outlined
                                                : Icons.visibility_off_outlined,
                                            size: 18,
                                            color: subColor,
                                          ),
                                        ),
                                      ),
                                      validator: (value) {
                                        final v = (value ?? '').trim();
                                        if (v.isEmpty) {
                                          return 'Kata sandi wajib diisi.';
                                        }
                                        if (v.length < 4) {
                                          return 'Kata sandi minimal 4 karakter.';
                                        }
                                        return null;
                                      },
                                    ),
                                    if (_errorMessage != null) ...[
                                      const SizedBox(height: AppSpacing.s12),
                                      Container(
                                        width: double.infinity,
                                        padding:
                                            const EdgeInsets.all(AppSpacing.s12),
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? const Color(0xFF2B1214)
                                              : AppColors.dangerBg,
                                          borderRadius: BorderRadius.circular(
                                            AppSpacing.radiusButton,
                                          ),
                                          border: Border.all(
                                            color: (isDark
                                                    ? const Color(0xFFFCA5A5)
                                                    : AppColors.danger)
                                                .withValues(alpha: 0.35),
                                          ),
                                        ),
                                        child: Text(
                                          _errorMessage!,
                                          style: AppTypography.caption.copyWith(
                                            color: isDark
                                                ? const Color(0xFFFCA5A5)
                                                : AppColors.danger,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: AppSpacing.s20),
                                    TactilePress(
                                      enabled: !isBusy,
                                      onTap: isBusy ? null : _submit,
                                      borderRadius: 999,
                                      child: Container(
                                        width: double.infinity,
                                        height: AppSpacing.minTouchTarget,
                                        decoration: BoxDecoration(
                                          gradient:
                                              AppColors.headerEmeraldGradient,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          boxShadow: AppSpacing.elevation1,
                                        ),
                                        child: Center(
                                          child: isBusy
                                              ? const SizedBox(
                                                  width: 20,
                                                  height: 20,
                                                  child:
                                                      CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    color: Colors.white,
                                                  ),
                                                )
                                              : const Text(
                                                  'Masuk',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.s16),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Divider(
                                            color: dividerColor,
                                            height: 1,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.s12,
                                          ),
                                          child: Text(
                                            'atau',
                                            style: AppTypography.caption
                                                .copyWith(color: subColor),
                                          ),
                                        ),
                                        Expanded(
                                          child: Divider(
                                            color: dividerColor,
                                            height: 1,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.s16),
                                    TactilePress(
                                      enabled: !isBusy,
                                      onTap: isBusy
                                          ? null
                                          : _openGoogleLoginSheet,
                                      borderRadius: 999,
                                      child: Container(
                                        width: double.infinity,
                                        height: AppSpacing.minTouchTarget,
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? AppColors.surfaceElevatedDark
                                              : Colors.white
                                                  .withValues(alpha: 0.92),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          border: Border.all(
                                            color: isDark
                                                ? AppColors.hairlineDark
                                                : AppColors.neutral200,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CustomPaint(
                                                painter: _GoogleLogoPainter(),
                                              ),
                                            ),
                                            const SizedBox(width: AppSpacing.s8),
                                            Flexible(
                                              child: Text(
                                                'Continue with Google',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: titleColor,
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Painter logo 'G' Google empat warna resmi.
class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.44;
    final stroke = size.width * 0.19;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    // Merah (atas)
    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -2.55, 1.90, false, paint);

    // Kuning (kiri)
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, 2.45, 1.32, false, paint);

    // Hijau (bawah)
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 0.55, 1.92, false, paint);

    // Biru (kanan bawah + palang horizontal)
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -0.05, 0.65, false, paint);

    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(center.dx, center.dy + stroke * 0.05),
      Offset(center.dx + radius, center.dy + stroke * 0.05),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
