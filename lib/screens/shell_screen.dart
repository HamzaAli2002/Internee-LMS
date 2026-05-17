import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:internee_lms/utils/app_theme.dart';

class ShellScreen extends StatelessWidget {
  final Widget child;
  const ShellScreen({super.key, required this.child});

  int _idx(BuildContext ctx) {
    final loc = GoRouterState.of(ctx).matchedLocation;
    if (loc.startsWith('/home')) return 0;
    if (loc.startsWith('/courses')) return 1;
    if (loc.startsWith('/certificates')) return 2;
    if (loc.startsWith('/profile')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final idx = _idx(context);
    final w = MediaQuery.sizeOf(context).width;
    final isWide = w >= 800;

    return PopScope(
      // Allow pop only when NOT on home tab
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (idx != 0) {
          // Go to home tab first
          context.go('/home');
        } else {
          // Already on home — ask user before closing app
          final shouldExit = await showDialog<bool>(
            context: context,
            builder: (_) => AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: const Text('Exit App?'),
              content: const Text('Do you want to close Internee LMS?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.error,
                      foregroundColor: Colors.white),
                  child: const Text('Exit'),
                ),
              ],
            ),
          );
          if (shouldExit == true) {
            SystemNavigator.pop(); // properly close the app
          }
        }
      },
      child: isWide
          // ── Tablet/Desktop: side navigation rail ─────────────────────────
          ? Scaffold(
              body: Row(children: [
                NavigationRail(
                  selectedIndex: idx,
                  extended: w >= 1100,
                  labelType: w >= 1100
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.all,
                  onDestinationSelected: _navigate(context),
                  backgroundColor:
                      Theme.of(context).navigationBarTheme.backgroundColor,
                  indicatorColor: AppTheme.primary.withOpacity(0.12),
                  selectedIconTheme:
                      const IconThemeData(color: AppTheme.primary, size: 22),
                  unselectedIconTheme:
                      IconThemeData(color: AppTheme.txt2, size: 22),
                  selectedLabelTextStyle: const TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 11),
                  unselectedLabelTextStyle: TextStyle(
                      color: AppTheme.txt2, fontSize: 11),
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: Text('Home'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.play_circle_outline),
                      selectedIcon: Icon(Icons.play_circle),
                      label: Text('Courses'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.workspace_premium_outlined),
                      selectedIcon: Icon(Icons.workspace_premium),
                      label: Text('Certificates'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person),
                      label: Text('Profile'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1, thickness: 1),
                Expanded(child: child),
              ]),
            )
          // ── Mobile: bottom navigation bar ────────────────────────────────
          : Scaffold(
              body: child,
              bottomNavigationBar: NavigationBar(
                selectedIndex: idx,
                onDestinationSelected: _navigate(context),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home),
                    label: 'Home',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.play_circle_outline),
                    selectedIcon: Icon(Icons.play_circle),
                    label: 'Courses',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.workspace_premium_outlined),
                    selectedIcon: Icon(Icons.workspace_premium),
                    label: 'Certificates',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.person_outline),
                    selectedIcon: Icon(Icons.person),
                    label: 'Profile',
                  ),
                ],
              ),
            ),
    );
  }

  void Function(int) _navigate(BuildContext ctx) => (i) {
        switch (i) {
          case 0:
            ctx.go('/home');
            break;
          case 1:
            ctx.go('/courses');
            break;
          case 2:
            ctx.go('/certificates');
            break;
          case 3:
            ctx.go('/profile');
            break;
        }
      };
}
