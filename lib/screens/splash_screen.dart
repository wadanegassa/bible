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

class _SplashScreenState extends State<SplashScreen> {
  bool _minTimeElapsed = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 420), () {
      if (!mounted) return;
      _minTimeElapsed = true;
      _maybeProceed();
    });
  }

  void _maybeProceed() {
    if (_navigated || !_minTimeElapsed || !mounted) return;
    final bible = context.read<BibleProvider>();
    if (bible.isInitializing || bible.errorMessage != null) return;

    _navigated = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (_, _, _) => const HomeScreen(),
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final bible = context.watch<BibleProvider>();
    final s = AppStrings.of(context);
    final shortest = MediaQuery.sizeOf(context).shortestSide;
    final emblemSize = (shortest * 0.38).clamp(124.0, 172.0);

    if (!bible.isInitializing &&
        bible.errorMessage == null &&
        _minTimeElapsed &&
        !_navigated) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _maybeProceed());
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/icon/Minimalist Ethiopian Cross Emblem.png',
                      width: emblemSize,
                      height: emblemSize,
                      fit: BoxFit.contain,
                      color: isDark ? null : scheme.primary,
                      colorBlendMode:
                          isDark ? null : BlendMode.modulate,
                    ),
                    const SizedBox(height: 18),
                    Container(
                      width: 32,
                      height: 1.5,
                      color: scheme.primary.withValues(alpha: 0.72),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      s.appTitle,
                      textAlign: TextAlign.center,
                      style: AppTheme.serif(
                        fontSize: 26,
                        fontWeight: FontWeight.w500,
                        color: scheme.onSurface,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 28,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (bible.errorMessage != null) ...[
                    Text(
                      bible.errorMessage!,
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.sans(
                        fontSize: 12.5,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        bible.init(isStartup: true);
                      },
                      child: Text(s.retryAction),
                    ),
                    const SizedBox(height: 16),
                  ] else if (bible.isInitializing) ...[
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.8,
                        color: scheme.primary.withValues(alpha: 0.75),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Text(
                    s.byLiq,
                    textAlign: TextAlign.center,
                    style: AppTheme.sans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2.4,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
