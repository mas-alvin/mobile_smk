import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/core/widgets/standard_form_fields.dart';
import 'package:mobile_smk/core/widgets/theme_and_sync_sheets.dart';
import 'package:mobile_smk/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Halaman Login modern berdesain wave header Zamrud Smart SMK:
/// - Wave header Zamrud mulus di atas (tanpa latar foto/oval pada logo) + pengubah Tema di kanan atas
/// - Form bersih adaptif Terang/Gelap + link Lupa Kata Sandi + tombol Masuk
/// - Hanya Google Sign-In ("Continue with Google") pada bagian masuk alternatif.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.state, this.onBackToWelcome});

  final AppState state;
  final VoidCallback? onBackToWelcome;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const String _prefSavedIdentifierKey = 'smk_saved_login_identifier';

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _submittedOnce = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadRememberedIdentifier();
  }

  Future<void> _loadRememberedIdentifier() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_prefSavedIdentifierKey)?.trim() ?? '';
      if (!mounted || saved.isEmpty) return;
      setState(() {
        _rememberMe = true;
        if (_usernameController.text.isEmpty) {
          _usernameController.text = saved;
        }
      });
    } catch (_) {}
  }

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

    try {
      final prefs = await SharedPreferences.getInstance();
      if (_rememberMe) {
        await prefs.setString(
          _prefSavedIdentifierKey,
          _usernameController.text.trim(),
        );
      } else {
        await prefs.remove(_prefSavedIdentifierKey);
      }
    } catch (_) {}

    final err = await widget.state.signInWithStudentAccount(
      nisnOrUsername: _usernameController.text,
      password: _passwordController.text,
    );

    if (mounted && err != null) {
      setState(() => _errorMessage = err);
    }
  }

  Future<void> _openGoogleLoginSheet() async {
    final String? enteredEmail = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(minWidth: double.infinity),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const _GoogleEmailSheetBody(),
    );

    if (enteredEmail == null || !mounted) return;

    setState(() => _errorMessage = null);
    final err = await widget.state.signInWithGoogle(email: enteredEmail);
    if (mounted && err != null) {
      setState(() => _errorMessage = err);
    }
  }

  void _showForgotPasswordDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusModal),
        ),
        title: Text(
          'Lupa Kata Sandi?',
          style: AppTypography.h2.copyWith(
            color: isDark ? AppColors.textDarkPrimary : AppColors.neutral900,
          ),
        ),
        content: Text(
          'Masuk satu pintu untuk Siswa, Guru, Staf & Admin:\n'
          '• Siswa: gunakan NISN / email + tanggal lahir atau sandi SSO.\n'
          '• Guru, Staf & Admin: gunakan email, username Backoffice, atau NIP + sandi SIMPONI/SSO.\n\n'
          'Hubungi Operator Sekolah / Admin SMK Pro jika perlu reset kata sandi.',
          style: AppTypography.body.copyWith(
            color: isDark ? AppColors.textDarkSecondary : AppColors.neutral700,
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  void _openServerConfigSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(minWidth: double.infinity),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _ServerConfigSheetBody(
        initialUrl: widget.state.apiBaseUrl,
        onSaveUrl: widget.state.setApiBaseUrl,
      ),
    );
  }

  IconData _themeActionIcon(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.dark:
        return Icons.dark_mode_rounded;
      case ThemeMode.light:
        return Icons.light_mode_rounded;
      case ThemeMode.system:
        return Icons.brightness_auto_rounded;
    }
  }

  InputDecoration _buildFieldDecoration({
    required String label,
    required String hint,
    required IconData icon,
    required Color fieldFill,
    Widget? suffixIcon,
  }) {
    return SmkInputDecoration.outlined(
      context: context,
      label: label,
      hint: hint.isEmpty ? null : hint,
      prefixIcon: icon,
      suffixIcon: suffixIcon,
      fillColor: fieldFill,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? AppColors.surfaceDark : Colors.white;
    final accentColor = isDark
        ? AppColors.brandAccentYellow
        : AppColors.brandPrimary;
    final labelColor = isDark
        ? AppColors.textDarkSecondary
        : AppColors.neutral700;
    final textColor = isDark ? AppColors.textDarkPrimary : AppColors.neutral900;
    final subColor = isDark
        ? AppColors.textDarkSecondary
        : AppColors.neutral500;
    final dividerColor = isDark ? AppColors.hairlineDark : AppColors.hairline;
    final fieldFill = isDark ? AppColors.surfaceDark : Colors.white;
    final isBusy = widget.state.isSigningIn;

    return Scaffold(
      backgroundColor: sheetBg,
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Lapisan Header bernuansa Islami (hijau zamrud pola geometris tenang di belakang panel form putih)
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          gradient: RadialGradient(
                            center: Alignment(0.0, -0.15),
                            radius: 1.05,
                            colors: [
                              Color(0xFF106845),
                              Color(0xFF0B4F38),
                              Color(0xFF063223),
                            ],
                            stops: [0.0, 0.55, 1.0],
                          ),
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              'assets/images/login_islamic_bg.jpg',
                              fit: BoxFit.cover,
                              alignment: Alignment.center,
                              gaplessPlayback: true,
                              opacity: AlwaysStoppedAnimation<double>(
                                isDark ? 0.16 : 0.20,
                              ),
                              errorBuilder: (_, _, _) => const RepaintBoundary(
                                child: CustomPaint(
                                  painter: _CalmIslamicPatternPainter(),
                                  size: Size.infinite,
                                ),
                              ),
                            ),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    const Color(
                                      0xFF073A28,
                                    ).withValues(alpha: isDark ? 0.34 : 0.10),
                                    const Color(
                                      0xFF0B4F38,
                                    ).withValues(alpha: isDark ? 0.26 : 0.06),
                                    const Color(
                                      0xFF063223,
                                    ).withValues(alpha: isDark ? 0.42 : 0.20),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.s12,
                          AppSpacing.s12,
                          AppSpacing.s12,
                          92,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                if (widget.onBackToWelcome != null)
                                  IconButton(
                                    tooltip: 'Kembali ke panduan awal',
                                    onPressed: widget.onBackToWelcome,
                                    icon: const Icon(
                                      Icons.arrow_back_rounded,
                                      color: Colors.white,
                                      size: 23,
                                    ),
                                  )
                                else
                                  const SizedBox(width: 48, height: 48),
                                const Spacer(),
                                ListenableBuilder(
                                  listenable: widget.state,
                                  builder: (ctx, _) => IconButton(
                                    tooltip: 'Tema',
                                    onPressed: () =>
                                        showThemePickerSheet(ctx, widget.state),
                                    icon: Icon(
                                      _themeActionIcon(widget.state.themeMode),
                                      size: 23,
                                      color: AppColors.brandAccentYellow,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.s16),
                            // Logo langsung di atas latar hijau Islami tanpa latar putih/bulat
                            Image.asset(
                              'assets/images/logo_al_mujtama.png',
                              width: 64,
                              height: 64,
                              fit: BoxFit.contain,
                              cacheWidth: 180,
                              gaplessPlayback: true,
                            ),
                            const SizedBox(height: AppSpacing.s12),
                            const Text(
                              'Masuk Akun',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Masuk satu pintu • Siswa, Guru, Staf & Admin',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.88),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Panel putih (atas rounded, bawah datar) menutupi sisi bawah latar hijau Islami
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: -1,
                      child: Container(
                        height: 28,
                        decoration: BoxDecoration(
                          color: sheetBg,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(28),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // Konten Form putih bersih di bawah lengkungan atas (sudut bawah datar)
                Container(
                  color: sheetBg,
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.s24,
                    AppSpacing.s12,
                    AppSpacing.s24,
                    MediaQuery.of(context).padding.bottom + AppSpacing.s24,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 400),
                      child: SmoothEntrance(
                        offsetY: 10,
                        child: Form(
                          key: _formKey,
                          autovalidateMode: _submittedOnce
                              ? AutovalidateMode.onUserInteraction
                              : AutovalidateMode.disabled,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextFormField(
                                controller: _usernameController,
                                enabled: !isBusy,
                                textInputAction: TextInputAction.next,
                                keyboardType: TextInputType.emailAddress,
                                style: TextStyle(color: textColor),
                                decoration: _buildFieldDecoration(
                                  label: 'NISN / NIP / Email',
                                  hint: 'Email, username, NISN, atau NIP',
                                  icon: Icons.person_rounded,
                                  fieldFill: fieldFill,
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

                              TextFormField(
                                controller: _passwordController,
                                enabled: !isBusy,
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.done,
                                style: TextStyle(color: textColor),
                                onFieldSubmitted: (_) {
                                  if (!isBusy) _submit();
                                },
                                decoration: _buildFieldDecoration(
                                  label: 'Kata Sandi',
                                  hint: '',
                                  icon: Icons.lock_outline_rounded,
                                  fieldFill: fieldFill,
                                  suffixIcon: IconButton(
                                    tooltip: _obscurePassword
                                        ? 'Tampilkan sandi'
                                        : 'Sembunyikan sandi',
                                    onPressed: () => setState(
                                      () =>
                                          _obscurePassword = !_obscurePassword,
                                    ),
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      size: 20,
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
                              const SizedBox(height: AppSpacing.s12),

                              Row(
                                children: [
                                  SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: Checkbox(
                                      value: _rememberMe,
                                      activeColor: AppColors.brandPrimary,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      onChanged: isBusy
                                          ? null
                                          : (v) => setState(
                                              () => _rememberMe = v ?? false,
                                            ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: isBusy
                                          ? null
                                          : () => setState(
                                              () => _rememberMe = !_rememberMe,
                                            ),
                                      child: Text(
                                        'Ingat saya',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.caption.copyWith(
                                          color: labelColor,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  TextButton(
                                    onPressed: isBusy
                                        ? null
                                        : () => _showForgotPasswordDialog(
                                            context,
                                          ),
                                    style: TextButton.styleFrom(
                                      foregroundColor: accentColor,
                                      padding: EdgeInsets.zero,
                                      minimumSize: const Size(0, 32),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: Text(
                                      'Lupa kata sandi?',
                                      style: TextStyle(
                                        color: accentColor,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              if (_errorMessage != null) ...[
                                const SizedBox(height: AppSpacing.s12),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF2B1214)
                                        : AppColors.dangerBg,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.danger.withValues(
                                        alpha: 0.35,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    _errorMessage!,
                                    style: AppTypography.caption.copyWith(
                                      color: isDark
                                          ? const Color(0xFFFCA5A5)
                                          : AppColors.danger,
                                    ),
                                  ),
                                ),
                              ],

                              const SizedBox(height: AppSpacing.s20),
                              TactilePress(
                                enabled: !isBusy,
                                onTap: isBusy ? null : _submit,
                                borderRadius: AppSpacing.radiusInput,
                                child: Container(
                                  height: 48,
                                  decoration: BoxDecoration(
                                    gradient: AppColors.headerEmeraldGradient,
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusInput,
                                    ),
                                    boxShadow: isDark
                                        ? const []
                                        : AppSpacing.elevation1,
                                  ),
                                  alignment: Alignment.center,
                                  child: isBusy
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Text(
                                          'Masuk',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                ),
                              ),

                              const SizedBox(height: AppSpacing.s20),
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
                                      'Atau masuk dengan',
                                      style: AppTypography.caption.copyWith(
                                        color: subColor,
                                      ),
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

                              // Hanya tombol masuk Google (tanpa Facebook / Apple / X)
                              TactilePress(
                                enabled: !isBusy,
                                onTap: isBusy ? null : _openGoogleLoginSheet,
                                borderRadius: AppSpacing.radiusInput,
                                child: Container(
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.surfaceElevatedDark
                                        : AppColors.surfaceCard,
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusInput,
                                    ),
                                    border: Border.all(color: dividerColor),
                                    boxShadow: isDark
                                        ? const []
                                        : AppSpacing.elevation1,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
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
                                            color: textColor,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: AppSpacing.s16),
                              Center(
                                child: TextButton.icon(
                                  onPressed: isBusy
                                      ? null
                                      : () => _openServerConfigSheet(context),
                                  style: TextButton.styleFrom(
                                    foregroundColor: subColor,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    minimumSize: const Size(0, 32),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  icon: Icon(
                                    Icons.dns_outlined,
                                    size: 14,
                                    color: subColor,
                                  ),
                                  label: Text(
                                    'Pengaturan Server SMK Pro',
                                    style: AppTypography.caption.copyWith(
                                      color: subColor,
                                      fontWeight: FontWeight.w500,
                                    ),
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

/// Pola geometris bintang Islami tone-on-tone hijau zamrud tenang sebagai cadangan
/// saat berkas gambar `login_islamic_bg.jpg` belum dibundel atau gagal dimuat.
class _CalmIslamicPatternPainter extends CustomPainter {
  const _CalmIslamicPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final strokePaint = Paint()
      ..color = const Color(0xFF208A5E).withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..isAntiAlias = true;

    const double cell = 84.0;
    final cols = (size.width / cell).ceil() + 1;
    final rows = (size.height / cell).ceil() + 1;

    for (var r = -1; r <= rows; r++) {
      for (var c = -1; c <= cols; c++) {
        final offsetX = (r.isOdd ? cell * 0.5 : 0.0) + c * cell;
        final center = Offset(offsetX, r * cell);
        _drawEightPointStar(canvas, center, cell * 0.36, strokePaint);
      }
    }
  }

  void _drawEightPointStar(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    final squareA = Path();
    final squareB = Path();
    for (var i = 0; i < 4; i++) {
      final a1 = (math.pi / 4) + i * (math.pi / 2);
      final p1 = Offset(
        center.dx + radius * math.cos(a1),
        center.dy + radius * math.sin(a1),
      );
      if (i == 0) {
        squareA.moveTo(p1.dx, p1.dy);
      } else {
        squareA.lineTo(p1.dx, p1.dy);
      }

      final a2 = i * (math.pi / 2);
      final p2 = Offset(
        center.dx + radius * math.cos(a2),
        center.dy + radius * math.sin(a2),
      );
      if (i == 0) {
        squareB.moveTo(p2.dx, p2.dy);
      } else {
        squareB.lineTo(p2.dx, p2.dy);
      }
    }
    squareA.close();
    squareB.close();
    canvas.drawPath(squareA, paint);
    canvas.drawPath(squareB, paint);
    canvas.drawCircle(center, radius * 0.42, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GoogleEmailSheetBody extends StatefulWidget {
  const _GoogleEmailSheetBody();

  @override
  State<_GoogleEmailSheetBody> createState() => _GoogleEmailSheetBodyState();
}

class _GoogleEmailSheetBodyState extends State<_GoogleEmailSheetBody> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  void _submitEmail() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.pop(context, _emailCtrl.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? AppColors.surfaceDark : Colors.white;
    final titleColor = isDark
        ? AppColors.textDarkPrimary
        : AppColors.neutral900;
    final subColor = isDark
        ? AppColors.textDarkSecondary
        : AppColors.neutral500;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: Container(
          width: double.infinity,
          color: sheetBg,
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s20,
                AppSpacing.s16,
                AppSpacing.s20,
                AppSpacing.s24,
              ),
              child: Form(
                key: _formKey,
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
                      controller: _emailCtrl,
                      autofocus: true,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submitEmail(),
                      decoration: SmkInputDecoration.outlined(
                        context: context,
                        label: 'Email Google Terdaftar',
                        hint: 'nama@gmail.com',
                        prefixIcon: Icons.alternate_email_rounded,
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
                      onPressed: _submitEmail,
                      child: const Text('Lanjutkan Masuk'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ServerConfigSheetBody extends StatefulWidget {
  const _ServerConfigSheetBody({
    required this.initialUrl,
    required this.onSaveUrl,
  });

  final String initialUrl;
  final ValueChanged<String> onSaveUrl;

  @override
  State<_ServerConfigSheetBody> createState() => _ServerConfigSheetBodyState();
}

class _ServerConfigSheetBodyState extends State<_ServerConfigSheetBody> {
  final GlobalKey<FormState> _configKey = GlobalKey<FormState>();
  late final TextEditingController _urlController = TextEditingController(
    text: widget.initialUrl,
  );

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _save() {
    if (_configKey.currentState?.validate() ?? false) {
      widget.onSaveUrl(_urlController.text);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? AppColors.surfaceDark : Colors.white;
    final titleColor = isDark
        ? AppColors.textDarkPrimary
        : AppColors.neutral900;
    final subColor = isDark
        ? AppColors.textDarkSecondary
        : AppColors.neutral500;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: Container(
          width: double.infinity,
          color: sheetBg,
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s20,
                AppSpacing.s16,
                AppSpacing.s20,
                AppSpacing.s24,
              ),
              child: Form(
                key: _configKey,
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
                      controller: _urlController,
                      keyboardType: TextInputType.url,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _save(),
                      decoration: SmkInputDecoration.outlined(
                        context: context,
                        label: 'Alamat Server SMK Pro',
                        hint: 'https://smk.sobatpermata.my.id',
                        prefixIcon: Icons.dns_outlined,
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
                          onPressed: () => _urlController.text =
                              'https://smk.sobatpermata.my.id',
                        ),
                        ActionChip(
                          label: const Text('Emulator (10.0.2.2:5253)'),
                          onPressed: () =>
                              _urlController.text = 'http://10.0.2.2:5253',
                        ),
                        ActionChip(
                          label: const Text('Localhost (:5253)'),
                          onPressed: () =>
                              _urlController.text = 'http://localhost:5253',
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _save,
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
    );
  }
}
