import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/app_shell.dart';
import 'package:mobile_smk/core/theme/app_theme.dart';
import 'package:mobile_smk/features/auth/splash_screen.dart';
import 'package:mobile_smk/state/app_state.dart';

void main() {
  runApp(const ESmkAmtApp());
}

/// Aplikasi e-SMK Al-Mujtama' Mobile khusus Portal Wali Siswa.
class ESmkAmtApp extends StatefulWidget {
  const ESmkAmtApp({
    super.key,
    this.showSplash = true,
    this.initialAuthenticated = false,
  });

  final bool showSplash;
  final bool initialAuthenticated;

  @override
  State<ESmkAmtApp> createState() => _ESmkAmtAppState();
}

class _ESmkAmtAppState extends State<ESmkAmtApp> {
  late final AppState _appState;
  late bool _splashDone;

  @override
  void initState() {
    super.initState();
    _appState = AppState(initialAuthenticated: widget.initialAuthenticated);
    _splashDone = !widget.showSplash;
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'e-SMK Al-Mujtama\'',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeOutCubic,
        child: _splashDone
            ? AppShell(key: const ValueKey<String>('shell'), state: _appState)
            : SplashScreen(
                key: const ValueKey<String>('splash'),
                onFinished: () => setState(() => _splashDone = true),
              ),
      ),
    );
  }
}
