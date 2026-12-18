import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'base_layout.dart';

class PetHealthFormScreen extends StatefulWidget {
  final int petId;

  const PetHealthFormScreen({
    super.key,
    required this.petId,
  });

  @override
  State<PetHealthFormScreen> createState() =>
      _PetHealthFormScreenState();
}

class _PetHealthFormScreenState
    extends State<PetHealthFormScreen> {

  final _formKey = GlobalKey<FormState>();

  final diseaseController = TextEditingController();
  final allergyController = TextEditingController();
  final medicineController = TextEditingController();
  final descriptionController = TextEditingController();
  final vaccineController = TextEditingController();
  final lastVaccinationController = TextEditingController();
  final nextVaccinationController = TextEditingController();

  bool isLoading = false;

  InputDecoration buildInputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.brown.shade50,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
    );
  }

  Future<void> submitHealthData() async {

    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {

      final response = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/api/add-pet-health/"),
        body: {
          "pet_id": widget.petId.toString(),
          "disease": diseaseController.text.trim(),
          "allergies": allergyController.text.trim(),
          "medicine": medicineController.text.trim(),
          "description": descriptionController.text.trim(),
          "vaccine_name": vaccineController.text.trim(),
          "last_vaccination": lastVaccinationController.text.trim(),
          "next_vaccination": nextVaccinationController.text.trim(),
        },
      );

      if (!mounted) return;

      if (response.statusCode == 200) {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Health record added successfully"),
          ),
        );

        Navigator.pop(context, true); // ✅ Return success

      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed: ${response.body}"),
          ),
        );
      }

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseLayout(
      title: "Add Health Details",
      showBackButton: true,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [

              buildField(diseaseController, "Disease"),
              const SizedBox(height: 15),

              buildField(allergyController, "Allergies"),
              const SizedBox(height: 15),

              buildField(medicineController, "Medicine"),
              const SizedBox(height: 15),

              buildField(vaccineController, "Vaccine Name"),
              const SizedBox(height: 15),

              buildField(lastVaccinationController,
                  "Last Vaccination (YYYY-MM-DD)"),
              const SizedBox(height: 15),

              buildField(nextVaccinationController,
                  "Next Vaccination (YYYY-MM-DD)"),
              const SizedBox(height: 15),

              buildField(descriptionController,
                  "Description", maxLines: 3),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5D4037),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(15),
                    ),
                  ),
                  onPressed:
                  isLoading ? null : submitHealthData,
                  child: isLoading
                      ? const CircularProgressIndicator(
                    color: Colors.white,
                  )
                      : const Text(
                    "Save Health Record",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildField(
      TextEditingController controller,
      String label,
      {int maxLines = 1}) {

    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return "Please enter $label";
        }
        return null;
      },
      decoration: buildInputDecoration(label),
    );
  }
}