import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  int _index(BuildContext context) {
    final loc = GoRouterState.of(context).uri.toString();
    if (loc.startsWith('/dashboard')) return 1;
    if (loc.startsWith('/symptoms')) return 2;
    if (loc.startsWith('/metrics')) return 3;
    if (loc.startsWith('/profile')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.card,
          border: Border(top: BorderSide(color: AppTheme.divider.withOpacity(0.5), width: 1))),
        child: BottomNavigationBar(
          currentIndex: _index(context),
          onTap: (i) => context.go(const ['/home', '/dashboard', '/symptoms', '/metrics', '/profile'][i]),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.medication_rounded), label: 'Meds'),
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
            BottomNavigationBarItem(icon: Icon(Icons.mood_rounded), label: 'Journal'),
            BottomNavigationBarItem(icon: Icon(Icons.favorite_rounded), label: 'Metrics'),
            BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
