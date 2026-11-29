import 'package:flutter/material.dart';
import 'core/state/dormio_app_state.dart';
import 'core/theme/dormio_theme.dart';
import 'screens/auth/splash_loading_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DormioApp());
}

class DormioApp extends StatefulWidget {
  const DormioApp({super.key});

  @override
  State<DormioApp> createState() => _DormioAppState();
}

class _DormioAppState extends State<DormioApp> {
  final DormioAppState _appState = DormioAppState();

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DormioStateScope(
      state: _appState,
      child: MaterialApp(
        title: 'DormIO',
        debugShowCheckedModeBanner: false,
        theme: DormioTheme.lightTheme,
        home: const SplashLoadingScreen(),
      ),
    );
  }
}