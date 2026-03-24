import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:gc_employee_app/theme/app_theme.dart';
import 'package:gc_employee_app/screens/landing/landing_flow.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFFEAE5DC),
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const GcEmployeeApp());
}

// ─────────────────────────────────────────────────────────────────────────────
//  Root application widget
// ─────────────────────────────────────────────────────────────────────────────
class GcEmployeeApp extends StatelessWidget {
  const GcEmployeeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GC Employee',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const _AppEntry(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Entry point: shows Landing flow, then transitions to main app
// ─────────────────────────────────────────────────────────────────────────────
class _AppEntry extends StatefulWidget {
  const _AppEntry();

  @override
  State<_AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<_AppEntry> {
  bool _showLanding = true;

  void _onLandingComplete() {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
    setState(() => _showLanding = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_showLanding) {
      return LandingFlow(onComplete: _onLandingComplete);
    }
    // Placeholder — main app screens will be added here
    return const Scaffold(
      body: Center(
        child: Text('Home Dashboard — Coming Soon'),
      ),
    );
  }
}
