import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../api_config.dart';


class EditShelterProfileScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const EditShelterProfileScreen({super.key, this.userData});

  @override
  State<EditShelterProfileScreen> createState() =>
      _EditShelterProfileScreenState();
}

class _EditShelterProfileScreenState
    extends State<EditShelterProfileScreen> {

  late TextEditingController nameController;
  late TextEditingController cityController;
  late TextEditingController contactController;
  late TextEditingController capacityController;
  late TextEditingController slotsController;
  late TextEditingController priceController;

  @override
  void initState() {
    super.initState();

    nameController =
        TextEditingController(text: widget.userData?['shelter_name']);
    cityController =
        TextEditingController(text: widget.userData?['city']);
    contactController =
        TextEditingController(text: widget.userData?['contact'].toString());
    capacityController =
        TextEditingController(text: widget.userData?['capacity'].toString());
    slotsController =
        TextEditingController(text: widget.userData?['available_slot_count'].toString());
    priceController =
        TextEditingController(text: widget.userData?['price'].toString());
  }

  Future<void> updateProfile() async {
    final shelterId = widget.userData?['shelter_id'];

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/api/update-shelter/$shelterId/'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "shelter_name": nameController.text,
        "city": cityController.text,
        "contact": contactController.text,
        "capacity": int.parse(capacityController.text),
        "available_slot_count": int.parse(slotsController.text),
        "price": priceController.text,
      }),
    );

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile Updated")),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Update Failed")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Profile")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: "Shelter Name")),
            TextField(controller: cityController, decoration: const InputDecoration(labelText: "City")),
            TextField(controller: contactController, decoration: const InputDecoration(labelText: "Contact")),
            TextField(controller: capacityController, decoration: const InputDecoration(labelText: "Capacity")),
            TextField(controller: slotsController, decoration: const InputDecoration(labelText: "Available Slots")),
            TextField(controller: priceController, decoration: const InputDecoration(labelText: "Price")),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: updateProfile,
              child: const Text("Save Changes"),
            )
          ],
        ),
      ),
    );
  }
}