import 'package:flutter/material.dart';
import 'products_screen.dart';
import 'shelter.dart';
import 'profile_screen.dart';
import 'my_pets_screen.dart';
import 'cart_screen.dart';
import 'api_config.dart';

class MainNavigationScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const MainNavigationScreen({
    super.key,
    required this.userData,
  });

  @override
  State<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState
    extends State<MainNavigationScreen> {

  int _selectedIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();

    _pages = [
      ProductsScreen(userData: widget.userData),
      MyPetsScreen(userData: widget.userData),
      ShelterScreen(loggedInUserId: widget.userData['id']),
      CartScreen(userData: widget.userData),
      ProfileScreen(userData: widget.userData),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: _pages[_selectedIndex], // ✅ FIXED

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFF5D4037),
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,

        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
              icon: Icon(Icons.pets), label: "My Pets"),
          BottomNavigationBarItem(
              icon: Icon(Icons.store), label: "Shelters"),
          BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart),
              label: "Cart"),
          BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: "Profile"),
        ],
      ),
    );
  }
}