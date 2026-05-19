import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_mark.dart';
import 'app_shell.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..forward();

    Future.delayed(const Duration(milliseconds: 2600), () {
      if (!mounted) return;
      final isLoggedIn = context.read<AuthProvider>().isLoggedIn;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 700),
          pageBuilder: (_, animation, __) => FadeTransition(
            opacity: animation,
            child: isLoggedIn ? const AppShell() : const LoginScreen(),
          ),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final slide = Tween<double>(
            begin: -.22,
            end: .22,
          ).transform(Curves.easeInOut.transform(_controller.value));
          return Container(
            decoration: const BoxDecoration(gradient: AppColors.darkGradient),
            child: Stack(
              children: [
                Positioned(
                  left: MediaQuery.sizeOf(context).width * slide,
                  top: -120,
                  child: _Glow(size: 360, opacity: .32),
                ),
                Positioned(
                  right: -120 - MediaQuery.sizeOf(context).width * slide,
                  bottom: -90,
                  child: _Glow(size: 420, opacity: .22),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const BrandMark(light: true)
                          .animate()
                          .fadeIn(duration: 700.ms)
                          .scale(
                            begin: const Offset(.86, .86),
                            curve: Curves.easeOutBack,
                          ),
                      const SizedBox(height: 22),
                      Text(
                            'Fleet intelligence, refined.',
                            style: GoogleFonts.urbanist(
                              color: Colors.white.withValues(alpha: .68),
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              letterSpacing: .7,
                            ),
                          )
                          .animate()
                          .fadeIn(delay: 350.ms, duration: 600.ms)
                          .slideY(begin: .28, end: 0),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            AppColors.electricBlue.withValues(alpha: opacity),
            AppColors.blue.withValues(alpha: opacity * .38),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}
