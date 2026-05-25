import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainNavigationScreen extends StatelessWidget {
  final Widget child;

  const MainNavigationScreen({
    Key? key,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final state = GoRouterState.of(context);
    final location = state.matchedLocation;

    return WillPopScope(
      onWillPop: () async {
        // Always return false to prevent the app from closing
        // GoRouter handles navigation internally
        if (GoRouter.of(context).canPop()) {
          GoRouter.of(context).pop();
        }
        return false;
      },
      child: Scaffold(
        body: child,
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _getSelectedIndex(location),
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt),
              label: 'Expenses',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart),
              label: 'Analytics',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.inventory),
              label: 'Catalogs',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people),
              label: 'Family',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
          onTap: (index) => _handleNavigation(context, index),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => context.go('/voice-input'),
          child: const Icon(Icons.mic),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      ),
    );
  }

  int _getSelectedIndex(String location) {
    if (location == '/' || location == '/dashboard') return 0;
    if (location.startsWith('/expenses')) return 1;
    if (location.startsWith('/analytics')) return 2;
    if (location.startsWith('/catalogs')) return 3;
    if (location.startsWith('/family')) return 4;
    if (location.startsWith('/settings')) return 5;

    return 0;
  }

  void _handleNavigation(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/dashboard');
        break;
      case 1:
        context.go('/expenses');
        break;
      case 2:
        context.go('/analytics');
        break;
      case 3:
        context.go('/catalogs');
        break;
      case 4:
        context.go('/family');
        break;
      case 5:
        context.go('/settings');
        break;
    }
  }
}
