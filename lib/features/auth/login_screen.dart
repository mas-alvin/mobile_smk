import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/core/theme/app_colors.dart';
import 'package:mobile_smk/core/theme/app_spacing.dart';
import 'package:mobile_smk/core/theme/app_typography.dart';
import 'package:mobile_smk/core/widgets/glass_surface.dart';
import 'package:mobile_smk/core/widgets/motion_helpers.dart';
import 'package:mobile_smk/state/app_state.dart';

/// Halaman Login minimalis dengan teks ringkas dan opsi Continue with Google.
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
  final TextEditingController _nisnController =
      TextEditingController(text: '0081234567');
  final TextEditingController _passwordController =
      TextEditingController(text: 'siswa123');
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _nisnController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _errorMessage = null);
    final err = await widget.state.signInWithStudentAccount(
      nisnOrUsername: _nisnController.text,
      password: _passwordController.text,
    );
    if (mounted && err != null) {
      setState(() => _errorMessage = err);
    }
  }

  Future<void> _submitGoogle() async {
    setState(() => _errorMessage = null);
    await widget.state.signInWithGoogle();
  }

  void _openServerConfigSheet(BuildContext context) {
    final urlController =
        TextEditingController(text: widget.state.apiBaseUrl);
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
            color: Colors.white.withValues(alpha: 0.98),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s20,
                  AppSpacing.s16,
                  AppSpacing.s20,
                  AppSpacing.s24,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Alamat Server SMK Pro', style: AppTypography.h2),
                    const SizedBox(height: 4),
                    Text(
                      'Sesuaikan URL backend Laravel smk-pro (emulator, IP Wi-Fi lokal, atau domain).',
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    TextField(
                      controller: urlController,
                      keyboardType: TextInputType.url,
                      decoration: const InputDecoration(
                        hintText: 'http://10.0.2.2:5253',
                        prefixIcon: Icon(Icons.dns_outlined, size: 18),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    Wrap(
                      spacing: AppSpacing.s8,
                      runSpacing: AppSpacing.s8,
                      children: [
                        ActionChip(
                          label: const Text('Localhost (localhost:5253)'),
                          onPressed: () =>
                              urlController.text = 'http://localhost:5253',
                        ),
                        ActionChip(
                          label: const Text('Emulator (10.0.2.2:5253)'),
                          onPressed: () =>
                              urlController.text = 'http://10.0.2.2:5253',
                        ),
                        ActionChip(
                          label: const Text('smk.sobatpermata.my.id'),
                          onPressed: () => urlController.text =
                              'https://smk.sobatpermata.my.id',
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          widget.state.setApiBaseUrl(urlController.text);
                          Navigator.pop(ctx);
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasMobile,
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
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: AppColors.neutral900,
                        ),
                      )
                    else
                      const SizedBox(width: AppSpacing.s8),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => _openServerConfigSheet(context),
                      icon: const Icon(
                        Icons.dns_outlined,
                        size: 16,
                        color: AppColors.brandPrimary,
                      ),
                      label: const Text(
                        'Server SMK Pro',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.brandPrimary,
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
                            // Header Login Minimalis
                            Column(
                              children: [
                                Image.asset(
                                  'assets/images/logo_al_mujtama.png',
                                  width: 56,
                                  height: 56,
                                  fit: BoxFit.contain,
                                  cacheWidth: 180,
                                  gaplessPlayback: true,
                                ),
                                const SizedBox(height: AppSpacing.s12),
                                Text(
                                  'Masuk Akun',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.h1.copyWith(fontSize: 22),
                                ),
                                const SizedBox(height: AppSpacing.s4),
                                Text(
                                  'Portal Wali Siswa SMK Al-Mujtama\'',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.caption,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.s24),

                            // Form Minimalis + Tombol Continue with Google
                            GlassContainer(
                              padding: const EdgeInsets.all(AppSpacing.s20),
                              borderRadius: 24,
                              fillColor: Colors.white.withValues(alpha: 0.80),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'NISN / Username',
                                    style: AppTypography.label,
                                  ),
                                  const SizedBox(height: AppSpacing.s8),
                                  TextField(
                                    controller: _nisnController,
                                    textInputAction: TextInputAction.next,
                                    decoration: const InputDecoration(
                                      hintText: 'Masukkan NISN atau username',
                                      prefixIcon: Icon(
                                        Icons.badge_outlined,
                                        size: 18,
                                        color: AppColors.neutral500,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.s16),
                                  Text(
                                    'Kata Sandi',
                                    style: AppTypography.label,
                                  ),
                                  const SizedBox(height: AppSpacing.s8),
                                  TextField(
                                    controller: _passwordController,
                                    obscureText: _obscurePassword,
                                    textInputAction: TextInputAction.done,
                                    onSubmitted: (_) => _submit(),
                                    decoration: InputDecoration(
                                      hintText: 'Masukkan kata sandi',
                                      prefixIcon: const Icon(
                                        Icons.lock_outline_rounded,
                                        size: 18,
                                        color: AppColors.neutral500,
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
                                          color: AppColors.neutral500,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (_errorMessage != null) ...[
                                    const SizedBox(height: AppSpacing.s12),
                                    Container(
                                      width: double.infinity,
                                      padding:
                                          const EdgeInsets.all(AppSpacing.s12),
                                      decoration: BoxDecoration(
                                        color: AppColors.dangerBg,
                                        borderRadius: BorderRadius.circular(
                                          AppSpacing.radiusButton,
                                        ),
                                      ),
                                      child: Text(
                                        _errorMessage!,
                                        style: AppTypography.caption.copyWith(
                                          color: AppColors.danger,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: AppSpacing.s20),
                                  SizedBox(
                                    width: double.infinity,
                                    height: AppSpacing.minTouchTarget,
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: widget.state.isSigningIn
                                            ? null
                                            : _submit,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        child: Ink(
                                          decoration: BoxDecoration(
                                            gradient:
                                                AppColors.headerEmeraldGradient,
                                            borderRadius:
                                                BorderRadius.circular(999),
                                            boxShadow: AppSpacing.elevation1,
                                          ),
                                          child: Center(
                                            child: widget.state.isSigningIn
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
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.s16),
                                  Row(
                                    children: [
                                      const Expanded(
                                        child: Divider(
                                          color: AppColors.hairline,
                                          height: 1,
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.s12,
                                        ),
                                        child: Text(
                                          'atau',
                                          style: AppTypography.caption,
                                        ),
                                      ),
                                      const Expanded(
                                        child: Divider(
                                          color: AppColors.hairline,
                                          height: 1,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.s16),
                                  SizedBox(
                                    width: double.infinity,
                                    height: AppSpacing.minTouchTarget,
                                    child: OutlinedButton(
                                      onPressed: widget.state.isSigningIn
                                          ? null
                                          : _submitGoogle,
                                      style: OutlinedButton.styleFrom(
                                        backgroundColor:
                                            Colors.white.withValues(alpha: 0.92),
                                        side: const BorderSide(
                                          color: AppColors.neutral200,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(999),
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
                                          const Flexible(
                                            child: Text(
                                              'Continue with Google',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: AppColors.neutral900,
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
