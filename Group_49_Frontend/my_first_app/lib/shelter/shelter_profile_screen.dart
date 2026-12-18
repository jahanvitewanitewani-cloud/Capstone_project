import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../api_config.dart';

class ShelterProfileScreen extends StatefulWidget {
  final int userId;

  const ShelterProfileScreen({super.key, required this.userId});

  @override
  State<ShelterProfileScreen> createState() => _ShelterProfileScreenState();
}

class _ShelterProfileScreenState extends State<ShelterProfileScreen> {
  Map<String, dynamic>? userData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchShelterData();
  }

  Future<void> fetchShelterData() async {
    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/api/shelter-profile/${widget.userId}/"),
      );

      print("API RESPONSE: ${response.body}");

      if (response.statusCode == 200) {
        setState(() {
          userData = jsonDecode(response.body);
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      print("ERROR: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    /// 🔄 Loading State
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    /// ❌ No Data
    if (userData == null || userData!['error'] != null) {
      return const Scaffold(
        body: Center(child: Text("Shelter data not found")),
      );
    }

    return Scaffold(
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
        child: Column(
          children: [
            const SizedBox(height: 40),

            /// 🏷️ Shelter Name
            Text(
              userData!['shelter_name'] ?? "Shelter Profile",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.brown,
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    /// 🏠 Avatar
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.brown.shade200,
                      ),
                      child: const Icon(
                        Icons.home,
                        size: 45,
                        color: Colors.brown,
                      ),
                    ),

                    const SizedBox(height: 25),

                    /// 📄 Info Card
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.brown.shade50.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 10,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          buildRow(Icons.location_city, "City", userData!['city']),
                          buildRow(Icons.home_work, "Capacity", userData!['capacity']),
                          buildRow(Icons.event_seat, "Slots", userData!['available_slot_count']),
                          buildRow(Icons.currency_rupee, "Price", userData!['price']),
                          buildRow(Icons.phone, "Contact", userData!['contact']),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔹 Row Widget
  Widget buildRow(IconData icon, String title, dynamic value) {
    String displayValue =
    (value == null || value.toString() == "null" || value.toString().isEmpty)
        ? "Not Provided"
        : value.toString();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: Colors.brown.shade700),
          const SizedBox(width: 12),

          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),

          Text(
            displayValue,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}