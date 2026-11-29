import 'package:flutter/material.dart';
import '../core/state/dormio_app_state.dart';
import '../core/theme/dormio_theme.dart';
import 'chores_screen.dart';
import 'expenses_screen.dart';
import 'explore_screen.dart';
import 'home_dashboard_screen.dart';
import 'messages_screen.dart';
import 'profile_screen.dart';

class MainShellScreen extends StatefulWidget {
  final String? userName;
  final int initialIndex;

  const MainShellScreen({
    super.key,
    this.userName,
    this.initialIndex = 0,
  });

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _setTab(int index) {
    if (index < 0 || index > 4) return;
    setState(() => _currentIndex = index);
  }

  void _openMessages() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const MessagesScreen(showBackButton: true)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = DormioStateScope.of(context);
    final activeUserName =
        (widget.userName != null && widget.userName!.trim().isNotEmpty)
            ? widget.userName!.trim()
            : state.userName;

    final pages = <Widget>[
      HomeDashboardScreen(
        userName: activeUserName,
        onNavigateTab: _setTab,
        onOpenMessages: _openMessages,
      ),
      const ExploreScreen(),
      ExpensesScreen(onNavigateTab: _setTab),
      ChoresScreen(onNavigateTab: _setTab),
      ProfileScreen(
        userName: activeUserName,
        onNavigateTab: _setTab,
      ),
    ];

    return Scaffold(
      backgroundColor: DormioColors.primaryBackground,
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: DormioColors.white,
          border: Border(top: BorderSide(color: DormioColors.beige.withValues(alpha: 0.7))),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _setTab,
          type: BottomNavigationBarType.fixed,
          backgroundColor: DormioColors.white,
          selectedItemColor: DormioColors.text,
          unselectedItemColor: DormioColors.mutedText,
          selectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          unselectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.explore_outlined),
              activeIcon: Icon(Icons.explore),
              label: 'Explore',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet_outlined),
              activeIcon: Icon(Icons.account_balance_wallet),
              label: 'Expenses',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.checklist_rtl_outlined),
              activeIcon: Icon(Icons.checklist_rtl),
              label: 'Chores',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}