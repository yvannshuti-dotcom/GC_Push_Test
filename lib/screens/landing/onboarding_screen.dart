import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gc_employee_app/theme/app_colors.dart';

// ─────────────────────────────────────────────────────────────────────────────
// OnboardingScreen
// Layout mirrors the React source exactly:
//   flex-1 flex flex-col px-6 pt-[66px]
//   header (flex-shrink-0)
//   cards (flex-1 flex flex-col justify-center)
//   bottom nav (flex-shrink-0 px-6 pb-11 pt-2)
// ─────────────────────────────────────────────────────────────────────────────
class OnboardingScreen extends StatefulWidget {
  final bool isDark;
  final VoidCallback onFinish;
  const OnboardingScreen({
    super.key,
    required this.isDark,
    required this.onFinish,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  int _cur = 0;
  late AnimationController _slideAnim;

  @override
  void initState() {
    super.initState();
    _slideAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    )..forward();
  }

  @override
  void dispose() {
    _slideAnim.dispose();
    super.dispose();
  }

  void _goNext() {
    if (_cur == 2) {
      widget.onFinish();
    } else {
      setState(() => _cur++);
      _slideAnim.reset();
      _slideAnim.forward();
    }
  }

  void _goTo(int i) {
    if (i == _cur) return;
    setState(() => _cur = i);
    _slideAnim.reset();
    _slideAnim.forward();
  }

  bool get _d => widget.isDark;
  bool get _isLast => _cur == 2;

  @override
  Widget build(BuildContext context) {
    final slide = _kSlides[_cur];
    final topPad = MediaQuery.of(context).padding.top;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _d
              ? const [Color(0xFF0C1520), Color(0xFF101C2C), Color(0xFF080E16)]
              : const [Color(0xFFF6F3EE), Color(0xFFF0EDE6), Color(0xFFEAE5DC)],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // ── Accent glow (animated on slide change) ────────────────────────
          AnimatedContainer(
            duration: const Duration(milliseconds: 600),
            child: Stack(
              children: [
                // top-right accent blob: top-[8%] right-[-15%] w-[320px] h-[320px]
                Positioned(
                  top: MediaQuery.of(context).size.height * 0.08,
                  right: -MediaQuery.of(context).size.width * 0.15,
                  child: Container(
                    width: 320, height: 320,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: (_d ? slide.accentDark : slide.accentLight)
                          .withValues(alpha: _d ? 0.05 : 0.15),
                    ),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 100, sigmaY: 100),
                      child: const SizedBox.shrink(),
                    ),
                  ),
                ),
                // bottom-left secondary blob: bottom-[25%] left-[-10%] w-[240px]
                Positioned(
                  bottom: MediaQuery.of(context).size.height * 0.25,
                  left: -MediaQuery.of(context).size.width * 0.1,
                  child: Container(
                    width: 240, height: 240,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: (_d ? Colors.white : Colors.white)
                          .withValues(alpha: _d ? 0.01 : 0.3),
                    ),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
                      child: const SizedBox.shrink(),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Skip button — absolute top-[58px] right-7 ────────────────────
          if (!_isLast)
            Positioned(
              top: topPad + 14,
              right: 28,
              child: GestureDetector(
                onTap: widget.onFinish,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    'SKIP',
                    style: GoogleFonts.urbanist(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 12 * 0.12,
                      color: (_d ? Colors.white : AppColors.navy600)
                          .withValues(alpha: _d ? 0.25 : 0.5),
                    ),
                  ),
                ),
              ),
            ),

          // ── Main content column ───────────────────────────────────────────
          // React: flex-1 flex flex-col px-6 pt-[66px]
          // plus bottom nav: flex-shrink-0 px-6 pb-11 pt-2
          // Total: use Column with header + Expanded(cards) + bottom nav
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // top padding = status bar + 66 logical pixels
              SizedBox(height: topPad + 66),

              // ── Header (flex-shrink-0) ────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _buildHeader(slide),
              ),

