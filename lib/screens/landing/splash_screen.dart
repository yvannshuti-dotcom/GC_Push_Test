import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gc_employee_app/theme/app_colors.dart';

class SplashScreen extends StatefulWidget {
  final bool isDark;
  final VoidCallback onFinish;
  const SplashScreen({
    super.key,
    required this.isDark,
    required this.onFinish,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // ── animation controllers ────────────────────────────────────────────────
  late final AnimationController _bloom;
  late final AnimationController _halo;
  late final AnimationController _core;
  late final AnimationController _innerOrbit;
  late final AnimationController _outerOrbit;
  late final AnimationController _dots;
  late final AnimationController _breathing;
  late final AnimationController _logo;
  late final AnimationController _tag;
  late final AnimationController _title;
  late final AnimationController _desc;
  late final AnimationController _cta;

  @override
  void initState() {
    super.initState();
    _bloom = _ac(2200);
    _halo = _ac(1600);
    _core = _ac(1200);
    _innerOrbit = _ac(1600);
    _outerOrbit = _ac(2000);
    _dots = _ac(500);
    _breathing = _ac(4000);
    _logo = _ac(1000);
    _tag = _ac(600);
    _title = _ac(700);
    _desc = _ac(600);
    _cta = _ac(500);
    _startAnims();
  }

  AnimationController _ac(int ms) =>
      AnimationController(vsync: this, duration: Duration(milliseconds: ms));

  Future<void> _startAnims() async {
    _bloom.forward();
    await _delay(200);
    _halo.forward();
    await _delay(100);
    _innerOrbit.forward();
    await _delay(200);
    _core.forward();
    _outerOrbit.forward();
    _logo.forward();
    _tag.forward();
    await _delay(100);
    _title.forward();
    await _delay(250);
    _desc.forward();
    await _delay(250);
    if (mounted) _breathing.repeat();
    await _delay(200);
    _dots.forward();
    await _delay(50);
    _cta.forward();
  }

  Future<void> _delay(int ms) =>
      Future.delayed(Duration(milliseconds: ms));

  @override
  void dispose() {
    for (final c in [
      _bloom, _halo, _core, _innerOrbit, _outerOrbit, _dots,
      _breathing, _logo, _tag, _title, _desc, _cta,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // ── helpers ──────────────────────────────────────────────────────────────
  bool get _d => widget.isDark;

  Color get _logoColor =>
      _d ? Colors.white.withValues(alpha: 0.88) : const Color(0xFF264567).withValues(alpha: 0.85);

  // ─────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onFinish,
      child: Container(
        // Background gradient
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: _d
                ? const [Color(0xFF0D1A2A), Color(0xFF162A42), Color(0xFF0A1018)]
                : const [Color(0xFFF6F3EE), Color(0xFFF0EDE6), Color(0xFFEAE5DC)],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Atmospheric blurs
            _buildBlurs(context),
            // Vignette
            _buildVignette(),
            // Main content — exact React layout:
            // flex-1 flex flex-col justify-between px-8 pt-16 pb-12
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(32, 64, 32, 48),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Logo hero — flex-1 items-center justify-center, -mt-8
                    Expanded(child: _buildLogoHero()),
                    // Bottom text block — left-aligned
                    _buildTextStack(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── background elements ──────────────────────────────────────────────────
  Widget _buildBlurs(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;
    return Stack(
      children: [
        _blurCircle(
          left: w * 0.1, top: h * 0.05,
          size: 300,
          color: (_d ? AppColors.sand400 : AppColors.sand300)
              .withValues(alpha: _d ? 0.04 : 0.15),
          sigma: 100,
        ),
        _blurCircle(
          right: -w * 0.05, top: h * 0.15,
          size: 250,
          color: (_d ? AppColors.navy300 : AppColors.navy200)
              .withValues(alpha: _d ? 0.06 : 0.1),
          sigma: 90,
        ),
        _blurCircle(
          left: w * 0.4, top: h * 0.30,
          size: 200,
          color: (_d ? AppColors.sage400 : AppColors.sage200)
              .withValues(alpha: _d ? 0.04 : 0.12),
          sigma: 80,
        ),
      ],
    );
  }

  Widget _blurCircle({
    double? left, double? right, double? top,
    required double size, required Color color, required double sigma,
  }) {
    return Positioned(
      left: left, right: right, top: top,
      child: Container(
        width: size, height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: const SizedBox.shrink(),
        ),
      ),
    );
  }

  Widget _buildVignette() {
    return Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.0,
            colors: _d
                ? [
                    Colors.transparent,
                    const Color(0xFF050A10).withValues(alpha: 0.7),
                  ]
                : [
                    Colors.transparent,
                    const Color(0xFFDCD7CD).withValues(alpha: 0.4),
                  ],
            stops: _d ? const [0.3, 1.0] : const [0.4, 1.0],
          ),
        ),
      ),
    );
  }

  // ── logo hero (centered in flex-1) ───────────────────────────────────────
  Widget _buildLogoHero() {
    return Center(
      child: Transform.translate(
        // React: -mt-8 on the hero container
        offset: const Offset(0, -32),
        child: SizedBox(
          width: 320, height: 320,
          child: Stack(
            alignment: Alignment.center,
            children: [
              _animScale(_bloom, 0.4, _warmBloom()),
              _animScale(_halo, 0.3, _coolHalo()),
              _animScale(_core, 0.5, _coreGlow()),
              _animOrbit(_innerOrbit, -30, 0.12, 0.7, _orbitRing(200, _d ? 0.04 : 0.08)),
              _animOrbit(_outerOrbit, 20, 0.06, 0.5, _orbitRing(280, _d ? 0.025 : 0.05)),
              _buildOrbitalDots(),
              _buildBreathingPulse(),
              _buildLogo(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _warmBloom() => Container(
    width: 320, height: 320,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        colors: _d
            ? [
                const Color(0xFFC49A4C).withValues(alpha: 0.06),
                const Color(0xFFC49A4C).withValues(alpha: 0.02),
                Colors.transparent,
              ]
            : [
                const Color(0xFFC49A4C).withValues(alpha: 0.12),
                const Color(0xFFC49A4C).withValues(alpha: 0.04),
                Colors.transparent,
              ],
        stops: const [0.0, 0.4, 0.7],
      ),
    ),
  );

  Widget _coolHalo() => Container(
    width: 200, height: 200,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        colors: _d
            ? [
                const Color(0xFFA8BFD6).withValues(alpha: 0.08),
                const Color(0xFF264567).withValues(alpha: 0.04),
                Colors.transparent,
              ]
            : [
                const Color(0xFF264567).withValues(alpha: 0.08),
                const Color(0xFF264567).withValues(alpha: 0.03),
                Colors.transparent,
              ],
        stops: const [0.0, 0.5, 0.75],
      ),
    ),
  );

  Widget _coreGlow() => Container(
    width: 120, height: 120,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        colors: _d
            ? [
                Colors.white.withValues(alpha: 0.06),
                Colors.white.withValues(alpha: 0.02),
                Colors.transparent,
              ]
            : [
                const Color(0xFF264567).withValues(alpha: 0.06),
                const Color(0xFF264567).withValues(alpha: 0.02),
                Colors.transparent,
              ],
        stops: const [0.0, 0.45, 0.7],
      ),
    ),
  );

  Widget _orbitRing(double size, double borderAlpha) => Container(
    width: size, height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: (_d ? Colors.white : AppColors.navy400).withValues(alpha: borderAlpha),
      ),
    ),
  );

  Widget _buildOrbitalDots() {
    return FadeTransition(
      opacity: Tween<double>(begin: 0, end: 0.5).animate(
        CurvedAnimation(parent: _dots, curve: Curves.easeOut),
      ),
      child: ScaleTransition(
        scale: CurvedAnimation(parent: _dots, curve: Curves.easeOut),
        child: SizedBox(
          width: 200, height: 200,
          child: Stack(
            children: [
              // top center
              Positioned(
                top: 0, left: 94,
                child: _dot(6, (_d ? AppColors.sand400 : AppColors.sand500)
                    .withValues(alpha: _d ? 0.5 : 0.6),
                    glow: true),
              ),
              // bottom-right
              Positioned(
                bottom: 16, right: 16,
                child: _dot(4, (_d ? Colors.white : AppColors.navy400)
                    .withValues(alpha: _d ? 0.25 : 0.2)),
              ),
              // top-left
              Positioned(
                top: 44, left: 8,
                child: _dot(4, (_d ? AppColors.sage400 : AppColors.sage500)
                    .withValues(alpha: 0.3)),
              ),
              // bottom-left
              Positioned(
                bottom: 50, left: 20,
                child: _dot(3, (_d ? AppColors.sand300 : AppColors.sand400)
                    .withValues(alpha: _d ? 0.2 : 0.25)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dot(double size, Color color, {bool glow = false}) => Container(
    width: size, height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color,
      boxShadow: glow
          ? [BoxShadow(
              color: const Color(0xFFC49A4C).withValues(alpha: 0.3),
              blurRadius: 6,
            )]
          : null,
    ),
  );

  Widget _buildBreathingPulse() {
    return AnimatedBuilder(
      animation: _breathing,
      builder: (_, __) {
        final t = _breathing.value;
        final scale = 0.9 + 0.2 * math.sin(t * 2 * math.pi);
        final minA = _d ? 0.03 : 0.04;
        final maxA = _d ? 0.06 : 0.08;
        final alpha = minA + (maxA - minA) * math.sin(t * 2 * math.pi);
        return Transform.scale(
          scale: scale,
          child: Container(
            width: 140, height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: (_d ? Colors.white : AppColors.navy500)
                  .withValues(alpha: alpha),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLogo() {
    return AnimatedBuilder(
      animation: _logo,
      builder: (_, child) {
        final v = CurvedAnimation(
          parent: _logo, curve: const Cubic(0.16, 1, 0.3, 1),
        ).value;
        return Opacity(
          opacity: v,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - v)),
            child: Transform.scale(scale: 0.6 + 0.4 * v, child: child),
          ),
        );
      },
      child: CustomPaint(
        size: const Size(100, 100),
        painter: _GCLogoPainter(color: _logoColor, isDark: _d),
      ),
    );
  }

  // ── animation helpers ─────────────────────────────────────────────────────
  Widget _animScale(AnimationController c, double from, Widget child) {
    return AnimatedBuilder(
      animation: c,
      builder: (_, __) {
        final v = CurvedAnimation(parent: c, curve: Curves.easeOut).value;
        return Opacity(
          opacity: v,
          child: Transform.scale(scale: from + (1.0 - from) * v, child: child),
        );
      },
    );
  }

  Widget _animOrbit(AnimationController c, double initRot,
      double targetOpacity, double initScale, Widget child) {
    return AnimatedBuilder(
      animation: c,
      builder: (_, __) {
        final v = CurvedAnimation(
          parent: c, curve: const Cubic(0.16, 1, 0.3, 1),
        ).value;
        return Opacity(
          opacity: targetOpacity * v,
          child: Transform.scale(
            scale: initScale + (1 - initScale) * v,
            child: Transform.rotate(
              angle: initRot * (1 - v) * math.pi / 180,
              child: child,
            ),
          ),
        );
      },
    );
  }

  // ── bottom text stack ─────────────────────────────────────────────────────
  Widget _buildTextStack() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Tag
        FadeTransition(
          opacity: _tag,
          child: Text(
            'GENERAL CONFERENCE',
            style: GoogleFonts.urbanist(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 11 * 0.3,
              color: (_d ? AppColors.sand400 : AppColors.sand600)
                  .withValues(alpha: _d ? 0.6 : 0.7),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Heading
        _slideIn(_title, yFrom: 30, child: _buildHeading()),
        const SizedBox(height: 20),

        // Description
        _slideIn(_desc, yFrom: 16, child: _buildDescription()),
        const SizedBox(height: 32),

        // CTA
        _slideIn(_cta, yFrom: 16, child: _buildCTA()),
      ],
    );
  }

  Widget _buildHeading() {
    final baseStyle = GoogleFonts.urbanist(
      fontSize: 42,
      fontWeight: FontWeight.w800,
      height: 1.0,
      letterSpacing: -0.02 * 42,
      color: _d ? Colors.white : AppColors.navy800,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Your', style: baseStyle),
        Text('Workspace,', style: baseStyle),
        ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: _d
                ? [AppColors.sand300, AppColors.sand400, AppColors.sand300]
                : [AppColors.sand500, AppColors.sand600, AppColors.sand500],
          ).createShader(bounds),
          child: Text('Reimagined.', style: baseStyle.copyWith(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildDescription() {
    return SizedBox(
      width: 280,
      child: Text(
        'Everything you need — HR, travel, benefits, and support — in one beautifully simple app.',
        style: GoogleFonts.urbanist(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          height: 1.6,
          color: (_d ? Colors.white : AppColors.navy600)
              .withValues(alpha: _d ? 0.35 : 0.7),
        ),
      ),
    );
  }

  Widget _buildCTA() {
    if (_d) {
      // Dark: glass button
      return GestureDetector(
        onTap: widget.onFinish,
        child: Container(
          padding: const EdgeInsets.fromLTRB(28, 16, 20, 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(50),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Discover More',
                  style: GoogleFonts.urbanist(
                    fontSize: 14, fontWeight: FontWeight.w600,
                    letterSpacing: 0.3, color: Colors.white,
                  )),
              const SizedBox(width: 12),
              Container(
                width: 28, height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.1),
                ),
                child: Icon(Icons.arrow_forward, size: 14,
                    color: Colors.white.withValues(alpha: 0.8)),
              ),
            ],
          ),
        ),
      );
    } else {
      // Light: solid navy button
      return GestureDetector(
        onTap: widget.onFinish,
        child: Container(
          padding: const EdgeInsets.fromLTRB(28, 16, 20, 16),
          decoration: BoxDecoration(
            color: AppColors.navy700,
            borderRadius: BorderRadius.circular(50),
            border: Border.all(color: AppColors.navy600),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF264567).withValues(alpha: 0.2),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Discover More',
                  style: GoogleFonts.urbanist(
                    fontSize: 14, fontWeight: FontWeight.w600,
                    letterSpacing: 0.3, color: Colors.white,
                  )),
              const SizedBox(width: 12),
              Container(
                width: 28, height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.2),
                ),
                child: Icon(Icons.arrow_forward, size: 14,
                    color: Colors.white.withValues(alpha: 0.9)),
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _slideIn(AnimationController c,
      {required double yFrom, required Widget child}) {
    return AnimatedBuilder(
      animation: c,
      builder: (_, ch) {
        final v = CurvedAnimation(
          parent: c, curve: const Cubic(0.16, 1, 0.3, 1),
        ).value;
        return Opacity(
          opacity: v,
          child: Transform.translate(offset: Offset(0, yFrom * (1 - v)), child: ch),
        );
      },
      child: child,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// GC Logo custom painter (SVG path faithfully reproduced)
// ─────────────────────────────────────────────────────────────────────────────
class _GCLogoPainter extends CustomPainter {
  final Color color;
  final bool isDark;
  _GCLogoPainter({required this.color, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    // Drop-shadow filter (approximated via layer + blur)
    canvas.saveLayer(Rect.fromLTWH(0, 0, size.width, size.height), Paint());

    final scale = size.width / 210;
    canvas.scale(scale, scale);

    final paint = Paint()..color = color..style = PaintingStyle.fill;
    final path = _buildPath();
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  Path _buildPath() {
    final p = Path();

    p.moveTo(106.924, 171.313);
    p.cubicTo(106.924, 171.853, 107.544, 171.856, 107.655, 171.313);
    p.cubicTo(108.479, 167.315, 109.73, 164.65, 111.685, 162.063);
    p.lineTo(107.288, 162.066);
    p.cubicTo(107.087, 162.066, 106.924, 162.228, 106.924, 162.429);
    p.lineTo(106.924, 171.313);
    p.close();

    p.moveTo(138.535, 115.81);
    p.cubicTo(138.585, 121.59, 136.925, 126.557, 126.385, 137.107);
    p.lineTo(118.049, 145.445);
    p.cubicTo(114.255, 149.242, 110.844, 152.709, 108.827, 156.175);
    p.lineTo(117.06, 156.175);
    p.lineTo(118.034, 155.2);
    p.lineTo(129.994, 143.216);
    p.cubicTo(139.954, 133.246, 141.343, 122.7, 139.217, 115.821);
    p.cubicTo(139.036, 115.237, 138.53, 115.198, 138.535, 115.811);
    p.close();

    p.moveTo(128.039, 151.075);
    p.lineTo(118.049, 161.083);
    p.cubicTo(112.002, 167.136, 106.924, 172.352, 106.924, 178.056);
    p.lineTo(106.93, 179.644);
    p.cubicTo(106.93, 180.074, 107.466, 180.143, 107.63, 179.692);
    p.cubicTo(109.498, 174.585, 115.736, 169.135, 127.178, 171.067);
    p.cubicTo(127.178, 171.067, 177.027, 179.689, 177.445, 179.726);
    p.cubicTo(177.932, 179.769, 178.173, 179.289, 177.859, 178.916);
    p.cubicTo(177.67, 178.691, 154.659, 155.658, 154.659, 155.658);
    p.lineTo(128.039, 151.075);
    p.close();

    p.moveTo(91.977, 162.063);
    p.cubicTo(91.977, 161.862, 91.814, 161.699, 91.613, 161.699);
    p.lineTo(82.889, 161.699);
    p.lineTo(82.889, 156.536);
    p.cubicTo(82.889, 156.334, 83.052, 156.172, 83.253, 156.172);
    p.lineTo(91.977, 156.174);
    p.cubicTo(92.178, 156.174, 92.341, 156.011, 92.341, 155.81);
    p.cubicTo(92.318, 151.173, 88.826, 148.022, 74.833, 150.46);
    p.lineTo(44.618, 155.658);
    p.cubicTo(44.618, 155.658, 21.606, 178.691, 21.418, 178.916);
    p.cubicTo(21.103, 179.289, 21.344, 179.769, 21.831, 179.726);
    p.cubicTo(22.251, 179.689, 72.098, 171.066, 72.098, 171.066);
    p.cubicTo(83.541, 169.135, 89.779, 174.586, 91.646, 179.692);
    p.cubicTo(91.81, 180.142, 92.347, 180.075, 92.347, 179.644);
    p.lineTo(92.348, 162.426);
    p.cubicTo(92.348, 162.226, 92.185, 162.063, 91.984, 162.063);
    p.lineTo(91.977, 162.063);
    p.close();

    p.moveTo(78.049, 89.903);
    p.cubicTo(68.089, 99.872, 66.7, 110.419, 68.827, 117.298);
    p.cubicTo(69.007, 117.882, 69.513, 117.921, 69.507, 117.308);
    p.cubicTo(69.457, 111.528, 71.119, 106.562, 81.658, 96.012);
    p.lineTo(104.379, 73.277);
    p.cubicTo(110.426, 67.223, 115.504, 62.007, 115.504, 56.304);
    p.lineTo(115.504, 47.407);
    p.cubicTo(115.504, 46.865, 114.884, 46.863, 114.772, 47.407);
    p.cubicTo(113.278, 54.667, 110.377, 57.532, 104.394, 63.52);
    p.lineTo(78.049, 89.902);
    p.close();

    p.moveTo(115.526, 62.969);
    p.cubicTo(115.526, 62.429, 114.906, 62.426, 114.794, 62.969);
    p.cubicTo(113.3, 70.23, 110.406, 73.139, 104.424, 79.129);
    p.lineTo(80.56, 102.993);
    p.cubicTo(68.98, 114.585, 66.976, 125.803, 72.866, 133.013);
    p.cubicTo(73.259, 133.494, 73.681, 133.205, 73.426, 132.625);
    p.cubicTo(69.531, 123.806, 78.869, 114.455, 83.315, 110.005);
    p.lineTo(104.401, 88.9);
    p.cubicTo(110.448, 82.847, 115.526, 77.631, 115.526, 71.927);
    p.lineTo(115.526, 62.97);
    p.close();

    p.moveTo(81.215, 117.977);
    p.cubicTo(69.634, 129.569, 74.959, 140.764, 81.715, 143.847);
    p.cubicTo(82.307, 144.117, 82.543, 143.636, 82.089, 143.244);
    p.cubicTo(76.673, 138.545, 78.317, 130.644, 85.129, 123.826);
    p.lineTo(104.377, 104.559);
    p.cubicTo(110.424, 98.506, 115.501, 93.291, 115.501, 87.587);
    p.lineTo(115.501, 78.691);
    p.cubicTo(115.501, 78.151, 114.881, 78.148, 114.771, 78.691);
    p.cubicTo(113.276, 85.95, 110.381, 88.803, 104.398, 94.791);
    p.lineTo(81.215, 117.977);
    p.close();

    p.moveTo(106.903, 155.748);
    p.cubicTo(106.903, 156.289, 107.523, 156.291, 107.633, 155.748);
    p.cubicTo(109.129, 148.489, 112.023, 145.578, 118.005, 139.59);
    p.lineTo(127.484, 130.122);
    p.cubicTo(139.064, 118.532, 137.067, 107.313, 131.177, 100.104);
    p.cubicTo(130.784, 99.623, 130.362, 99.911, 130.619, 100.491);
    p.cubicTo(134.512, 109.31, 125.175, 118.66, 120.729, 123.111);
    p.lineTo(114.028, 129.82);
    p.cubicTo(107.98, 135.872, 102.903, 141.087, 102.903, 146.791);
    p.lineTo(102.903, 155.748);
    p.close();

    p.moveTo(118.031, 123.926);
    p.cubicTo(112.048, 129.914, 109.152, 132.767, 107.658, 140.027);
    p.cubicTo(107.546, 140.571, 106.927, 140.569, 106.927, 140.027);
    p.lineTo(106.927, 131.131);
    p.cubicTo(106.927, 125.428, 112.004, 120.211, 118.052, 114.159);
    p.lineTo(122.914, 109.291);
    p.cubicTo(129.727, 102.471, 131.371, 94.572, 125.954, 89.873);
    p.cubicTo(125.501, 89.481, 125.737, 88.999, 126.33, 89.27);
    p.cubicTo(133.085, 92.352, 138.41, 103.547, 126.828, 115.14);
    p.lineTo(118.031, 123.926);
    p.close();

    return p;
  }

  @override
  bool shouldRepaint(covariant _GCLogoPainter old) =>
      old.color != color || old.isDark != isDark;
}
