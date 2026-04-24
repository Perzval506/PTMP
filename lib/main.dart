import 'package:flutter/material.dart';
import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';
import 'services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await supabaseService.initialize(
    supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
    supabaseAnonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
  );
  runApp(const PTMPTrackerApp());
}

class PTMPTrackerApp extends StatelessWidget {
  const PTMPTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: supabaseService,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'PTMP Tracker',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0F766E),
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor: const Color(0xFFF4F7F8),
            useMaterial3: true,
          ),
          home: _resolveHome(),
        );
      },
    );
  }

  Widget _resolveHome() {
    if (supabaseService.isInitializing) {
      return const _LoadingScreen();
    }

    if (!supabaseService.isSupabaseReady) {
      return const LoginScreen();
    }

    if (!supabaseService.hasActiveSession) {
      return const LoginScreen();
    }

    return const DashboardScreen();
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
