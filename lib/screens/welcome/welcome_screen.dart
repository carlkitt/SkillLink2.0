import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';

import '../../constants.dart';
import '../../widgets/common/ui_effects.dart';
import '../splash/splash_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _signInPressed = false;
  bool _signUpPressed = false;

  // Small floating badges representing the kinds of local skills people
  // post on SkillLink — purely decorative, positioned around the card.
  static const List<_ProfessionBadge> _badges = [
    _ProfessionBadge(
      icon: TablerIcons.bolt,
      color: Color(0xFFF6C453),
      align: Alignment(-0.92, -0.72),
    ),
    _ProfessionBadge(
      icon: TablerIcons.tool,
      color: Color(0xFF60D9C6),
      align: Alignment(0.9, -0.62),
    ),
    _ProfessionBadge(
      icon: TablerIcons.book,
      color: Color(0xFF8B5CF6),
      align: Alignment(-0.88, 0.1),
    ),
    _ProfessionBadge(
      icon: TablerIcons.car,
      color: Color(0xFFF07A6E),
      align: Alignment(0.92, 0.05),
    ),
    _ProfessionBadge(
      icon: TablerIcons.hammer,
      color: Color(0xFF6FA8F5),
      align: Alignment(-0.78, 0.82),
    ),
    _ProfessionBadge(
      icon: TablerIcons.scissors,
      color: Color(0xFFE18AE1),
      align: Alignment(0.82, 0.78),
    ),
    _ProfessionBadge(
      icon: TablerIcons.camera,
      color: Color(0xFF9BE15D),
      align: Alignment(0.0, -0.9),
    ),
    _ProfessionBadge(
      icon: TablerIcons.soup,
      color: Color(0xFFF6A15D),
      align: Alignment(0.0, 0.94),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _AnimatedGlowBackground(),
          LayoutBuilder(
            builder: (context, constraints) {
              final showBadges =
                  constraints.maxWidth > 640 && constraints.maxHeight > 520;
              if (!showBadges) return const SizedBox.shrink();
              return Stack(
                children: [
                  for (var i = 0; i < _badges.length; i++)
                    Align(
                      alignment: _badges[i].align,
                      child: _FloatingBadge(
                        icon: _badges[i].icon,
                        color: _badges[i].color,
                        phaseMs: i * 340,
                      ),
                    ),
                ],
              );
            },
          ),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FadeSlideIn(
                        index: 0,
                        child: Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                AppColors.accentPrimary,
                                Color(0xFF6D3FD1),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.accentPrimary.withValues(
                                  alpha: 0.35,
                                ),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: const Icon(
                            TablerIcons.sparkles,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      FadeSlideIn(
                        index: 1,
                        child: const Text(
                          'Welcome to SkillLink',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FadeSlideIn(
                        index: 2,
                        child: const Text(
                          'Connect with skilled people and grow your opportunities.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 16,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 36),
                      FadeSlideIn(
                        index: 3,
                        child: SizedBox(
                          width: double.infinity,
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: GestureDetector(
                              onTapDown: (_) =>
                                  setState(() => _signInPressed = true),
                              onTapUp: (_) =>
                                  setState(() => _signInPressed = false),
                              onTapCancel: () =>
                                  setState(() => _signInPressed = false),
                              child: AnimatedScale(
                                scale: _signInPressed ? 0.97 : 1.0,
                                duration: const Duration(milliseconds: 120),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    gradient: const LinearGradient(
                                      colors: [
                                        AppColors.accentPrimary,
                                        Color(0xFF6D3FD1),
                                      ],
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.accentPrimary
                                            .withValues(alpha: 0.3),
                                        blurRadius: 18,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(14),
                                      onTap: () => _goTo(context, '/login'),
                                      child: const Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 16,
                                        ),
                                        child: Center(
                                          child: Text(
                                            'Sign in',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FadeSlideIn(
                        index: 4,
                        child: SizedBox(
                          width: double.infinity,
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: GestureDetector(
                              onTapDown: (_) =>
                                  setState(() => _signUpPressed = true),
                              onTapUp: (_) =>
                                  setState(() => _signUpPressed = false),
                              onTapCancel: () =>
                                  setState(() => _signUpPressed = false),
                              child: AnimatedScale(
                                scale: _signUpPressed ? 0.97 : 1.0,
                                duration: const Duration(milliseconds: 120),
                                child: OutlinedButton(
                                  onPressed: () => _goTo(context, '/signup'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.textPrimary,
                                    side: const BorderSide(
                                      color: AppColors.border,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: const Text(
                                    'Create account',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _goTo(BuildContext context, String route) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => SplashScreen(nextRoute: route)),
    );
  }
}

class _ProfessionBadge {
  final IconData icon;
  final Color color;
  final Alignment align;

  const _ProfessionBadge({
    required this.icon,
    required this.color,
    required this.align,
  });
}

/// A small circular icon badge that drifts up and down with a gentle 3D
/// tilt, giving the impression of local-profession icons floating in
/// space around the sign-in card.
class _FloatingBadge extends StatefulWidget {
  final IconData icon;
  final Color color;
  final int phaseMs;

  const _FloatingBadge({
    required this.icon,
    required this.color,
    this.phaseMs = 0,
  });

  @override
  State<_FloatingBadge> createState() => _FloatingBadgeState();
}

class _FloatingBadgeState extends State<_FloatingBadge>
    with SingleTickerProviderStateMixin {
  static const _cycle = Duration(milliseconds: 4200);
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _cycle)..repeat();
    // Stagger each badge's cycle so they don't all bob in lockstep.
    _controller.forward(
      from: (widget.phaseMs % _cycle.inMilliseconds) / _cycle.inMilliseconds,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value * 2 * math.pi;
        final dy = math.sin(t) * 10;
        final rotY = math.sin(t) * 0.35;
        final rotZ = math.cos(t) * 0.06;
        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0015)
              ..rotateY(rotY)
              ..rotateZ(rotZ),
            child: child,
          ),
        );
      },
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [
              widget.color.withValues(alpha: 0.9),
              widget.color.withValues(alpha: 0.55),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: 0.35),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Icon(widget.icon, color: Colors.white, size: 24),
      ),
    );
  }
}

/// Two soft, slowly-drifting purple/blue glows behind the content — adds
/// depth without competing with the foreground for attention.
class _AnimatedGlowBackground extends StatefulWidget {
  const _AnimatedGlowBackground();

  @override
  State<_AnimatedGlowBackground> createState() =>
      _AnimatedGlowBackgroundState();
}

class _AnimatedGlowBackgroundState extends State<_AnimatedGlowBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value * 2 * math.pi;
        return Stack(
          children: [
            Positioned(
              top: -80 + math.sin(t) * 20,
              left: -60 + math.cos(t) * 20,
              child: _glow(const Color(0xFF8B5CF6), 260),
            ),
            Positioned(
              bottom: -100 + math.cos(t) * 24,
              right: -80 + math.sin(t) * 24,
              child: _glow(const Color(0xFF3E6FE0), 300),
            ),
          ],
        );
      },
    );
  }

  Widget _glow(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withValues(alpha: 0.28), color.withValues(alpha: 0.0)],
        ),
      ),
    );
  }
}
