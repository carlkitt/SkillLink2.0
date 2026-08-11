import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.nextRoute});

  final String? nextRoute;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  Timer? _navigationTimer;

  late Animation<double> _badgeAnim;
  late Animation<double> _logoAnim;
  late Animation<double> _wordmarkAnim;
  late Animation<double> _taglineAnim;
  late Animation<double> _tagsAnim;
  late Animation<double> _loaderAnim;
  late Animation<double> _loadBarAnim;

  late Animation<double> _ringAnim;
  late Animation<double> _ringRevAnim;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _navigateAfterDelay();
  }

  void _setupAnimations() {
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2800),
      vsync: this,
    );

    Animation<double> _curved(
      double start,
      double end, {
      Curve curve = Curves.easeOut,
    }) {
      return Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(start, end, curve: curve),
        ),
      );
    }

    _badgeAnim = _curved(0.00, 0.25);
    _logoAnim = _curved(0.08, 0.35);
    _wordmarkAnim = _curved(0.18, 0.42);
    _taglineAnim = _curved(0.24, 0.48);
    _tagsAnim = _curved(0.30, 0.55);
    _loaderAnim = _curved(0.40, 0.65);
    _loadBarAnim = _curved(0.50, 1.00, curve: Curves.easeInOut);

    _ringAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 1, curve: Curves.linear),
      ),
    );
    _ringRevAnim = Tween<double>(begin: 0, end: -1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 1, curve: Curves.linear),
      ),
    );

    _controller.forward();
  }

  void _navigateAfterDelay() {
    _navigationTimer = Timer(const Duration(milliseconds: 3200), () {
      if (!mounted) return;
      final targetRoute = widget.nextRoute ?? '/welcome';
      Navigator.of(context).pushReplacementNamed(targetRoute);
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Widget _fadeSlide({
    required Animation<double> anim,
    double dy = 14,
    required Widget child,
  }) {
    return AnimatedBuilder(
      animation: anim,
      builder: (_, __) => Transform.translate(
        offset: Offset(0, dy * (1 - anim.value)),
        child: Opacity(opacity: anim.value.clamp(0, 1), child: child),
      ),
    );
  }

  Widget _buildBackground() {
    return Positioned.fill(
      child: Stack(
        children: [
          Container(color: const Color(0xFF080810)),
          Positioned(
            top: -60,
            left: 0,
            right: 0,
            height: 420,
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.4),
                  radius: 1.1,
                  colors: [
                    Color(0x387C3AED),
                    Color(0x157C3AED),
                    Colors.transparent,
                  ],
                  stops: [0, 0.45, 1],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -60,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF4F6BEF).withOpacity(0.12),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(child: CustomPaint(painter: _DotGridPainter())),
          Positioned.fill(child: CustomPaint(painter: _HairlinePainter())),
        ],
      ),
    );
  }

  Widget _buildBadge() {
    return _fadeSlide(
      anim: _badgeAnim,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF7C3AED).withOpacity(0.10),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: const Color(0xFF7C3AED).withOpacity(0.22)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PulsingDot(color: const Color(0xFF7C3AED)),
            const SizedBox(width: 7),
            const Text(
              'FREELANCE MARKETPLACE',
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: Color(0xFFA78BFA),
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return _fadeSlide(
      anim: _logoAnim,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          return SizedBox(
            width: 130,
            height: 130,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Transform.rotate(
                  angle: _ringRevAnim.value * 2 * math.pi,
                  child: Container(
                    width: 126,
                    height: 126,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF4F6BEF).withOpacity(0.12),
                        width: 1,
                      ),
                    ),
                  ),
                ),
                Transform.rotate(
                  angle: _ringAnim.value * 2 * math.pi,
                  child: CustomPaint(
                    size: const Size(104, 104),
                    painter: _DashedCirclePainter(
                      color: const Color(0xFF7C3AED).withOpacity(0.28),
                      dashCount: 18,
                    ),
                  ),
                ),
                Transform.rotate(
                  angle: _ringAnim.value * 2 * math.pi,
                  child: SizedBox(
                    width: 104,
                    height: 104,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF7C3AED),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF7C3AED).withOpacity(0.9),
                              blurRadius: 12,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF7C3AED), Color(0xFF4F6BEF)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF7C3AED).withOpacity(0.40),
                        blurRadius: 36,
                        spreadRadius: 6,
                      ),
                      BoxShadow(
                        color: const Color(0xFF7C3AED).withOpacity(0.18),
                        blurRadius: 80,
                        spreadRadius: 20,
                      ),
                    ],
                    border: Border.all(
                      color: const Color(0xFF7C3AED).withOpacity(0.35),
                      width: 1,
                    ),
                  ),
                  child: const Center(child: _SkillLinkMark()),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildWordmark() {
    return _fadeSlide(
      anim: _wordmarkAnim,
      child: RichText(
        text: const TextSpan(
          children: [
            TextSpan(
              text: 'Skill',
              style: TextStyle(
                fontFamily: 'Syne',
                fontSize: 40,
                fontWeight: FontWeight.w800,
                color: Color(0xFFF5F5F7),
                letterSpacing: -2,
                height: 1,
              ),
            ),
            TextSpan(
              text: 'Link',
              style: TextStyle(
                fontFamily: 'Syne',
                fontSize: 40,
                fontWeight: FontWeight.w800,
                color: Color(0xFF7C3AED),
                letterSpacing: -2,
                height: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTagline() {
    return _fadeSlide(
      anim: _taglineAnim,
      child: const Text(
        'Connect · Work · Grow',
        style: TextStyle(
          fontFamily: 'DM Sans',
          fontSize: 12,
          fontWeight: FontWeight.w300,
          color: Color(0x55FFFFFF),
          letterSpacing: 2.5,
        ),
      ),
    );
  }

  Widget _buildSkillTags() {
    const tags = [
      _TagData('Electrician', Color(0xFF7C3AED), Color(0xFF7C3AED)),
      _TagData('Plumber', Color(0xFF14B8A6), Color(0xFF14B8A6)),
      _TagData('Carpenter', Color(0xFFF59E0B), Color(0xFFF59E0B)),
      _TagData('Web Dev', Color(0xFF4F6BEF), Color(0xFF4F6BEF)),
      _TagData('Welder', Color(0xFF14B8A6), Color(0xFF14B8A6)),
    ];

    return _fadeSlide(
      anim: _tagsAnim,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: tags.map((t) => _buildTag(t)).toList(),
      ),
    );
  }

  Widget _buildTag(_TagData t) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
      decoration: BoxDecoration(
        color: t.color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: t.color.withOpacity(0.22)),
      ),
      child: Text(
        t.label,
        style: TextStyle(
          fontFamily: 'DM Sans',
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: t.textColor.withOpacity(0.85),
        ),
      ),
    );
  }

  Widget _buildLoader() {
    return _fadeSlide(
      anim: _loaderAnim,
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _loadBarAnim,
            builder: (_, __) {
              return SizedBox(
                width: 160,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: Container(
                    height: 2,
                    color: Colors.white.withOpacity(0.06),
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: _loadBarAnim.value,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(99),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF7C3AED), Color(0xFF4F6BEF)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF7C3AED).withOpacity(0.7),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          const Text(
            'LOADING',
            style: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: 10,
              fontWeight: FontWeight.w400,
              color: Color(0x33FFFFFF),
              letterSpacing: 2.5,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080810),
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildBadge(),
                    const SizedBox(height: 32),
                    _buildLogo(),
                    const SizedBox(height: 24),
                    _buildWordmark(),
                    const SizedBox(height: 10),
                    _buildTagline(),
                    const SizedBox(height: 36),
                    _buildSkillTags(),
                    const SizedBox(height: 56),
                    _buildLoader(),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 24,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _loaderAnim,
              builder: (_, __) => Opacity(
                opacity: _loaderAnim.value,
                child: const Text(
                  'v1.0.5',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: 10,
                    color: Color(0x22FFFFFF),
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SkillLinkMark extends StatelessWidget {
  const _SkillLinkMark();

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/images/skilllink_logo.svg',
      width: 48,
      height: 48,
      fit: BoxFit.contain,
    );
  }
}

class _PulsingDot extends StatefulWidget {
  final Color color;
  const _PulsingDot({required this.color});

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Opacity(
        opacity: 0.35 + 0.65 * _c.value,
        child: Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color,
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(0.7 * _c.value),
                blurRadius: 8,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.04)
      ..style = PaintingStyle.fill;

    const spacing = 26.0;
    for (double y = 0; y < size.height; y += spacing) {
      for (double x = 0; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 1.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DotGridPainter _) => false;
}

class _HairlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.025)
      ..strokeWidth = 0.5;

    canvas.drawLine(
      Offset(0, size.height * 0.25),
      Offset(size.width, size.height * 0.25),
      paint,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.75),
      Offset(size.width, size.height * 0.75),
      paint,
    );

    paint.color = Colors.white.withOpacity(0.018);
    canvas.drawLine(
      Offset(size.width * 0.22, 0),
      Offset(size.width * 0.22, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.78, 0),
      Offset(size.width * 0.78, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(_HairlinePainter _) => false;
}

class _DashedCirclePainter extends CustomPainter {
  final Color color;
  final int dashCount;

  _DashedCirclePainter({required this.color, required this.dashCount});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const gapFraction = 0.4;

    final totalAngle = 2 * math.pi;
    final segmentAngle = totalAngle / dashCount;
    final dashAngle = segmentAngle * (1 - gapFraction);

    for (int i = 0; i < dashCount; i++) {
      final startAngle = i * segmentAngle - math.pi / 2;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        dashAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter old) =>
      old.color != color || old.dashCount != dashCount;
}

class _TagData {
  final String label;
  final Color color;
  final Color textColor;
  const _TagData(this.label, this.color, this.textColor);
}
