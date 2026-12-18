import 'package:flutter/material.dart';
import 'api_config.dart';

class ShelterHomeScreen extends StatelessWidget {
  final Map<String, dynamic>? userData;

  const ShelterHomeScreen({super.key, this.userData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Shelter Dashboard"),
        backgroundColor: Colors.brown,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// 👤 USER INFO
            Text(
              "Welcome, ${userData?["username"] ?? "Shelter"} 👋",
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text("Email: ${userData?["email"] ?? "-"}"),
            Text("Role: ${userData?["role"] ?? "-"}"),

            const SizedBox(height: 30),

            /// 📦 SAMPLE FEATURES
            const Text(
              "Quick Actions",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.brown,
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Add Pet Clicked")),
                );
              },
              child: const Text("Add Pet"),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.brown,
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("View Requests Clicked")),
                );
              },
              child: const Text("View Adoption Requests"),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.brown,
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Manage Pets Clicked")),
                );
              },
              child: const Text("Manage Pets"),
            ),

            const Spacer(),

            /// 🚪 LOGOUT
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: () {
                  Navigator.pop(context); // simple logout
                },
                child: const Text("Logout"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}