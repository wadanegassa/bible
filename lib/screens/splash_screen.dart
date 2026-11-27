import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../providers/bible_provider.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const Color _bg = Color(0xFF010212);
  static const Color _cream = Color(0xFFF6EEDB);

  late final AnimationController _controller;
  late final Animation<double> _fade;

  bool _minTimeElapsed = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();

    Future<void>.delayed(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      _minTimeElapsed = true;
      _maybeProceed();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _maybeProceed() {
    if (_navigated || !_minTimeElapsed || !mounted) return;
    final bible = context.read<BibleProvider>();
    if (bible.isInitializing) return;

    _navigated = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, _, _) => const HomeScreen(),
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bible = context.watch<BibleProvider>();
    final s = AppStrings.of(context);
    if (!bible.isInitializing && _minTimeElapsed && !_navigated) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _maybeProceed());
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: _bg,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: _bg,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: FadeTransition(
                opacity: _fade,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/icon/Minimalist Ethiopian Cross Emblem.png',
                      width: 172,
                      height: 172,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      s.appTitle,
                      style: AppTheme.serif(
                        fontSize: 25,
                        fontWeight: FontWeight.w500,
                        color: _cream,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 28,
              child: FadeTransition(
                opacity: _fade,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (bible.isInitializing) ...[
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.8,
                          color: _cream.withValues(alpha: 0.55),
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                    Text(
                      s.byLiq,
                      textAlign: TextAlign.center,
                      style: AppTheme.sans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2.2,
                        color: _cream.withValues(alpha: 0.78),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}
