import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/app_shell.dart';
import 'package:mobile_smk/core/theme/app_theme.dart';
import 'package:mobile_smk/features/auth/splash_screen.dart';
import 'package:mobile_smk/features/auth/welcome_screen.dart';
import 'package:mobile_smk/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  static const String _prefOnboardingSeenKey = 'smk_onboarding_seen_v1';

  late final AppState _appState;
  late bool _splashTimerDone;
  late bool _sessionRestored;
  late bool _welcomeDone;
  bool _imagesPrecached = false;

  @override
  void initState() {
    super.initState();
    _appState = AppState(initialAuthenticated: widget.initialAuthenticated);
    _splashTimerDone = !widget.showSplash;
    _sessionRestored = widget.initialAuthenticated;
    _welcomeDone = !widget.showWelcome || widget.initialAuthenticated;
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    bool seenOnboarding = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      seenOnboarding = prefs.getBool(_prefOnboardingSeenKey) ?? false;
    } catch (_) {}

    await _appState.restoreSession();
    if (!mounted) return;
    setState(() {
      _sessionRestored = true;
      if (_appState.isAuthenticated || seenOnboarding) {
        _welcomeDone = true;
      }
    });
  }

  Future<void> _completeOnboarding() async {
    setState(() => _welcomeDone = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefOnboardingSeenKey, true);
    } catch (_) {}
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
          AssetImage('assets/images/school_cover_banner.jpg'),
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
    if (widget.showSplash && (!_splashTimerDone || !_sessionRestored)) {
      activeChild = SplashScreen(
        key: const ValueKey<String>('splash'),
        onFinished: () => setState(() => _splashTimerDone = true),
      );
    } else if (!_sessionRestored) {
      activeChild = const Scaffold(
        key: ValueKey<String>('boot-restore'),
        backgroundColor: Color(0xFF062C1E),
      );
    } else if (!_welcomeDone) {
      activeChild = WelcomeScreen(
        key: const ValueKey<String>('welcome'),
        onGetStarted: _completeOnboarding,
      );
    } else {
      activeChild = AppShell(
        key: const ValueKey<String>('shell'),
        state: _appState,
        onShowWelcome: () => setState(() => _welcomeDone = false),
      );
    }

    return ListenableBuilder(
      listenable: _appState,
      builder: (context, _) {
        return MaterialApp(
          title: 'Smart SMK',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _appState.themeMode,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeOutCubic,
            child: activeChild,
          ),
        );
      },
    );
  }
}
