import 'package:flutter/material.dart';

import 'app_style.dart';
import 'customers_screen.dart';
import 'home_screen.dart';
import 'setting_screen.dart';

// One shared Scaffold with a bottom navigation bar (Week 6, slides 20-22)
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() {
    return _MainScreenState();
  }
}

class _MainScreenState extends State<MainScreen> {
  int currentIndex = 0;

  final List<Widget> screens = const [
    HomeScreen(),
    CustomersScreen(),
    SettingScreen(),
  ];

  final List<String> titles = ['Home', 'Customers', 'Settings'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: paperColor,
      appBar: AppBar(
        title: Text(titles[currentIndex]),
        backgroundColor: inkColor,
        foregroundColor: paperColor,
      ),
      body: screens[currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        backgroundColor: cardColor,
        selectedItemColor: inkColor,
        unselectedItemColor: mutedColor,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Customers',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}