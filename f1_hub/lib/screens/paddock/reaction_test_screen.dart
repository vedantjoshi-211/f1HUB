// =============================================================================
// F1 HUB — F1 Start Gantry Reaction Time Test Screen
// =============================================================================
// A mini-game that tests users' visual reaction speeds to F1 start lights.
// =============================================================================

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/banner_ad_widget.dart';

enum GameState {
  idle,
  sequence,
  waiting,
  go,
  finished,
  falseStart,
}

class ReactionTestScreen extends StatefulWidget {
  const ReactionTestScreen({super.key});

  @override
  State<ReactionTestScreen> createState() => _ReactionTestScreenState();
}

class _ReactionTestScreenState extends State<ReactionTestScreen> {
  GameState _gameState = GameState.idle;
  int _activeLights = 0;
  
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _sequenceTimer;
  Timer? _randomDelayTimer;
  
  int _reactionTime = 0;
  String _ratingText = '';
  Color _ratingColor = Colors.white;

  @override
  void dispose() {
    _sequenceTimer?.cancel();
    _randomDelayTimer?.cancel();
    super.dispose();
  }

  void _startSequence() {
    HapticFeedback.mediumImpact();
    setState(() {
      _gameState = GameState.sequence;
      _activeLights = 0;
      _reactionTime = 0;
    });

    // Illuminate lights one by one (every 1 second)
    _sequenceTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _activeLights++;
      });
      HapticFeedback.lightImpact();

      if (_activeLights == 5) {
        timer.cancel();
        _startWaitingPeriod();
      }
    });
  }

  void _startWaitingPeriod() {
    setState(() {
      _gameState = GameState.waiting;
    });

    // Random delay between 1.5 and 4.5 seconds before lights go out
    final randomDelayMs = 1500 + math.Random().nextInt(3000);
    _randomDelayTimer = Timer(Duration(milliseconds: randomDelayMs), () {
      if (!mounted) return;
      _triggerGo();
    });
  }

  void _triggerGo() {
    setState(() {
      _gameState = GameState.go;
      _activeLights = 0; // Turn off all lights
    });
    _stopwatch.reset();
    _stopwatch.start();
    HapticFeedback.vibrate();
  }

  void _handleTap() {
    if (_gameState == GameState.idle || _gameState == GameState.finished || _gameState == GameState.falseStart) {
      // Start a new game
      _startSequence();
    } else if (_gameState == GameState.sequence || _gameState == GameState.waiting) {
      // Tap too early -> Jump Start / False Start
      _sequenceTimer?.cancel();
      _randomDelayTimer?.cancel();
      HapticFeedback.heavyImpact();
      setState(() {
        _gameState = GameState.falseStart;
        _ratingText = 'JUMP START! 🛑\nTAP SCREEN TO RETRY.';
        _ratingColor = AppColors.f1Red;
      });
    } else if (_gameState == GameState.go) {
      // Stopped timer
      _stopwatch.stop();
      HapticFeedback.mediumImpact();
      final reaction = _stopwatch.elapsedMilliseconds;
      
      setState(() {
        _gameState = GameState.finished;
        _reactionTime = reaction;
        _evaluateReaction(reaction);
      });
    }
  }

  void _evaluateReaction(int ms) {
    if (ms < 100) {
      // Technically physically impossible visual reaction, count as jump start
      _gameState = GameState.falseStart;
      _ratingText = 'ANTICIPATED START! 🛑\nTOO FAST TO BE REAL. RETRY.';
      _ratingColor = AppColors.f1Red;
    } else if (ms <= 170) {
      _ratingText = 'F1 DRIVER TIER! 🏎️💨\nLightspeed reactions!';
      _ratingColor = AppColors.tealAccent;
    } else if (ms <= 250) {
      _ratingText = 'SUPERB Pace! 🏆\nExcellent reaction time.';
      _ratingColor = AppColors.racingGold;
    } else if (ms <= 350) {
      _ratingText = 'DECENT FAN! 🏁\nAverage reaction speed.';
      _ratingColor = Colors.white;
    } else {
      _ratingText = 'SAFETY CAR PACE! 🐢\nWake up, driver!';
      _ratingColor = AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundPrimary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'REACTION TIME TEST',
          style: GoogleFonts.titilliumWeb(
            fontWeight: FontWeight.w800,
            fontSize: 18,
            letterSpacing: 1.5,
            color: AppColors.textPrimary,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.divider),
        ),
      ),
      body: GestureDetector(
        onTap: _handleTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 16),
              // Subtitle
              Text(
                'TAP ANYWHERE ON SCREEN TO INTERACT',
                style: GoogleFonts.titilliumWeb(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textSecondary,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 48),

              // F1 START LIGHTS GANTRY WIDGET
              _buildLightsGantry(),

              const Spacer(),

              // Game Status & Speed Display area
              _buildFeedbackArea(),

              const Spacer(),

              // Action instructions
              _buildInstructions(),
              const SizedBox(height: 16),
              // Banner Ad at the bottom
              const Center(child: BannerAdWidget()),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLightsGantry() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF141414),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderHighlight, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(5, (index) {
          final isLit = index < _activeLights;
          return Column(
            children: [
              // Individual gantry column support
              Container(
                width: 4,
                height: 12,
                color: Colors.grey[800],
              ),
              // Gantry light box
              Container(
                width: 44,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.grey[900]!, width: 2),
                ),
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Top Red light
                    _buildLightCircle(isLit),
                    // Bottom Red light
                    _buildLightCircle(isLit),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildLightCircle(bool isLit) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isLit ? AppColors.f1Red : const Color(0xFF1C1C1C),
        border: Border.all(
          color: isLit ? AppColors.f1RedLight : Colors.black,
          width: 1.5,
        ),
        boxShadow: isLit
            ? [
                BoxShadow(
                  color: AppColors.f1Red.withValues(alpha: 0.8),
                  blurRadius: 12,
                  spreadRadius: 4,
                ),
              ]
            : [],
      ),
    );
  }

  Widget _buildFeedbackArea() {
    switch (_gameState) {
      case GameState.idle:
        return Column(
          children: [
            Text(
              'READY TO RACE?',
              style: GoogleFonts.titilliumWeb(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 16),
            _buildStatefulButton(),
            const SizedBox(height: 16),
            Text(
              'Tap the button (or screen) to start sequence.',
              style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        );
      case GameState.sequence:
      case GameState.waiting:
        return Column(
          children: [
            Text(
              'WAIT FOR LIGHTS OUT...',
              style: GoogleFonts.titilliumWeb(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            _buildStatefulButton(),
            const SizedBox(height: 16),
            Text(
              'Do not tap early! Jump starts will be penalized.',
              style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
          ],
        );
      case GameState.go:
        return Column(
          children: [
            Text(
              'TAP NOW!!!',
              style: GoogleFonts.titilliumWeb(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: AppColors.greenFlag,
                letterSpacing: 2.0,
              ),
            ),
            const SizedBox(height: 16),
            _buildStatefulButton(),
            const SizedBox(height: 16),
            Text(
              'EXTINGUISHED! REACT IMMEDIATELY!',
              style: AppTypography.labelSmall.copyWith(color: AppColors.greenFlag),
            ),
          ],
        );
      case GameState.finished:
        return Column(
          children: [
            // Reaction speed millisecond value
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '$_reactionTime',
                  style: GoogleFonts.titilliumWeb(
                    fontSize: 64,
                    fontWeight: FontWeight.w900,
                    color: _ratingColor,
                    height: 1.0,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'ms',
                  style: GoogleFonts.titilliumWeb(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _ratingText,
              style: GoogleFonts.titilliumWeb(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: _ratingColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            _buildStatefulButton(),
          ],
        );
      case GameState.falseStart:
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                _ratingText,
                style: GoogleFonts.titilliumWeb(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: _ratingColor,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            _buildStatefulButton(),
          ],
        );
    }
  }

  Widget _buildStatefulButton() {
    Color btnColor;
    String btnText;
    List<BoxShadow> shadows = [];

    switch (_gameState) {
      case GameState.idle:
        btnColor = AppColors.f1Red;
        btnText = 'START';
        shadows = [
          BoxShadow(
            color: AppColors.f1Red.withValues(alpha: 0.4),
            blurRadius: 16,
            spreadRadius: 2,
          )
        ];
        break;
      case GameState.sequence:
      case GameState.waiting:
        btnColor = const Color(0xFF2C2C2C);
        btnText = 'HOLD...';
        break;
      case GameState.go:
        btnColor = AppColors.greenFlag;
        btnText = 'REACT!';
        shadows = [
          BoxShadow(
            color: AppColors.greenFlag.withValues(alpha: 0.6),
            blurRadius: 24,
            spreadRadius: 6,
          )
        ];
        break;
      case GameState.finished:
        btnColor = AppColors.racingGold;
        btnText = 'RESET';
        shadows = [
          BoxShadow(
            color: AppColors.racingGold.withValues(alpha: 0.4),
            blurRadius: 16,
            spreadRadius: 2,
          )
        ];
        break;
      case GameState.falseStart:
        btnColor = AppColors.f1Red;
        btnText = 'RETRY';
        shadows = [
          BoxShadow(
            color: AppColors.f1Red.withValues(alpha: 0.4),
            blurRadius: 16,
            spreadRadius: 2,
          )
        ];
        break;
    }

    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: btnColor,
        boxShadow: shadows,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 3,
          ),
        ),
      alignment: Alignment.center,
      child: Text(
        btnText,
        style: GoogleFonts.titilliumWeb(
          fontSize: 16,
          fontWeight: FontWeight.w900,
          color: btnColor == AppColors.greenFlag ? Colors.black : Colors.white,
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _buildInstructions() {
    String text = '';
    IconData icon = Icons.info_outline;

    switch (_gameState) {
      case GameState.idle:
        text = 'Tap anywhere to start the sequence.';
        icon = Icons.play_arrow;
        break;
      case GameState.sequence:
      case GameState.waiting:
        text = 'Focus on the gantry... Wait for lights out.';
        icon = Icons.visibility;
        break;
      case GameState.go:
        text = 'TAP THE SCREEN AS FAST AS POSSIBLE!';
        icon = Icons.touch_app;
        break;
      case GameState.finished:
      case GameState.falseStart:
        text = 'Tap anywhere on screen to restart.';
        icon = Icons.refresh;
        break;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 16, color: AppColors.textTertiary),
        const SizedBox(width: 8),
        Text(
          text.toUpperCase(),
          style: AppTypography.labelSmall.copyWith(letterSpacing: 1.0),
        ),
      ],
    );
  }
}
