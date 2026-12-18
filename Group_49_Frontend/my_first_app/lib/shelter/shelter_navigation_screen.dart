import 'package:flutter/material.dart';
import 'shelter_base_layout.dart';
import '../api_config.dart';

// Import your pages
import 'advanced_dashboard_screen.dart'; // 🔥 NEW
import 'shelter_requests_screen.dart';
import 'shelter_pets_screen.dart';
import 'shelter_payments_screen.dart';
import 'shelter_profile_screen.dart';

class ShelterNavigationScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const ShelterNavigationScreen({super.key, this.userData});

  @override
  State<ShelterNavigationScreen> createState() =>
      _ShelterNavigationScreenState();
}

class _ShelterNavigationScreenState extends State<ShelterNavigationScreen> {

  int _selectedIndex = 0; // 🔥 Default = Dashboard

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();

    _pages = [

      /// 📊 DASHBOARD (NEW)
      AdvancedDashboardScreen(userData: widget.userData),

      /// 📋 REQUESTS
      ShelterRequestsScreen(userData: widget.userData),

      /// 🐶 PETS
      ShelterPetsScreen(userData: widget.userData),

      /// 💰 PAYMENTS
      ShelterPaymentsScreen(userData: widget.userData),

      /// 👤 PROFILE
      ShelterProfileScreen(
        userId: widget.userData!['shelter_id'], // ✅ CHANGE THIS
      ),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ShelterBaseLayout(
      userData: widget.userData,
      child: Scaffold(
        backgroundColor: Colors.transparent,

        /// 🔥 CURRENT SCREEN
        body: _pages[_selectedIndex],

        /// 🔻 BOTTOM NAV BAR
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(20),
            ),
            boxShadow: [
              BoxShadow(
                blurRadius: 10,
                color: Colors.black12,
              ),
            ],
          ),
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            type: BottomNavigationBarType.fixed,

            selectedItemColor: Colors.green,
            unselectedItemColor: Colors.grey,

            items: const [

              /// 📊 DASHBOARD
              BottomNavigationBarItem(
                icon: Icon(Icons.dashboard),
                label: "Dashboard",
              ),

              /// 📋 REQUESTS
              BottomNavigationBarItem(
                icon: Icon(Icons.notifications),
                label: "Requests",
              ),

              /// 🐶 PETS
              BottomNavigationBarItem(
                icon: Icon(Icons.pets),
                label: "Pets",
              ),

              /// 💰 PAYMENTS
              BottomNavigationBarItem(
                icon: Icon(Icons.currency_rupee),
                label: "Payments",
              ),

              /// 👤 PROFILE
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: "Profile",
              ),
            ],
          ),
        ),
      ),
    );
  }
}