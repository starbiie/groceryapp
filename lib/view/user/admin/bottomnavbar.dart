import 'package:flutter/material.dart';

import '../home_page.dart';
import 'Homepage.dart';
import 'message.dart';
import 'orders.dart';


class AdminBottomNavPage extends StatefulWidget {
  const AdminBottomNavPage({super.key});

  @override
  State<AdminBottomNavPage> createState() => _AdminBottomNavPageState();
}

class _AdminBottomNavPageState extends State<AdminBottomNavPage> {
  int _currentIndex = 0;

  final List<Widget> _pages =  [
    AdminHomePage(),
    OrderNotifyPage(),
    AdminMessagePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Color(0xFF60C250), // your theme green
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag_outlined),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.message_outlined),
            label: 'Messages',
          ),
        ],
      ),
    );
  }
}
