import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _ctrl = PageController();
  int _page = 0;

  static const _pages = [
    _OnboardingData(
      icon: Icons.medication_rounded, color: AppTheme.primary,
      title: 'Track Medications', subtitle: 'Never miss a dose. Set smart reminders and track your medication adherence with ease.'),
    _OnboardingData(
      icon: Icons.favorite_rounded, color: Color(0xFFE74C3C),
      title: 'Monitor Health', subtitle: 'Log blood pressure, glucose, heart rate and more. Share reports with your doctor.'),
    _OnboardingData(
      icon: Icons.people_alt_rounded, color: Color(0xFF3498DB),
      title: 'Stay Connected', subtitle: 'Connect with caregivers and family. Get support and keep loved ones informed.'),
    _OnboardingData(
      icon: Icons.emoji_events_rounded, color: Color(0xFFF39C12),
      title: 'Build Healthy Habits', subtitle: 'Earn streaks and badges. Track water intake and symptoms. Stay motivated every day.'),
  ];

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.card,
      body: SafeArea(child: Column(children: [
        // Skip button
        Align(alignment: Alignment.centerRight,
          child: Padding(padding: const EdgeInsets.all(16),
            child: TextButton(onPressed: _finish, child: const Text('Skip')))),

        // Pages
        Expanded(child: PageView.builder(
          controller: _ctrl, itemCount: _pages.length,
          onPageChanged: (i) => setState(() => _page = i),
          itemBuilder: (ctx, i) {
            final p = _pages[i];
            return Padding(padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(
                  width: 140, height: 140,
                  decoration: BoxDecoration(
                    color: p.color.withOpacity(0.1), shape: BoxShape.circle),
                  child: Icon(p.icon, size: 64, color: p.color)),
                const SizedBox(height: 48),
                Text(p.title, textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
                const SizedBox(height: 16),
                Text(p.subtitle, textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: AppTheme.textBody, height: 1.6)),
              ]));
          },
        )),

        // Indicator + button
        Padding(padding: const EdgeInsets.fromLTRB(40, 0, 40, 40), child: Column(children: [
          SmoothPageIndicator(controller: _ctrl, count: _pages.length,
            effect: ExpandingDotsEffect(
              activeDotColor: AppTheme.primary, dotColor: AppTheme.divider,
              dotHeight: 8, dotWidth: 8, expansionFactor: 3)),
          const SizedBox(height: 32),
          SizedBox(width: double.infinity, height: 56, child: ElevatedButton(
            onPressed: _page == _pages.length - 1 ? _finish : () => _ctrl.nextPage(
              duration: const Duration(milliseconds: 400), curve: Curves.easeInOut),
            style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16))),
            child: Text(_page == _pages.length - 1 ? 'Get Started' : 'Next',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          )),
        ])),
      ])),
    );
  }
}

class _OnboardingData {
  final IconData icon; final Color color;
  final String title; final String subtitle;
  const _OnboardingData({required this.icon, required this.color, required this.title, required this.subtitle});
}
