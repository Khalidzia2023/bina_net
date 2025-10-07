import 'package:flutter/material.dart';
import 'bchatUsers.dart';      // Chats screen
import 'bloginUsers.dart';    // All users screen
import 'bchatview.dart';      // Chat detail screen
import 'bprofile.dart';       // Profile screen

class BNavigationScreen extends StatefulWidget {
  const BNavigationScreen({super.key});

  @override
  State<BNavigationScreen> createState() => _BNavigationScreenState();
}

class _BNavigationScreenState extends State<BNavigationScreen> {
  int _currentIndex = 0;

  // Screens for bottom navigation (3rd one is placeholder)
  final List<Widget> _screens = [
    const BChatsScreen(),
    const UsersScreen(),
    const BChatPlaceholderScreen(), // Placeholder instead of static chat
    const BProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'Chats',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            label: 'Users',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.message_outlined),
            label: 'Messages',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

/// Placeholder for chat detail when opened from bottom nav
class BChatPlaceholderScreen extends StatelessWidget {
  const BChatPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text(
          'Open a chat from the Chats screen to view details.',
          style: TextStyle(fontSize: 16),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
