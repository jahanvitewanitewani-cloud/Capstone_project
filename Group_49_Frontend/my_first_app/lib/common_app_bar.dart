import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'add_pet_screen.dart';
import 'login_screen.dart';
import 'notification_screen.dart';
import 'api_config.dart';

class CommonAppBar extends StatefulWidget implements PreferredSizeWidget {
  final Map<String, dynamic>? userData;

  const CommonAppBar({
    super.key,
    this.userData,
  });

  @override
  State<CommonAppBar> createState() => _CommonAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _CommonAppBarState extends State<CommonAppBar> {
  int _notificationCount = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _fetchNotificationCount();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) {
      _fetchNotificationCount();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _fetchNotificationCount() async {
    if (widget.userData == null) return;
    try {
      final userId = widget.userData!['id'];
      final res = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/api/user-notifications/$userId/"),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as List;
        final count = data.where((n) => n['status'] == 'approved').length;
        if (mounted) setState(() => _notificationCount = count);
      }
    } catch (e) {
      debugPrint("Notification count error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFFFFF8F2),
      elevation: 0,
      centerTitle: false,

      leading: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.menu, color: Color(0xFF4E342E)),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
      ),

      title: Row(
        children: [
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              "HappyPaws",
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 22,
                color: Color(0xFF4E342E),
              ),
            ),
          ),
        ],
      ),

      actions: [

        /// 🔔 NOTIFICATION ICON WITH BADGE
        Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.notifications, color: Color(0xFF4E342E)),
              onPressed: () async {
                if (widget.userData != null) {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => NotificationScreen(
                        userId: widget.userData!['id'],
                        userData: widget.userData!,
                      ),
                    ),
                  );
                  _fetchNotificationCount(); // ✅ refresh after returning
                }
              },
            ),
            if (_notificationCount > 0)
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  child: Text(
                    '$_notificationCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),

        /// ➕ ADD PET
        IconButton(
          icon: const Icon(Icons.add),
          onPressed: () {
            if (widget.userData != null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddPetScreen(userData: widget.userData!),
                ),
              );
            }
          },
        ),

        /// ⋮ MENU
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) {
            if (value == "logout") {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                    (route) => false,
              );
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: "logout", child: Text("Logout")),
          ],
        ),
      ],
    );
  }
}