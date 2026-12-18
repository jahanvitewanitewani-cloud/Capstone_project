import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // 🔥 IMPORTANT
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../api_config.dart';

import 'shelter_base_layout.dart';
import 'shelter_navigation_screen.dart';

class ShelterDetailsFormScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const ShelterDetailsFormScreen({super.key, this.userData});

  @override
  State<ShelterDetailsFormScreen> createState() =>
      _ShelterDetailsFormScreenState();
}

class _ShelterDetailsFormScreenState
    extends State<ShelterDetailsFormScreen> {

  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final contactController = TextEditingController();
  final capacityController = TextEditingController();
  final priceController = TextEditingController();

  final address1Controller = TextEditingController();
  final address2Controller = TextEditingController(); // ✅ NEW
  final landmarkController = TextEditingController(); // ✅ NEW
  final areaController = TextEditingController();     // ✅ NEW
  final cityController = TextEditingController();
  final pincodeController = TextEditingController();

  bool isLoading = false;

  Future<void> submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/api/create-shelter/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": widget.userData?["id"],

          "shelter_name": nameController.text.trim(),
          "contact": int.parse(contactController.text.trim()),
          "capacity": int.parse(capacityController.text.trim()),
          "price": double.tryParse(priceController.text.trim()) ?? 0,

          "address1": address1Controller.text.trim(),
          "address2": address2Controller.text.trim(),
          "landmark": landmarkController.text.trim(),
          "area": areaController.text.trim(),
          "city": cityController.text.trim(),
          "pincode": pincodeController.text.trim(),
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ShelterNavigationScreen(
              userData: widget.userData,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Error")),
        );
      }

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Server error")),
      );
    }

    setState(() => isLoading = false);
  }

  Widget field(
      TextEditingController controller,
      String label, {
        TextInputType keyboardType = TextInputType.text,
        List<TextInputFormatter>? inputFormatters,
        String? Function(String?)? validator,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters, // 🔥 KEY
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ShelterBaseLayout(
      userData: widget.userData,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [

              const SizedBox(height: 20),

              // 🔹 Name
              field(
                nameController,
                "Shelter Name",
                validator: (value) =>
                value!.isEmpty ? "Required" : null,
              ),

              // 🔥 PHONE (ONLY 10 DIGITS, NUMBERS ONLY)
              field(
                contactController,
                "Contact",
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Required";
                  }
                  if (value.length != 10) {
                    return "Must be 10 digits";
                  }
                  return null;
                },
              ),

              // 🔹 Capacity
              field(
                capacityController,
                "Capacity",
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                validator: (value) =>
                value!.isEmpty ? "Required" : null,
              ),

              // 🔹 Price
              field(
                priceController,
                "Price per Day",
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Required";
                  }
                  if (double.tryParse(value) == null) {
                    return "Enter valid price";
                  }
                  return null;
                },
              ),

              // 🔹 Address Fields
              field(
                address1Controller,
                "Address Line 1",
                validator: (value) =>
                value!.isEmpty ? "Required" : null,
              ),

              field(address2Controller, "Address Line 2"),
              field(landmarkController, "Landmark"),
              field(areaController, "Area"),

              field(
                cityController,
                "City",
                validator: (value) =>
                value!.isEmpty ? "Required" : null,
              ),

              // 🔥 PINCODE (6 DIGITS ONLY)
              field(
                pincodeController,
                "Pincode",
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Required";
                  }
                  if (value.length != 6) {
                    return "Must be 6 digits";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : submitForm,
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Submit"),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}