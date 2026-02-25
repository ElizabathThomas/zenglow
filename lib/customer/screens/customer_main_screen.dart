import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'account_screen.dart';

class CustomerMainScreen extends StatefulWidget {
  const CustomerMainScreen({super.key});

  @override
  State<CustomerMainScreen> createState() => _CustomerMainScreenState();
}

class _CustomerMainScreenState extends State<CustomerMainScreen> {
  int _currentIndex = 0;

  final List<Widget?> _builtScreens = [null, null];

  Widget _getScreen(int index) {
    if (_builtScreens[index] == null) {
      if (index == 0) {
        _builtScreens[index] = const HomeScreen();
      } else {
        _builtScreens[index] = const AccountScreen();
      }
    }
    return _builtScreens[index]!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: List.generate(2, (index) => _getScreen(index)),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: const Color(0xFF800020), // Burgundy
        unselectedItemColor: Colors.grey,
        backgroundColor: const Color(0xFFF5F5DC), // Beige
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
