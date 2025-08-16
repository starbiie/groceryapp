import 'package:flutter/material.dart';
import 'package:groceryapp/view/user/ProfilePage.dart';
import 'package:groceryapp/view/user/home_page.dart';
import 'package:groceryapp/view/user/CartPage.dart';
import 'package:hexcolor/hexcolor.dart';
import 'Favorites Page.dart';
import 'CustomBottomNavBar.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    HomePage(),
    FavoritesPage(),
    ProfilePage(),
    CartPage(), // Cart tab at index 3
  ];

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index; // ✅ Now updates for all tabs including cart
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTabSelected: _onTabSelected,
      ),
    );
  }
}
