import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../api_config.dart';

class ShelterPetsScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const ShelterPetsScreen({super.key, this.userData});

  @override
  State<ShelterPetsScreen> createState() => _ShelterPetsScreenState();
}

class _ShelterPetsScreenState extends State<ShelterPetsScreen> {
  List pets = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchPets();
  }

  Future<void> fetchPets() async {
    try {
      final shelterId = widget.userData?['shelter_id'];
      if (shelterId == null) {
        setState(() => isLoading = false);
        return;
      }
      final url =
          "${ApiConfig.baseUrl}/api/current-shelter-pets/$shelterId/pets/";
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        setState(() {
          pets = json.decode(response.body);
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint("Exception: $e");
    }
  }

  Future<void> refreshPets() async {
    setState(() => isLoading = true);
    await fetchPets();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5EFEA),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// ── HEADER ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Shelter Pets 🐾",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF3E2723),
                        ),
                      ),
                      Text(
                        isLoading
                            ? "Loading..."
                            : "${pets.length} currently boarded",
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.brown.shade400,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: refreshPets,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.brown.shade100,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.refresh,
                          color: Colors.brown, size: 22),
                    ),
                  ),
                ],
              ),
            ),

            /// ── BODY ──
            Expanded(
              child: isLoading
                  ? const Center(
                child:
                CircularProgressIndicator(color: Colors.brown),
              )
                  : pets.isEmpty
                  ? _emptyState()
                  : RefreshIndicator(
                onRefresh: refreshPets,
                color: Colors.brown,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: pets.length,
                  itemBuilder: (context, index) {
                    return _petCard(pets[index]);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _petCard(Map pet) {
    final bool isMale =
        pet['gender']?.toString().toLowerCase() == 'male';
    final String imageUrl =
        pet['image'] ?? "https://via.placeholder.com/150";

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      height: 130,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [

          /// ── IMAGE ──
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(22),
            ),
            child: Image.network(
              imageUrl,
              width: 120,
              height: 130,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 120,
                height: 130,
                color: Colors.brown.shade50,
                child: const Icon(Icons.pets,
                    color: Colors.brown, size: 40),
              ),
            ),
          ),

          /// ── DETAILS ──
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [

                  /// NAME + GENDER
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          pet['pet_name'] ?? "No Name",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                            color: Color(0xFF3E2723),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: isMale
                              ? Colors.blue.shade50
                              : Colors.pink.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isMale ? Icons.male : Icons.female,
                          color:
                          isMale ? Colors.blue : Colors.pink,
                          size: 16,
                        ),
                      ),
                    ],
                  ),

                  /// BREED
                  Text(
                    pet['breed'] ?? "Unknown breed",
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  /// CHIPS ROW
                  Row(
                    children: [
                      _chip(
                        "${pet['age'] ?? '?'} yrs",
                        Icons.cake_outlined,
                        Colors.orange.shade700,
                        Colors.orange.shade50,
                      ),
                      const SizedBox(width: 8),
                      _chip(
                        "Boarded",
                        Icons.home_outlined,
                        Colors.green.shade700,
                        Colors.green.shade50,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(
      String label, IconData icon, Color color, Color bg) {
    return Container(
      padding:
      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.brown.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.pets,
                size: 60, color: Colors.brown.shade200),
          ),
          const SizedBox(height: 20),
          const Text(
            "No pets currently boarded",
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF3E2723),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Approved bookings will appear here",
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: refreshPets,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text("Refresh"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.brown,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(
                  horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}