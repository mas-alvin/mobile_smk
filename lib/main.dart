import 'package:material_ui/material_ui.dart';
import 'package:mobile_smk/app_shell.dart';
import 'package:mobile_smk/core/theme/app_theme.dart';
import 'package:mobile_smk/state/app_state.dart';

void main() {
  runApp(const ESmkAmtApp());
}

/// Aplikasi E-SMK AMT Mobile (Wali Murid & Workspace Guru/BK).
class ESmkAmtApp extends StatefulWidget {
  const ESmkAmtApp({super.key, this.enableAutoChatStream = true});

  final bool enableAutoChatStream;

  @override
  State<ESmkAmtApp> createState() => _ESmkAmtAppState();
}

class _ESmkAmtAppState extends State<ESmkAmtApp> {
  late final AppState _appState;

  @override
  void initState() {
    super.initState();
    _appState = AppState(enableAutoStream: widget.enableAutoChatStream);
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'E-SMK AMT Mobile',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: AppShell(state: _appState),
    );
  }
}
