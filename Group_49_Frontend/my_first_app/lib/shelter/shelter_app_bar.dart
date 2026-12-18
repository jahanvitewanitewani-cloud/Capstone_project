import 'package:flutter/material.dart';
import '../login_screen.dart';
import '../api_config.dart';

class ShelterAppBar extends StatelessWidget
    implements PreferredSizeWidget {

  const ShelterAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFFFFF8F2),
      elevation: 0,
      centerTitle: false,

      /// 🐾 APP NAME
      title: const Text(
        "HappyPaws",
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 22,
          color: Color(0xFF4E342E),
        ),
      ),

      actions: [

        /// ⋮ MENU (ONLY LOGOUT)
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: Color(0xFF4E342E)),
          onSelected: (value) {
            if (value == "logout") {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const LoginScreen(),
                ),
                    (route) => false,
              );
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: "logout",
              child: Text("Logout"),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Size get preferredSize =>
      const Size.fromHeight(kToolbarHeight);
}