import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import '../services/biometric_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade, _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _scale = Tween(begin: 0.8, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _ctrl.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool('onboarding_done') ?? false)) { if (mounted) context.go('/onboarding'); return; }
    final auth = AuthService();
    if (auth.isLoggedIn) {
      final bio = BiometricService();
      if (await bio.isBiometricEnabled()) {
        if (!await bio.authenticate(reason: 'Authenticate') && mounted) { context.go('/login'); return; }
      }
      if (mounted) context.go('/home');
    } else { if (mounted) context.go('/login'); }
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Container(width: double.infinity,
      decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFF369C62), Color(0xFF266E45), Color(0xFF1B5035)])),
      child: FadeTransition(opacity: _fade, child: ScaleTransition(scale: _scale,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.2), width: 2)),
            child: const Icon(Icons.health_and_safety_rounded, size: 68, color: Colors.white)),
          const SizedBox(height: 32),
          const Text('Chronic Care', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: Colors.white)),
          const Text('Tracker', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w300, color: Colors.white, letterSpacing: 2)),
          const SizedBox(height: 56),
          SizedBox(width: 32, height: 32, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white.withOpacity(0.7))),
        ])))),
    );
  }
}