              // ── Cards — flex-1, top-aligned with small gap from header ─────
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 36, 24, 0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [_buildCards(slide)],
                  ),
                ),
              ),

              // ── Bottom nav — flex-shrink-0 pb-11 pt-2 ─────────────────────
              Padding(
                padding: EdgeInsets.fromLTRB(
                  24, 8, 24,
                  MediaQuery.of(context).padding.bottom + 44,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _buildDots(),
                    _buildNextBtn(),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────
  Widget _buildHeader(_SlideData slide) {
    return AnimatedBuilder(
      animation: _slideAnim,
      builder: (_, child) {
        final v = CurvedAnimation(
          parent: _slideAnim, curve: const Cubic(0.16, 1, 0.3, 1),
        ).value;
        return Opacity(opacity: v, child: child);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Tag — text-[11px] tracking-[0.25em]
          Text(
            slide.tag.toUpperCase(),
            style: GoogleFonts.urbanist(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 11 * 0.25,
              color: (_d ? Colors.white : AppColors.navy600)
                  .withValues(alpha: _d ? 0.3 : 0.6),
            ),
          ),
          const SizedBox(height: 12),

          // Title — text-[34px] extrabold leading-[1.05]
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                slide.title,
                style: GoogleFonts.urbanist(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  height: 1.05,
                  letterSpacing: -0.015 * 34,
                  color: _d ? Colors.white : AppColors.navy800,
                ),
              ),
              ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  colors: _d
                      ? [AppColors.sand300, AppColors.sand400, AppColors.sand300]
                      : [AppColors.sand500, AppColors.sand600, AppColors.sand500],
                ).createShader(bounds),
                child: Text(
                  slide.highlight,
                  style: GoogleFonts.urbanist(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    height: 1.05,
                    letterSpacing: -0.015 * 34,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Description — text-[12px] leading-[1.65] max-w-[290px]
          SizedBox(
            width: 290,
            child: Text(
              slide.description,
              style: GoogleFonts.urbanist(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                height: 1.65,
                color: (_d ? Colors.white : AppColors.navy600)
                    .withValues(alpha: _d ? 0.3 : 0.65),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Cards ─────────────────────────────────────────────────────────────────
  Widget _buildCards(_SlideData slide) {
    return AnimatedBuilder(
      animation: _slideAnim,
      builder: (_, child) {
        final v = CurvedAnimation(parent: _slideAnim, curve: Curves.easeOut).value;
        return Opacity(
          opacity: v,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - v)),
            child: child,
          ),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: slide.cards(_d).asMap().entries.map((e) {
          final delay = 0.15 + e.key * 0.07;
          return Padding(
            padding: EdgeInsets.only(bottom: e.key < 2 ? 12 : 0),
            child: _StaggeredEntry(
              controller: _slideAnim,
              delay: delay,
              child: e.value,
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Dots ──────────────────────────────────────────────────────────────────
  Widget _buildDots() {
    return Row(
      children: List.generate(3, (i) {
        final active = i == _cur;
        final visited = i < _cur;
        return GestureDetector(
          onTap: () => _goTo(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            width: active ? 28 : 8,
            height: 4,
            margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              color: _d
                  ? (active
                      ? Colors.white
                      : visited
                          ? Colors.white.withValues(alpha: 0.3)
                          : Colors.white.withValues(alpha: 0.1))
                  : (active
                      ? AppColors.navy700
                      : visited
                          ? AppColors.navy500.withValues(alpha: 0.35)
                          : AppColors.navy500.withValues(alpha: 0.15)),
            ),
          ),
        );
      }),
    );
  }

  // ── Next / Get Started button ─────────────────────────────────────────────
  Widget _buildNextBtn() {
    if (_isLast) {
      return GestureDetector(
        onTap: _goNext,
        child: Container(
          padding: const EdgeInsets.only(left: 28, right: 20, top: 14, bottom: 14),
          decoration: BoxDecoration(
            color: _d ? Colors.white : AppColors.navy700,
            borderRadius: BorderRadius.circular(50),
            boxShadow: [
              BoxShadow(
                color: _d
                    ? Colors.black.withValues(alpha: 0.3)
                    : const Color(0xFF264567).withValues(alpha: 0.25),
                blurRadius: 32,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Get Started',
                style: GoogleFonts.urbanist(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _d ? AppColors.navy900 : Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              Icon(Icons.arrow_forward,
                  size: 16,
                  color: _d ? AppColors.navy900 : Colors.white),
            ],
          ),
        ),
      );
    }
    // "Next" glass button
    return GestureDetector(
      onTap: _goNext,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(50),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            padding: const EdgeInsets.only(left: 24, right: 16, top: 12, bottom: 12),
            decoration: BoxDecoration(
              color: _d
                  ? Colors.white.withValues(alpha: 0.06)
                  : Colors.white.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(50),
              border: Border.all(
                color: _d
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.white.withValues(alpha: 0.7),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Next',
                  style: GoogleFonts.urbanist(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _d
                        ? Colors.white.withValues(alpha: 0.8)
                        : AppColors.navy700,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right,
                  size: 16,
                  color: _d
                      ? Colors.white.withValues(alpha: 0.48)
                      : AppColors.navy700.withValues(alpha: 0.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Staggered card entry
// ─────────────────────────────────────────────────────────────────────────────
class _StaggeredEntry extends StatelessWidget {
  final AnimationController controller;
  final double delay;
  final Widget child;

  const _StaggeredEntry({
    required this.controller,
    required this.delay,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, ch) {
        final t = ((controller.value - delay) / (1 - delay)).clamp(0.0, 1.0);
        return Opacity(
          opacity: t,
          child: Transform.translate(offset: Offset(0, 14 * (1 - t)), child: ch),
        );
      },
      child: child,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Slide data
// ─────────────────────────────────────────────────────────────────────────────
class _SlideData {
  final Color accentDark;
  final Color accentLight;
  final String tag;
  final String title;
  final String highlight;
  final String description;
  final List<Widget> Function(bool isDark) cards;

  const _SlideData({
    required this.accentDark,
    required this.accentLight,
    required this.tag,
    required this.title,
    required this.highlight,
    required this.description,
    required this.cards,
  });
}

const List<_SlideData> _kSlides = [
  _SlideData(
    accentDark: AppColors.sand400,
    accentLight: AppColors.sand300,
    tag: 'HR & Profile',
    title: 'All Your Info,',
    highlight: 'One Place.',
    description: 'Profile, payroll, leave balances, and documents — unified and always accessible.',
    cards: _slide0Cards,
  ),
  _SlideData(
    accentDark: AppColors.sage400,
    accentLight: AppColors.sage300,
    tag: 'Travel & Budget',
    title: 'Travel Without',
    highlight: 'Friction.',
    description: 'Submit requests, track budgets, and approve trips — all from your pocket.',
    cards: _slide1Cards,
  ),
  _SlideData(
    accentDark: AppColors.navy300,
    accentLight: AppColors.navy200,
    tag: 'Connect & Support',
    title: 'Stay In',
    highlight: 'The Loop.',
    description: 'Announcements, IT support, device management, and benefits — at your fingertips.',
    cards: _slide2Cards,
  ),
];

List<Widget> _slide0Cards(bool d) => [_DashboardCard(isDark: d), _PayrollCard(isDark: d), _LeaveCard(isDark: d)];
List<Widget> _slide1Cards(bool d) => [_TravelCard(isDark: d), _BudgetCard(isDark: d), _ApprovalCard(isDark: d)];
List<Widget> _slide2Cards(bool d) => [_NotifCard(isDark: d), _DevicesCard(isDark: d), _HelpdeskCard(isDark: d)];

// ─────────────────────────────────────────────────────────────────────────────
// Glass card base — dark & light
// ─────────────────────────────────────────────────────────────────────────────
class _GlassCard extends StatelessWidget {
  final bool isDark;
  final Widget child;

  const _GlassCard({
    required this.isDark,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (isDark) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              // glass-dark: rgba(255,255,255,0.06) + border rgba(255,255,255,0.08)
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: child,
          ),
        ),
      );
    } else {
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              // glass-light: rgba(255,255,255,0.55) + border rgba(255,255,255,0.7)
              color: Colors.white.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF264567).withValues(alpha: 0.04),
                  blurRadius: 3, offset: const Offset(0, 1),
                ),
                BoxShadow(
                  color: const Color(0xFF264567).withValues(alpha: 0.06),
                  blurRadius: 24, offset: const Offset(0, 8),
                ),
              ],
            ),
            child: child,
          ),
        ),
      );
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Icon container helpers
// ─────────────────────────────────────────────────────────────────────────────
Color _titleColor(bool d) => d ? Colors.white : AppColors.navy800;
Color _subtitleColor(bool d) =>
    (d ? Colors.white : AppColors.navy600).withValues(alpha: d ? 0.25 : 0.7);

Widget _cardTitle(String text, bool d) => Text(
  text,
  style: GoogleFonts.urbanist(
    fontSize: 14, fontWeight: FontWeight.w700,
    letterSpacing: -0.2, color: _titleColor(d),
  ),
);

Widget _cardSubtitle(String text, bool d) => Text(
  text,
  style: GoogleFonts.urbanist(
    fontSize: 11, fontWeight: FontWeight.w500,
    height: 1.5, color: _subtitleColor(d),
  ),
);

// ─────────────────────────────────────────────────────────────────────────────
// Slide 1 cards
// ─────────────────────────────────────────────────────────────────────────────
class _DashboardCard extends StatelessWidget {
  final bool isDark;
  const _DashboardCard({required this.isDark});

  bool get d => isDark;

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      isDark: d,
      child: Stack(
        children: [
          // Corner accent: absolute top-0 right-0 w-[100px] h-[100px] rounded-bl-full
          Positioned(
            top: -18, right: -18,
            child: Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    (d ? AppColors.sand400 : AppColors.sand500)
                        .withValues(alpha: d ? 0.07 : 0.08),
                    Colors.transparent,
                  ],
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(50),
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  // Orbital ring icon w-[52px] h-[52px]
                  SizedBox(
                    width: 52, height: 52,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 52, height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: (d ? AppColors.sand400 : AppColors.sand500)
                                  .withValues(alpha: d ? 0.15 : 0.2),
                            ),
                          ),
                        ),
                        Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                (d ? AppColors.sand400 : AppColors.sand500)
                                    .withValues(alpha: d ? 0.2 : 0.15),
                                AppColors.sand600.withValues(alpha: 0.1),
                              ],
                            ),
                          ),
                          child: Icon(Icons.work_outline, size: 17,
                              color: d ? AppColors.sand300 : AppColors.sand600),
                        ),
                        Positioned(
                          top: 0, right: 2,
                          child: Container(
                            width: 7, height: 7,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: (d ? AppColors.sand400 : AppColors.sand500)
                                  .withValues(alpha: d ? 0.6 : 0.7),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFC49A4C)
                                      .withValues(alpha: d ? 0.4 : 0.3),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _cardTitle('Personal Dashboard', d),
                        const SizedBox(height: 2),
                        _cardSubtitle('Your entire employee profile, unified.', d),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Pills row — pl-[68px]
              Padding(
                padding: const EdgeInsets.only(left: 68),
                child: Row(
                  children: ['Profile', 'Documents', 'Status'].map((lbl) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(50),
                          color: (d ? Colors.white : AppColors.navy500)
                              .withValues(alpha: d ? 0.04 : 0.04),
                          border: Border.all(
                            color: (d ? Colors.white : AppColors.navy500)
                                .withValues(alpha: d ? 0.05 : 0.07),
                          ),
                        ),
                        child: Text(
                          lbl,
                          style: GoogleFonts.urbanist(
                            fontSize: 9, fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                            color: (d ? Colors.white : AppColors.navy500)
                                .withValues(alpha: d ? 0.3 : 0.4),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PayrollCard extends StatefulWidget {
  final bool isDark;
  const _PayrollCard({required this.isDark});

  @override
  State<_PayrollCard> createState() => _PayrollCardState();
}

class _PayrollCardState extends State<_PayrollCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bar;

  @override
  void initState() {
    super.initState();
    _bar = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 800),
    );
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) _bar.forward();
    });
  }

  @override
  void dispose() { _bar.dispose(); super.dispose(); }

  bool get d => widget.isDark;
  static const _bars = [0.35, 0.52, 0.44, 0.68, 0.58, 0.72, 0.65];

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      isDark: d,
      child: Row(
        children: [
          // Stacked layers icon
          SizedBox(
            width: 52, height: 52,
            child: Stack(
              children: [
                Positioned(
                  bottom: 0, left: 4,
                  child: Transform.rotate(
                    angle: 6 * math.pi / 180,
                    child: Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: AppColors.sage500.withValues(alpha: d ? 0.07 : 0.06),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 2, left: 6,
                  child: Transform.rotate(
                    angle: 3 * math.pi / 180,
                    child: Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: AppColors.sage500.withValues(alpha: d ? 0.11 : 0.09),
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.sage400.withValues(alpha: d ? 0.25 : 0.2),
                        AppColors.sage600.withValues(alpha: d ? 0.15 : 0.1),
                      ],
                    ),
                  ),
                  child: Icon(Icons.account_balance_wallet_outlined, size: 16,
                      color: d ? AppColors.sage300 : AppColors.sage600),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _cardTitle('Payroll & Pay Stubs', d),
                const SizedBox(height: 2),
                _cardSubtitle('Salary, tax, payment history.', d),
              ],
            ),
          ),
          // Mini bar chart — h-[40px]
          AnimatedBuilder(
            animation: _bar,
            builder: (_, __) => SizedBox(
              height: 40,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: _bars.asMap().entries.map((e) {
                  final delay = e.key * 0.05;
                  final prog = ((_bar.value - delay) / (1 - delay)).clamp(0.0, 1.0);
                  return Padding(
                    padding: const EdgeInsets.only(right: 3),
                    child: Container(
                      width: 5,
                      height: 40 * e.value * prog,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(50),
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            AppColors.sage500.withValues(alpha: d ? 0.4 : 0.5),
                            AppColors.sage300.withValues(alpha: d ? 0.2 : 0.25),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaveCard extends StatefulWidget {
  final bool isDark;
  const _LeaveCard({required this.isDark});

  @override
  State<_LeaveCard> createState() => _LeaveCardState();
}

class _LeaveCardState extends State<_LeaveCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ring;

  @override
  void initState() {
    super.initState();
    _ring = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) _ring.forward();
    });
  }

  @override
  void dispose() { _ring.dispose(); super.dispose(); }

  bool get d => widget.isDark;

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      isDark: d,
      child: Stack(
        children: [
          // Top line: absolute top-0 left-6 right-6 h-[1px]
          Positioned(
            top: -18, left: 6, right: 6,
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    (d ? AppColors.navy300 : AppColors.navy400)
                        .withValues(alpha: d ? 0.15 : 0.1),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              SizedBox(
                width: 52, height: 52,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: _ring,
                      builder: (_, __) => CustomPaint(
                        size: const Size(52, 52),
                        painter: _RingPainter(
                          progress: 0.6 * CurvedAnimation(
                            parent: _ring, curve: Curves.easeOut,
                          ).value,
                          trackColor: (d ? Colors.white : AppColors.navy500)
                              .withValues(alpha: d ? 0.04 : 0.06),
                          isDark: d,
                        ),
                      ),
                    ),
                    Icon(Icons.calendar_today_outlined, size: 15,
                        color: (d ? AppColors.navy200 : AppColors.navy500)
                            .withValues(alpha: 0.7)),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _cardTitle('Leave Management', d),
                    const SizedBox(height: 2),
                    _cardSubtitle('Balances, requests & approvals.', d),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          width: 6, height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: (d ? AppColors.sage400 : AppColors.sage500)
                                .withValues(alpha: d ? 0.6 : 0.7),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '12 days remaining',
                          style: GoogleFonts.urbanist(
                            fontSize: 10, fontWeight: FontWeight.w600,
                            color: (d ? Colors.white : AppColors.navy500)
                                .withValues(alpha: d ? 0.3 : 0.45),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Slide 2 cards
// ─────────────────────────────────────────────────────────────────────────────
class _TravelCard extends StatelessWidget {
  final bool isDark;
  const _TravelCard({required this.isDark});

  bool get d => isDark;

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      isDark: d,
      child: Stack(
        children: [
          // Concentric circles top-right
          Positioned(
            top: -22, right: -22,
            child: Container(
              width: 70, height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: (d ? AppColors.sage400 : AppColors.sage500)
                      .withValues(alpha: d ? 0.06 : 0.08),
                ),
              ),
            ),
          ),
          Positioned(
            top: -5, right: -5,
            child: Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: (d ? AppColors.sage400 : AppColors.sage500)
                      .withValues(alpha: d ? 0.04 : 0.06),
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  // Diamond icon
                  SizedBox(
                    width: 52, height: 52,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Transform.rotate(
                          angle: 45 * math.pi / 180,
                          child: Container(
                            width: 44, height: 44,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  (d ? AppColors.sage400 : AppColors.sage500)
                                      .withValues(alpha: d ? 0.2 : 0.15),
                                  AppColors.sage600.withValues(alpha: 0.1),
                                ],
                              ),
                              border: Border.all(
                                color: (d ? AppColors.sage400 : AppColors.sage500)
                                    .withValues(alpha: d ? 0.08 : 0.1),
                              ),
                            ),
                          ),
                        ),
                        Icon(Icons.flight, size: 17,
                            color: d ? AppColors.sage300 : AppColors.sage600),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _cardTitle('Travel Requests', d),
                        const SizedBox(height: 2),
                        _cardSubtitle('Submit and track from anywhere.', d),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // SLV → MIA breadcrumb
              Padding(
                padding: const EdgeInsets.only(left: 68),
                child: Row(
                  children: [
                    Text('SLV',
                        style: GoogleFonts.urbanist(
                          fontSize: 9, fontWeight: FontWeight.w700,
                          letterSpacing: 2.0,
                          color: (d ? AppColors.sage400 : AppColors.sage600)
                              .withValues(alpha: d ? 0.5 : 0.8),
                        )),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size(double.infinity, 1),
                            painter: _DashPainter(
                              color: (d ? Colors.white : AppColors.navy400)
                                  .withValues(alpha: d ? 0.07 : 0.12),
                            ),
                          ),
                          Icon(Icons.flight, size: 8,
                              color: (d ? AppColors.sage400 : AppColors.sage500)
                                  .withValues(alpha: d ? 0.35 : 0.4)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text('MIA',
                        style: GoogleFonts.urbanist(
                          fontSize: 9, fontWeight: FontWeight.w700,
                          letterSpacing: 2.0,
                          color: (d ? AppColors.sage400 : AppColors.sage600)
                              .withValues(alpha: d ? 0.5 : 0.8),
                        )),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BudgetCard extends StatefulWidget {
  final bool isDark;
  const _BudgetCard({required this.isDark});

  @override
  State<_BudgetCard> createState() => _BudgetCardState();
}

class _BudgetCardState extends State<_BudgetCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _prog;

  @override
  void initState() {
    super.initState();
    _prog = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) _prog.forward();
    });
  }

  @override
  void dispose() { _prog.dispose(); super.dispose(); }

  bool get d => widget.isDark;

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      isDark: d,
      child: Row(
        children: [
          // Pulsing TrendingUp icon
          SizedBox(
            width: 52, height: 52,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        (d ? AppColors.sand400 : AppColors.sand500)
                            .withValues(alpha: d ? 0.2 : 0.15),
                        AppColors.sand600.withValues(alpha: 0.1),
                      ],
                    ),
                    border: Border.all(
                      color: (d ? AppColors.sand400 : AppColors.sand500)
                          .withValues(alpha: d ? 0.1 : 0.15),
                    ),
                  ),
                  child: Icon(Icons.trending_up, size: 16,
                      color: d ? AppColors.sand300 : AppColors.sand600),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _cardTitle('Budget Tracking', d),
                    Text('62%',
                        style: GoogleFonts.urbanist(
                          fontSize: 10, fontWeight: FontWeight.w600,
                          color: (d ? Colors.white : AppColors.navy600)
                              .withValues(alpha: d ? 0.2 : 0.55),
                        )),
                  ],
                ),
                const SizedBox(height: 2),
                _cardSubtitle('Real-time allocation & spend.', d),
                const SizedBox(height: 10),
                // Progress bar
                Container(
                  height: 5,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(50),
                    color: (d ? Colors.white : AppColors.navy500)
                        .withValues(alpha: d ? 0.04 : 0.06),
                  ),
                  child: AnimatedBuilder(
                    animation: _prog,
                    builder: (_, __) => FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: 0.62 * CurvedAnimation(
                        parent: _prog, curve: Curves.easeOut,
                      ).value,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(50),
                          gradient: LinearGradient(
                            colors: [
                              (d ? AppColors.sand500 : AppColors.sand500)
                                  .withValues(alpha: d ? 0.6 : 0.7),
                              AppColors.sand300.withValues(alpha: d ? 0.4 : 0.5),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('\$4,850 spent',
                        style: GoogleFonts.urbanist(
                          fontSize: 9, fontWeight: FontWeight.w600,
                          color: (d ? Colors.white : AppColors.navy600)
                              .withValues(alpha: d ? 0.15 : 0.5),
                        )),
                    Text('\$12,000',
                        style: GoogleFonts.urbanist(
                          fontSize: 9, fontWeight: FontWeight.w600,
                          color: (d ? Colors.white : AppColors.navy600)
                              .withValues(alpha: d ? 0.15 : 0.5),
                        )),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ApprovalCard extends StatelessWidget {
  final bool isDark;
  const _ApprovalCard({required this.isDark});

  bool get d => isDark;

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      isDark: d,
      child: Stack(
        children: [
          Positioned(
            bottom: -18, right: -18,
            child: Container(
              width: 90, height: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomRight,
                  end: Alignment.topLeft,
                  colors: [
                    (d ? AppColors.sage400 : AppColors.sage500)
                        .withValues(alpha: d ? 0.04 : 0.05),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 52, height: 52,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Transform.rotate(
                          angle: 12 * math.pi / 180,
                          child: Container(
                            width: 48, height: 48,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  (d ? Colors.white : AppColors.navy500)
                                      .withValues(alpha: d ? 0.06 : 0.06),
                                  Colors.transparent,
                                ],
                              ),
                              border: Border.all(
                                color: (d ? Colors.white : AppColors.navy500)
                                    .withValues(alpha: d ? 0.05 : 0.07),
                              ),
                            ),
                          ),
                        ),
                        Icon(Icons.shield_outlined, size: 17,
                            color: (d ? AppColors.navy200 : AppColors.navy500)
                                .withValues(alpha: 0.7)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _cardTitle('Manager Approvals', d),
                        const SizedBox(height: 2),
                        _cardSubtitle('Review and approve on the go.', d),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(left: 68),
                child: Row(
                  children: [
                    _statusPill('3 Approved', Icons.check_circle,
                        AppColors.sage400, d),
                    const SizedBox(width: 8),
                    _statusPill('2 Pending', Icons.bolt,
                        AppColors.sand400, d),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusPill(String label, IconData icon, Color accent, bool d) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50),
        color: accent.withValues(alpha: 0.08),
        border: Border.all(color: accent.withValues(alpha: 0.06)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 9, color: accent.withValues(alpha: d ? 0.6 : 0.7)),
          const SizedBox(width: 4),
          Text(label,
              style: GoogleFonts.urbanist(
                fontSize: 9, fontWeight: FontWeight.w600,
                color: accent.withValues(alpha: d ? 0.5 : 0.8),
              )),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Slide 3 cards
// ─────────────────────────────────────────────────────────────────────────────
class _NotifCard extends StatefulWidget {
  final bool isDark;
  const _NotifCard({required this.isDark});

  @override
  State<_NotifCard> createState() => _NotifCardState();
}

class _NotifCardState extends State<_NotifCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat();
  }

  @override
  void dispose() { _pulse.dispose(); super.dispose(); }

  bool get d => widget.isDark;

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      isDark: d,
      child: Stack(
        children: [
          // Sound bars — absolute top-3 right-5
          Positioned(
            top: -10, right: -2,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [10.0, 15.0, 20.0, 15.0, 10.0].map((h) {
                return Padding(
                  padding: const EdgeInsets.only(left: 2),
                  child: Container(
                    width: 2, height: h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50),
                      color: (d ? AppColors.navy200 : AppColors.navy400)
                          .withValues(alpha: d ? 0.14 : 0.2),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Row(
            children: [
              SizedBox(
                width: 52, height: 52,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.navy300.withValues(alpha: d ? 0.15 : 0.12),
                            AppColors.navy500.withValues(alpha: d ? 0.1 : 0.08),
                          ],
                        ),
                      ),
                      child: Icon(Icons.notifications_outlined, size: 17,
                          color: (d ? AppColors.navy200 : AppColors.navy500)
                              .withValues(alpha: 0.7)),
                    ),
                    // Live dot
                    Positioned(
                      top: 6, right: 6,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedBuilder(
                            animation: _pulse,
                            builder: (_, __) => Transform.scale(
                              scale: 1 + 1.2 * _pulse.value,
                              child: Opacity(
                                opacity: 0.4 * (1 - _pulse.value),
                                child: Container(
                                  width: 9, height: 9,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.sand400.withValues(alpha: 0.3),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Container(
                            width: 9, height: 9,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: (d ? AppColors.sand400 : AppColors.sand500)
                                  .withValues(alpha: d ? 0.7 : 0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _cardTitle('Smart Notifications', d),
                    const SizedBox(height: 2),
                    _cardSubtitle('Push, email & group messaging.', d),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          width: 6, height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: (d ? AppColors.sand400 : AppColors.sand500)
                                .withValues(alpha: d ? 0.5 : 0.6),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text('3 unread alerts',
                            style: GoogleFonts.urbanist(
                              fontSize: 10, fontWeight: FontWeight.w600,
                              color: (d ? Colors.white : AppColors.navy600)
                                  .withValues(alpha: d ? 0.25 : 0.6),
                            )),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DevicesCard extends StatelessWidget {
  final bool isDark;
  const _DevicesCard({required this.isDark});

  bool get d => isDark;

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      isDark: d,
      child: Row(
        children: [
          SizedBox(
            width: 52, height: 52,
            child: Stack(
              children: [
                Positioned(
                  bottom: 4, left: 12,
                  child: Container(
                    width: 24, height: 32,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: (d ? Colors.white : AppColors.navy500)
                            .withValues(alpha: d ? 0.06 : 0.08),
                      ),
                      color: (d ? Colors.white : AppColors.navy500)
                          .withValues(alpha: d ? 0.02 : 0.02),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 8, left: 2,
                  child: Container(
                    width: 36, height: 24,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: (d ? Colors.white : AppColors.navy500)
                            .withValues(alpha: d ? 0.08 : 0.1),
                      ),
                      color: (d ? Colors.white : AppColors.navy500)
                          .withValues(alpha: d ? 0.03 : 0.03),
                    ),
                    child: Icon(Icons.desktop_windows_outlined, size: 12,
                        color: (d ? Colors.white : AppColors.navy600)
                            .withValues(alpha: d ? 0.3 : 0.6)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _cardTitle('Device Tracking', d),
                const SizedBox(height: 2),
                _cardSubtitle('Inventory, refresh cycles & upgrades.', d),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      width: 6, height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: (d ? AppColors.sage400 : AppColors.sage500)
                            .withValues(alpha: d ? 0.6 : 0.7),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text('1 device eligible for refresh',
                        style: GoogleFonts.urbanist(
                          fontSize: 10, fontWeight: FontWeight.w600,
                          color: (d ? AppColors.sage400 : AppColors.sage600)
                              .withValues(alpha: d ? 0.4 : 0.7),
                        )),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HelpdeskCard extends StatelessWidget {
  final bool isDark;
  const _HelpdeskCard({required this.isDark});

  bool get d => isDark;

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      isDark: d,
      child: Stack(
        children: [
          // Chat bubble decoration — absolute top-3.5 right-4
          Positioned(
            top: -4, right: -2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _chatLine(40, d),
                const SizedBox(height: 4),
                _chatLine(28, d),
                const SizedBox(height: 4),
                _chatLine(20, d),
              ],
            ),
          ),
          Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.sage400.withValues(alpha: d ? 0.15 : 0.12),
                      AppColors.navy400.withValues(alpha: d ? 0.1 : 0.08),
                    ],
                  ),
                  border: Border.all(
                    color: (d ? Colors.white : AppColors.navy500)
                        .withValues(alpha: d ? 0.06 : 0.08),
                  ),
                ),
                child: Icon(Icons.headset_mic_outlined, size: 16,
                    color: (d ? AppColors.sage300 : AppColors.sage600)
                        .withValues(alpha: 0.7)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _cardTitle('IT Helpdesk', d),
                    const SizedBox(height: 2),
                    _cardSubtitle('Submit tickets, track resolution.', d),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          width: 6, height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: (d ? AppColors.navy300 : AppColors.navy400)
                                .withValues(alpha: d ? 0.5 : 0.6),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text('1 ticket in progress',
                            style: GoogleFonts.urbanist(
                              fontSize: 10, fontWeight: FontWeight.w600,
                              color: (d ? Colors.white : AppColors.navy600)
                                  .withValues(alpha: d ? 0.25 : 0.6),
                            )),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chatLine(double width, bool d) => Container(
    width: width, height: 5,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(50),
      color: (d ? Colors.white : AppColors.navy500)
          .withValues(alpha: d ? 0.03 : 0.04),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────────────────────────────
class _RingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final bool isDark;

  _RingPainter({required this.progress, required this.trackColor, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    const r = 21.0;
    const sw = 2.5;

    canvas.drawCircle(c, r, Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = sw);

    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = sw
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: isDark
              ? [const Color(0xFFA8BFD6).withValues(alpha: 0.7), const Color(0xFF264567).withValues(alpha: 0.4)]
              : [const Color(0xFF264567).withValues(alpha: 0.6), const Color(0xFF4D7CA8).withValues(alpha: 0.4)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.progress != progress;
}

class _DashPainter extends CustomPainter {
  final Color color;
  _DashPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color..strokeWidth = 1;
    const dashW = 4.0, gap = 3.0;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dashW, 0), p);
      x += dashW + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashPainter old) => old.color != color;
}
