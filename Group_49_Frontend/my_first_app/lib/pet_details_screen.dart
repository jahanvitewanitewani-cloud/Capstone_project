import 'package:flutter/material.dart';
import 'api_config.dart';

class PetDetailsScreen extends StatelessWidget {
final dynamic pet;

const PetDetailsScreen({super.key, required this.pet});

@override
Widget build(BuildContext context) {

final healthRecords = pet["health_records"] ?? [];

return Scaffold(
backgroundColor: const Color(0xFFF5EDE6),

appBar: AppBar(
backgroundColor: const Color(0xFF5D4037),
title: Text(pet["pet_name"]),
),

body: SingleChildScrollView(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [

/// IMAGE
Image.network(
pet["pet_image"] ?? "",
height: 250,
width: double.infinity,
fit: BoxFit.cover,
),

Padding(
padding: const EdgeInsets.all(20),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [

const Text(
"Pet Information",
style: TextStyle(
fontSize: 20,
fontWeight: FontWeight.bold,
),
),

const SizedBox(height: 10),

detailRow("Breed", pet["breed"]),
detailRow("Age", "${pet["age"]} yrs"),
detailRow("Weight", "${pet["weight"]} kg"),
detailRow("Gender", pet["gender"]),

const SizedBox(height: 25),

const Text(
"Health Records",
style: TextStyle(
fontSize: 20,
fontWeight: FontWeight.bold,
),
),

const SizedBox(height: 10),

healthRecords.isEmpty
? const Text("No health records available")
    : Column(
children: healthRecords.map<Widget>((record) {
return healthCard(record);
}).toList(),
),
],
),
)
],
),
),
);
}

Widget healthCard(dynamic record) {
return Container(
margin: const EdgeInsets.only(bottom: 15),
padding: const EdgeInsets.all(15),
decoration: BoxDecoration(
color: Colors.white,
borderRadius: BorderRadius.circular(15),
border: Border.all(color: Colors.brown.shade200),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [

if (record["disease"] != null)
detailRow("Disease", record["disease"]),

if (record["allergies"] != null)
detailRow("Allergies", record["allergies"]),

if (record["medicine"] != null)
detailRow("Medicine", record["medicine"]),

if (record["vaccine_name"] != null)
detailRow("Vaccine", record["vaccine_name"]),

if (record["last_vaccination"] != null)
detailRow("Last Vaccination",
record["last_vaccination"].toString()),

if (record["next_vaccination"] != null)
detailRow("Next Vaccination",
record["next_vaccination"].toString()),
],
),
);
}

Widget detailRow(String title, String value) {
return Padding(
padding: const EdgeInsets.symmetric(vertical: 4),
child: Text(
"$title : $value",
style: const TextStyle(fontSize: 15),
),
);
}
}

