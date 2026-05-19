import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';

import 'providers/auth_provider.dart';
import 'providers/fleet_provider.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const FleetFuelApp());
}

class FleetFuelApp extends StatelessWidget {
  const FleetFuelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => FleetProvider()),
      ],
      child: Consumer2<AuthProvider, FleetProvider>(
        builder: (context, auth, fleet, _) {
          return MaterialApp(
            title: 'Zleet',
            debugShowCheckedModeBanner: false,
            themeMode: fleet.themeMode,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            builder: (context, child) => ResponsiveBreakpoints.builder(
              child: child!,
              breakpoints: const [
                Breakpoint(start: 0, end: 599, name: MOBILE),
                Breakpoint(start: 600, end: 1023, name: TABLET),
                Breakpoint(start: 1024, end: double.infinity, name: DESKTOP),
              ],
            ),
            home: auth.isLoading
                ? const _LoadingScreen()
                : const SplashScreen(),
          );
        },
      ),
    );
  }
}

/// Minimal loading screen shown while SharedPreferences loads the auth state.
class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
