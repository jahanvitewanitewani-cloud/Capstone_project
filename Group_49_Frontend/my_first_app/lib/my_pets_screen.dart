import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'base_layout.dart';
import 'add_pet_screen.dart';
import 'pet_details_screen.dart';

class MyPetsScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const MyPetsScreen({super.key, required this.userData});

  @override
  State<MyPetsScreen> createState() => _MyPetsScreenState();
}

class _MyPetsScreenState extends State<MyPetsScreen> {
  List pets = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchPets();
  }

  /// FETCH PETS
  Future<void> fetchPets() async {
    setState(() => isLoading = true);

    try {
      final response = await http.get(
        Uri.parse(
          "${ApiConfig.baseUrl}/api/my-pets/${widget.userData["id"]}/",
        ),
      );

      if (response.statusCode == 200) {
        setState(() {
          pets = jsonDecode(response.body);
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  /// OPEN ADD PET SCREEN
  Future<void> openAddPetScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddPetScreen(userData: widget.userData),
      ),
    );

    if (result == true) {
      fetchPets();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF5D4037),
        onPressed: openAddPetScreen,
        child: const Icon(Icons.add),
      ),
      body: BaseLayout(
        userData: widget.userData,
        title: "My Pets",
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : pets.isEmpty
            ? const Center(
          child: Text(
            "No pets added yet 🐾",
            style: TextStyle(fontSize: 16),
          ),
        )
            : RefreshIndicator(
          onRefresh: fetchPets,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: pets.length,
            itemBuilder: (context, index) {
              final pet = pets[index];
              return buildPetCard(pet);
            },
          ),
        ),
      ),
    );
  }

  /// PET CARD
  Widget buildPetCard(dynamic pet) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// PET IMAGE
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(20),
            ),
            child: Image.network(
              pet["pet_image"] ?? "",
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 180,
                  color: Colors.grey[300],
                  child: const Icon(Icons.pets, size: 50),
                );
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                /// PET NAME
                Text(
                  pet["pet_name"] ?? "",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5D4037),
                  ),
                ),

                const SizedBox(height: 10),

                /// BASIC INFO
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    infoChip(Icons.pets, pet["breed"] ?? ""),
                    infoChip(Icons.cake, "${pet["age"]} yrs"),
                    infoChip(Icons.monitor_weight, "${pet["weight"]} kg"),
                    infoChip(Icons.male, pet["gender"] ?? ""),
                  ],
                ),

                const SizedBox(height: 15),

                /// VIEW DETAILS BUTTON
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5D4037),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              PetDetailsScreen(pet: pet),
                        ),
                      );
                    },
                    child: const Text("View More Details"),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// INFO CHIP
  Widget infoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}