import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'base_layout.dart';
import 'pet_health_form.dart';

class AddPetScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const AddPetScreen({
    super.key,
    required this.userData,
  });

  @override
  State<AddPetScreen> createState() => _AddPetScreenState();
}

class _AddPetScreenState extends State<AddPetScreen> {

  final nameController = TextEditingController();
  final breedController = TextEditingController();
  final ageController = TextEditingController();
  final weightController = TextEditingController();

  String gender = "male";
  File? imageFile;
  bool isLoading = false;

  /// SUCCESS DIALOG
  void showSuccessDialog(int petId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              const Icon(Icons.check_circle,
                  color: Colors.green, size: 70),

              const SizedBox(height: 15),

              const Text(
                "Pet Added Successfully!",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                "Would you like to add additional health details?",
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceEvenly,
                children: [

                  /// LATER BUTTON
                  OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context, true);
                    },
                    child: const Text("Later"),
                  ),

                  /// ADD DETAILS BUTTON
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                      const Color(0xFF5D4037),
                    ),
                    onPressed: () {
                      Navigator.pop(context);

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              PetHealthFormScreen(
                                  petId: petId),
                        ),
                      ).then((value) {
                        if (value == true) {
                          Navigator.pop(context, true);
                        }
                      });
                    },
                    child: const Text("Add Details"),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  /// PICK IMAGE
  Future<void> pickImage() async {
    final picked =
    await ImagePicker().pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        imageFile = File(picked.path);
      });
    }
  }

  /// ADD PET API (NO TOKEN)
  Future<void> addPet() async {

    if (imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select pet image")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {

      var request = http.MultipartRequest(
        'POST',
        Uri.parse("${ApiConfig.baseUrl}/api/add-pet/"),
      );

      /// ✅ ADD USER ID BACK
      request.fields['user_id'] =
          widget.userData["id"].toString();

      request.fields['pet_name'] =
          nameController.text.trim();
      request.fields['breed'] =
          breedController.text.trim();
      request.fields['age'] =
          ageController.text.trim();
      request.fields['weight'] =
          weightController.text.trim();
      request.fields['gender'] = gender;

      request.files.add(
        await http.MultipartFile.fromPath(
          'pet_image',
          imageFile!.path,
        ),
      );

      var response = await request.send();
      var respStr =
      await response.stream.bytesToString();

      if (!mounted) return;

      if (response.statusCode == 200) {

        final data = jsonDecode(respStr);

        int petId = data["pet_id"];

        showSuccessDialog(petId);

      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("Failed to add pet")),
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
      title: "Add Pet",
      showBackButton: true,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            GestureDetector(
              onTap: pickImage,
              child: CircleAvatar(
                radius: 60,
                backgroundColor: Colors.grey[300],
                backgroundImage: imageFile != null
                    ? FileImage(imageFile!)
                    : null,
                child: imageFile == null
                    ? const Icon(Icons.add_a_photo,
                    size: 40)
                    : null,
              ),
            ),

            const SizedBox(height: 25),

            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                  labelText: "Pet Name"),
            ),

            TextField(
              controller: breedController,
              decoration:
              const InputDecoration(labelText: "Breed"),
            ),

            TextField(
              controller: ageController,
              keyboardType: TextInputType.number,
              decoration:
              const InputDecoration(labelText: "Age"),
            ),

            TextField(
              controller: weightController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: "Weight"),
            ),

            const SizedBox(height: 15),

            DropdownButtonFormField<String>(
              value: gender,
              items: const [
                DropdownMenuItem(
                    value: "male",
                    child: Text("Male")),
                DropdownMenuItem(
                    value: "female",
                    child: Text("Female")),
              ],
              onChanged: (value) {
                setState(() {
                  gender = value!;
                });
              },
              decoration: const InputDecoration(
                  labelText: "Gender"),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : addPet,
                child: isLoading
                    ? const CircularProgressIndicator(
                  color: Colors.white,
                )
                    : const Text("Add Pet"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}