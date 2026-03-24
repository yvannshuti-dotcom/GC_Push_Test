import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gc_employee_app/theme/app_colors.dart';

import 'splash_screen.dart';
import 'onboarding_screen.dart';

/// Orchestrates Splash → Onboarding with 0.4s fade transitions.
/// "Get Started" on the last slide goes directly to the Home Dashboard.
class LandingFlow extends StatefulWidget {
  final VoidCallback onComplete;
  const LandingFlow({super.key, required this.onComplete});

  @override
  State<LandingFlow> createState() => _LandingFlowState();
}

enum _LandingPage { splash, onboarding }

class _LandingFlowState extends State<LandingFlow> {
  _LandingPage _page = _LandingPage.splash;
  bool _isDark = false;

  @override
  void initState() {
    super.initState();
    _applySystemUI();
  }

  void _applySystemUI() {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: _isDark ? Brightness.light : Brightness.dark,
        systemNavigationBarColor:
            _isDark ? const Color(0xFF080E16) : const Color(0xFFEAE5DC),
        systemNavigationBarIconBrightness:
            _isDark ? Brightness.light : Brightness.dark,
      ),
    );
  }

  void _toggleTheme() {
    setState(() => _isDark = !_isDark);
    _applySystemUI();
  }

  void _goToOnboarding() => setState(() => _page = _LandingPage.onboarding);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          _isDark ? const Color(0xFF050A10) : const Color(0xFFEAE5DC),
      body: Stack(
        children: [
          // ── Screens with fade transition ──────────────────────────────────
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            transitionBuilder: (child, anim) =>
                FadeTransition(opacity: anim, child: child),
            child: _buildPage(),
          ),

          // ── Dark / Light toggle — top-right corner ────────────────────────
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            right: 16,
            child: _ThemeToggle(isDark: _isDark, onToggle: _toggleTheme),
          ),
        ],
      ),
    );
  }

  Widget _buildPage() {
    switch (_page) {
      case _LandingPage.splash:
        return SplashScreen(
          key: const ValueKey('splash'),
          isDark: _isDark,
          onFinish: _goToOnboarding,
        );
      case _LandingPage.onboarding:
        return OnboardingScreen(
          key: const ValueKey('onboarding'),
          isDark: _isDark,
          onFinish: widget.onComplete,
        );
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Minimal dark/light toggle pill
// ─────────────────────────────────────────────────────────────────────────────
class _ThemeToggle extends StatelessWidget {
  final bool isDark;
  final VoidCallback onToggle;

  const _ThemeToggle({required this.isDark, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 72,
        height: 36,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50),
          color: isDark
              ? AppColors.navy800
              : Colors.white,
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : AppColors.navy200.withValues(alpha: 0.3),
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.4)
                  : AppColors.navy500.withValues(alpha: 0.12),
              blurRadius: isDark ? 12 : 16,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Sun icon (left side)
            Positioned(
              left: 4,
              top: 4,
              child: Icon(
                Icons.light_mode_outlined,
                size: 14,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.2)
                    : Colors.transparent,
              ),
            ),
            // Moon icon (right side)
            Positioned(
              right: 4,
              top: 4,
              child: Icon(
                Icons.dark_mode_outlined,
                size: 14,
                color: isDark
                    ? Colors.transparent
                    : AppColors.navy500.withValues(alpha: 0.2),
              ),
            ),
            // Thumb
            AnimatedAlign(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              alignment:
                  isDark ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark ? AppColors.navy600 : Colors.white,
                  boxShadow: isDark
                      ? null
                      : [
                          BoxShadow(
                            color: AppColors.navy500.withValues(alpha: 0.15),
                            blurRadius: 8,
                            offset: const Offset(0, 1),
                          ),
                        ],
                ),
                child: Icon(
                  isDark
                      ? Icons.dark_mode_outlined
                      : Icons.light_mode_outlined,
                  size: 14,
                  color: isDark ? AppColors.sand300 : AppColors.sand600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
