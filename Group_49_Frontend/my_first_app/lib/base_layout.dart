import 'package:flutter/material.dart';
import 'common_app_bar.dart';
import 'chatbot_screen.dart'; // ✅ ADDED
import 'api_config.dart';
import 'api_config.dart';

class BaseLayout extends StatelessWidget {
  final Widget child;
  final Map<String, dynamic>? userData;
  final bool showSearch;
  final String? title;
  final bool showBackButton;

  const BaseLayout({
    super.key,
    required this.child,
    this.userData,
    this.showSearch = false,
    this.title,
    this.showBackButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: userData != null
          ? CommonAppBar(userData: userData!)
          : null,

      /// ✅ DRAWER
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                color: Color(0xFF6D4C41),
              ),
              child: Text(
                userData?['username'] ?? "User",
                style: const TextStyle(color: Colors.white),
              ),
            ),

            ListTile(
              leading: const Icon(Icons.payment),
              title: const Text("Payment History"),
              onTap: () {
                Navigator.pop(context);
              },
            ),

            ListTile(
              leading: const Icon(Icons.shopping_bag),
              title: const Text("My Orders"),
              onTap: () {
                Navigator.pop(context);
              },
            ),

            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text("Settings"),
              onTap: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),

      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFF8F2),
              Color(0xFFD7CCC8),
              Color(0xFF6D4C41),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                if (title != null)
                  Row(
                    children: [
                      if (showBackButton)
                        IconButton(
                          icon: const Icon(Icons.arrow_back),
                          onPressed: () => Navigator.pop(context),
                        ),

                      if (showBackButton)
                        const SizedBox(width: 10),

                      Text(
                        title!,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4E342E),
                        ),
                      ),
                    ],
                  ),

                if (title != null)
                  const SizedBox(height: 20),

                if (showSearch)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const TextField(
                      decoration: InputDecoration(
                        icon: Icon(Icons.search),
                        hintText: "Search...",
                        border: InputBorder.none,
                      ),
                    ),
                  ),

                if (showSearch)
                  const SizedBox(height: 20),

                Expanded(child: child),
              ],
            ),
          ),
        ),
      ),

      // 🔥 ✅ CHATBOT BUTTON (ADDED)
      floatingActionButton: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ChatbotScreen(userId: 17),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Colors.orange, Colors.deepOrange],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.orange.withOpacity(0.4),
                blurRadius: 12,
                spreadRadius: 2,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.chat_bubble_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}