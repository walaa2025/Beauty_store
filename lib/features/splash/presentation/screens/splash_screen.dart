import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../features/auth/presentation/screens/login_screen.dart';
import '../../../../features/products/presentation/screens/product_list_screen.dart';
import '../../../../core/providers.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateAfterDelay();
  }

  void _navigateAfterDelay() async {
    // Wait for splash animation
    await Future.delayed(const Duration(seconds: 3));
    
    if (!mounted) return;

    // Wait for Firebase auth to initialize and get the first auth state
    final authRepository = ref.read(authRepositoryProvider);
    final user = await authRepository.authStateChanges.first;

    if (!mounted) return;
    
    Widget targetScreen = user != null ? const ProductListScreen() : const LoginScreen();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => targetScreen,
        transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 800),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo Container
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryRose.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(
                Icons.spa_rounded, // Beauty icon
                size: 60,
                color: Colors.white,
              ),
            )
            .animate()
            .scale(duration: 800.ms, curve: Curves.easeOutBack)
            .then(delay: 500.ms)
            .shimmer(duration: 1200.ms, color: Colors.white.withOpacity(0.5))
            .then(delay: 500.ms)
            .fadeOut(duration: 800.ms), // Fade out for transition

            const SizedBox(height: 24),

            // Text
            Text(
              'GLOW',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                color: AppTheme.primaryRose,
                letterSpacing: 5,
              ),
            ).animate().fadeIn(delay: 400.ms, duration: 600.ms).moveY(begin: 20, end: 0),
            
            Text(
              'BEAUTY BOUTIQUE',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                letterSpacing: 3,
                color: AppTheme.textGrey,
              ),
            ).animate().fadeIn(delay: 800.ms, duration: 600.ms),
          ],
        ),
      ),
    );
  }
}
