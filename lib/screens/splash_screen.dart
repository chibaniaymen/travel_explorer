import 'package:flutter/material.dart';

import 'home_shell.dart';

/// The app logo (globe of flags + the title) shown for a moment at startup.
/// The countries load in the background (CountriesProvider.load in main.dart),
/// so this screen costs no extra waiting time.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.duration = const Duration(milliseconds: 1800)});

  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // same dark blue as the edges of assets/logo.png, so the picture blends in
  static const _background = Color(0xFF0D212D);

  bool _visible = false;

  @override
  void initState() {
    super.initState();
    // start the fade-in after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _visible = true);
    });
    Future.delayed(widget.duration, _goHome);
  }

  void _goHome() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, __, ___) => const HomeShell(),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: Center(
        child: AnimatedOpacity(
          opacity: _visible ? 1 : 0,
          duration: const Duration(milliseconds: 700),
          child: Image.asset(
            'assets/logo.png',
            fit: BoxFit.contain,
            semanticLabel: 'Travel Explorer logo',
          ),
        ),
      ),
    );
  }
}
