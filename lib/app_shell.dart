import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:home_ai/features/chat/presentation/screens/chat_screen.dart';
import 'package:home_ai/features/home/presentation/screens/home_screen.dart';
import 'package:home_ai/features/memories/presentation/screens/memories_screen.dart';
import 'package:home_ai/features/reminders/presentation/screens/reminders_screen.dart';
import 'package:home_ai/features/settings/presentation/screens/settings_screen.dart';
import '../../core/themes/app_theme.dart';


class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  // Keep pages alive using IndexedStack
  final List<Widget> _screens = const [
    HomeScreen(),
    ChatScreen(),
    MemoriesScreen(),
    RemindersScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppTheme.surface,
      ),
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: AppTheme.surface,
            border: Border(top: BorderSide(color: AppTheme.border)),
          ),
          child: NavigationBar(
            backgroundColor: AppTheme.surface,
            elevation: 0,
            selectedIndex: _currentIndex,
            onDestinationSelected: (i) {
              HapticFeedback.selectionClick();
              setState(() => _currentIndex = i);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.chat_bubble_outline),
                selectedIcon: Icon(Icons.chat_bubble),
                label: 'Chat',
              ),
              NavigationDestination(
                icon: Icon(Icons.psychology_outlined),
                selectedIcon: Icon(Icons.psychology),
                label: 'Memories',
              ),
              NavigationDestination(
                icon: Icon(Icons.alarm_outlined),
                selectedIcon: Icon(Icons.alarm),
                label: 'Reminders',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: 'Settings',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
