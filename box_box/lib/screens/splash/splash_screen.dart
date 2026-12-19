import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_theme.dart';
import '../../services/auth_service.dart';
import '../../services/notification_service.dart';
import '../auth/login_screen.dart';
import '../home/home_screen.dart';
import '../../services/ad_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Light animation controllers — one per light
  final List<AnimationController> _lightControllers = [];
  final List<Animation<double>> _lightAnimations = [];

  // Logo fade in
  late AnimationController _logoController;
  late Animation<double> _logoOpacity;
  late Animation<double> _logoScale;

  // Tagline fade in
  late AnimationController _taglineController;
  late Animation<double> _taglineOpacity;

  // Track light states
  final List<bool> _lightsOn = List.filled(5, false);
  bool _lightsOut = false;

  static const int _numLights = 5;
  static const Duration _lightOnDelay = Duration(milliseconds: 600);
  static const Duration _lightOnDuration = Duration(milliseconds: 300);
  static const Duration _lightsHoldDuration = Duration(milliseconds: 1200);
  static const Duration _navigateDelay = Duration(milliseconds: 1800);

  @override
  void initState() {
    super.initState();

    // System UI
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.backgroundPrimary,
    ));

    // Logo controller
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _logoOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack),
    );

    // Tagline controller
    _taglineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _taglineOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _taglineController, curve: Curves.easeOut),
    );

    // Light controllers
    for (int i = 0; i < _numLights; i++) {
      final ctrl = AnimationController(
        vsync: this,
        duration: _lightOnDuration,
      );
      final anim = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: ctrl, curve: Curves.easeOut),
      );
      _lightControllers.add(ctrl);
      _lightAnimations.add(anim);
    }

    // Pre-load the startup ad
    AdService.instance.loadInterstitialAd(
      onAdLoaded: () => debugPrint('Startup ad loaded'),
      onAdFailedToLoad: () => debugPrint('Startup ad failed to load'),
    );

    _startSequence();
  }

  Future<void> _startSequence() async {
    // Small initial delay
    await Future.delayed(const Duration(milliseconds: 400));

    // Logo appears first
    _logoController.forward();
    await Future.delayed(const Duration(milliseconds: 600));

    // Lights turn on one by one
    for (int i = 0; i < _numLights; i++) {
      await Future.delayed(_lightOnDelay);
      if (!mounted) return;
      setState(() => _lightsOn[i] = true);
      _lightControllers[i].forward();
    }

    // All lights on — hold briefly
    await Future.delayed(_lightsHoldDuration);
    if (!mounted) return;

    // LIGHTS OUT — all go off simultaneously
    setState(() => _lightsOut = true);
    for (final ctrl in _lightControllers) {
      ctrl.reverse();
    }

    // Tagline fades in after lights out
    await Future.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;
    _taglineController.forward();

    // Navigate to login or home based on auth state
    await Future.delayed(_navigateDelay);
    if (!mounted) return;
    
    _navigateAfterSplash();
  }

  Future<void> _navigateAfterSplash() async {
    Widget destination = const LoginScreen();
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      try {
        // Force reload user status from Firebase server
        await user.reload();
        final refreshedUser = FirebaseAuth.instance.currentUser;
        if (refreshedUser != null) {
          destination = const HomeScreen();
        } else {
          await AuthService.signOut();
        }
      } catch (e) {
        debugPrint('⚠️ User reload failed (account deleted/invalid): $e');
        await AuthService.signOut();
        destination = const LoginScreen();
      }
    }

    if (!mounted) return;

    // ── Consume any pending notification deep-link ──────────────────────────────
    // If the app was cold-started by a notification tap, NotificationService
    // stores the payload rather than navigating immediately (which the splash
    // would override). We read it here AFTER auth, then clear it so it's
    // consumed exactly once.
    final pendingData = NotificationService.pendingInitialRoute;
    if (pendingData != null && destination is HomeScreen) {
      NotificationService.pendingInitialRoute = null; // consume once
      debugPrint('📥 Splash consuming pending notification route: $pendingData');
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const HomeScreen(),
          transitionDuration: const Duration(milliseconds: 600),
          transitionsBuilder: (_, animation, __, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
      // Let HomeScreen mount fully, then navigate to the deep-link destination
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await Future.delayed(const Duration(milliseconds: 350));
        NotificationService.instance.handlePendingPayload(pendingData);
      });
      return;
    }
    // ─────────────────────────────────────────────────────────────────────────────

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => destination,
        transitionDuration: const Duration(milliseconds: 600),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _logoController.dispose();
    _taglineController.dispose();
    for (final ctrl in _lightControllers) {
      ctrl.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: Stack(
        children: [
          // Subtle radial glow in center
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _logoController,
              builder: (_, __) => Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 0.8,
                    colors: [
                      AppColors.f1Red
                          .withOpacity(0.08 * _logoOpacity.value),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Main content
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 2),

                // BOX BOX Logo
                AnimatedBuilder(
                  animation: _logoController,
                  builder: (_, __) => Transform.scale(
                    scale: _logoScale.value,
                    child: Opacity(
                      opacity: _logoOpacity.value,
                      child: _buildLogo(),
                    ),
                  ),
                ),

                const SizedBox(height: 60),

                // Start Lights
                _buildLights(),

                const SizedBox(height: 32),

                // Status text
                AnimatedBuilder(
                  animation: _logoController,
                  builder: (_, __) => Opacity(
                    opacity: _logoOpacity.value,
                    child: Text(
                      _lightsOut
                          ? ''
                          : 'PREPARING FOR LIGHTS OUT...',
                      style: AppTypography.labelMedium.copyWith(
                        letterSpacing: 3.0,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
                ),

                const Spacer(flex: 2),

                // Tagline
                AnimatedBuilder(
                  animation: _taglineController,
                  builder: (_, __) => Opacity(
                    opacity: _taglineOpacity.value,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Column(
                        children: [
                          Container(
                            width: 40,
                            height: 1,
                            color: AppColors.f1Red.withOpacity(0.6),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '"everything before and after lights out"',
                            textAlign: TextAlign.center,
                            style: AppTypography.tagline,
                          ),
                          const SizedBox(height: 16),
                          Container(
                            width: 40,
                            height: 1,
                            color: AppColors.f1Red.withOpacity(0.6),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 48),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return Image.asset(
      'assets/images/logo.png',
      width: 240, // Increased size for better logo visibility
      fit: BoxFit.contain,
    );
  }

  Widget _buildLights() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_numLights, (i) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: _buildLight(i),
        );
      }),
    );
  }

  Widget _buildLight(int index) {
    return AnimatedBuilder(
      animation: _lightAnimations[index],
      builder: (_, __) {
        final progress = _lightAnimations[index].value;
        final isOn = _lightsOn[index] && !_lightsOut;

        return Column(
          children: [
            // Glow ring
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isOn
                    ? AppColors.f1Red.withOpacity(0.15 * progress)
                    : Colors.transparent,
                border: Border.all(
                  color: isOn
                      ? AppColors.f1Red.withOpacity(progress)
                      : AppColors.border,
                  width: 2,
                ),
              ),
              child: Center(
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isOn
                        ? AppColors.f1Red
                            .withOpacity(0.6 + 0.4 * progress)
                        : const Color(0xFF2A0000),
                    boxShadow: isOn
                        ? [
                            BoxShadow(
                              color: AppColors.f1Red
                                  .withOpacity(0.8 * progress),
                              blurRadius: 16 * progress,
                              spreadRadius: 4 * progress,
                            ),
                          ]
                        : null,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            // Light number
            Text(
              '${index + 1}',
              style: AppTypography.labelSmall.copyWith(
                color: isOn ? AppColors.f1Red : AppColors.textTertiary,
              ),
            ),
          ],
        );
      },
    );
  }
}
