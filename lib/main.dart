import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/app_shell.dart';
import 'package:mobile_smk/core/theme/app_theme.dart';
import 'package:mobile_smk/features/auth/splash_screen.dart';
import 'package:mobile_smk/features/auth/welcome_screen.dart';
import 'package:mobile_smk/state/app_state.dart';

void main() {
  runApp(const ESmkAmtApp());
}

/// Aplikasi e-SMK Al-Mujtama' Mobile khusus Portal Wali Siswa.
class ESmkAmtApp extends StatefulWidget {
  const ESmkAmtApp({
    super.key,
    this.showSplash = true,
    this.showWelcome = true,
    this.initialAuthenticated = false,
  });

  final bool showSplash;
  final bool showWelcome;
  final bool initialAuthenticated;

  @override
  State<ESmkAmtApp> createState() => _ESmkAmtAppState();
}

class _ESmkAmtAppState extends State<ESmkAmtApp> {
  late final AppState _appState;
  late bool _splashDone;
  late bool _welcomeDone;
  bool _imagesPrecached = false;

  @override
  void initState() {
    super.initState();
    _appState = AppState(initialAuthenticated: widget.initialAuthenticated);
    _splashDone = !widget.showSplash;
    _welcomeDone = !widget.showWelcome || widget.initialAuthenticated;
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    await _appState.restoreSession();
    if (!mounted) return;
    if (_appState.isAuthenticated) {
      setState(() => _welcomeDone = true);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_imagesPrecached) {
      _imagesPrecached = true;
      precacheImage(
        const ResizeImage(
          AssetImage('assets/images/logo_al_mujtama.png'),
          width: 256,
        ),
        context,
      );
      precacheImage(
        const ResizeImage(
          AssetImage('assets/images/santri_abdullah.jpg'),
          width: 288,
        ),
        context,
      );
      precacheImage(
        const ResizeImage(
          AssetImage('assets/images/welcome_onboarding.jpg'),
          width: 800,
        ),
        context,
      );
    }
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget activeChild;
    if (!_splashDone) {
      activeChild = SplashScreen(
        key: const ValueKey<String>('splash'),
        onFinished: () => setState(() => _splashDone = true),
      );
    } else if (!_welcomeDone) {
      activeChild = WelcomeScreen(
        key: const ValueKey<String>('welcome'),
        onGetStarted: () => setState(() => _welcomeDone = true),
      );
    } else {
      activeChild = AppShell(
        key: const ValueKey<String>('shell'),
        state: _appState,
        onShowWelcome: () => setState(() => _welcomeDone = false),
      );
    }

    return MaterialApp(
      title: 'Smart SMK',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeOutCubic,
        child: activeChild,
      ),
    );
  }
}
