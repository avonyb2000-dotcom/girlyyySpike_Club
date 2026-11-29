import 'package:flutter/material.dart';

import '../theme.dart';
import 'book_court_screen.dart';
import 'matches_screen.dart';
import 'playbook_screen.dart';
import 'player_home_screen.dart';
import 'profile_screen.dart';

/// The player's main screen with the bottom menu:
/// Home, Book, Matches, Plays, Profile.
class PlayerShell extends StatefulWidget {
  const PlayerShell({super.key});

  @override
  State<PlayerShell> createState() => _PlayerShellState();
}

class _PlayerShellState extends State<PlayerShell> {
  int _index = 0;

  final List<Widget> _pages = const [
    PlayerHomeScreen(),
    BookCourtScreen(),
    MatchesScreen(),
    PlaybookScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.sand,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'Book'),
          NavigationDestination(icon: Icon(Icons.sports_volleyball), selectedIcon: Icon(Icons.sports_volleyball), label: 'Matches'),
          NavigationDestination(icon: Icon(Icons.assignment_outlined), selectedIcon: Icon(Icons.assignment), label: 'Plays'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
