import 'package:flutter/material.dart';
import 'shelter_app_bar.dart';
import '../api_config.dart';

class ShelterBaseLayout extends StatelessWidget {
  final Widget child;
  final Map<String, dynamic>? userData;

  const ShelterBaseLayout({
    super.key,
    required this.child,
    this.userData,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      /// ✅ USE SHELTER APP BAR
      appBar: const ShelterAppBar(),

      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFF8F2),
              Color(0xFFD7CCC8),
              Color(0xFF6D4C41),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),

              /// (Optional: remove this if already in AppBar)
              // const Text("HappyPaws"),

              const SizedBox(height: 20),

              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}