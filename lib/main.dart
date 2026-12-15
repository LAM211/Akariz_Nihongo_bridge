import 'package:flutter/material.dart';
import 'core/app_state.dart';
import 'screens/home_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NihongoBridgeApp());
}

class NihongoBridgeApp extends StatefulWidget {
  const NihongoBridgeApp({super.key});

  @override
  State<NihongoBridgeApp> createState() => _NihongoBridgeAppState();
}

class _NihongoBridgeAppState extends State<NihongoBridgeApp> {
  final AppState _appState = AppState();

  @override
  void initState() {
    super.initState();
    _appState.initialize();
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  ThemeData _buildTheme(AppThemeStyle style) {
    final p = style.palette;
    final baseScheme = ColorScheme.fromSeed(
      seedColor: p.accent,
      brightness: p.isDark ? Brightness.dark : Brightness.light,
      surface: p.surface,
      primary: p.accent,
      onPrimary: Colors.white,
      onSurface: p.text,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: p.isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: p.bg,
      colorScheme: baseScheme,
      fontFamilyFallback: const [
        'Noto Sans Myanmar',
        'Noto Sans JP',
        'Roboto',
      ],
      appBarTheme: AppBarTheme(
        backgroundColor: p.bg,
        foregroundColor: p.text,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.surface,
        indicatorColor: p.surfaceAlt,
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: p.border),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _appState,
      builder: (context, _) {
        final palette = _appState.themeStyle.palette;
        return MaterialApp(
          title: 'Akariz Nihongo',
          debugShowCheckedModeBanner: false,
          theme: _buildTheme(_appState.themeStyle),
          home: _appState.isLoading
              ? Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(color: palette.accent),
                  ),
                )
              : HomeShell(appState: _appState),
        );
      },
    );
  }
}
