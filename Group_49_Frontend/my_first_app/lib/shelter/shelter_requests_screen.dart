import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../api_config.dart';


class ShelterRequestsScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const ShelterRequestsScreen({super.key, this.userData});

  @override
  State<ShelterRequestsScreen> createState() =>
      _ShelterRequestsScreenState();
}

class _ShelterRequestsScreenState
    extends State<ShelterRequestsScreen> {

  List requests = [];
  bool isLoading = true;

  String selectedFilter = "all";

  @override
  void initState() {
    super.initState();
    fetchRequests();
  }

  // 🔥 FETCH REQUESTS
  Future<void> fetchRequests() async {
    try {
      final shelterId = widget.userData?["shelter_id"];

      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/api/shelter-requests/$shelterId/"),
      );

      if (response.statusCode == 200) {
        setState(() {
          requests = jsonDecode(response.body);
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  // 🔥 UPDATE STATUS
  Future<void> updateStatus(int requestId, String status) async {
    try {
      await http.post(
        Uri.parse("${ApiConfig.baseUrl}/api/update-request-status/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "request_id": requestId,
          "status": status,
        }),
      );

      fetchRequests();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error updating status")),
      );
    }
  }

  // 🔍 FILTER LOGIC
  List get filteredRequests {
    if (selectedFilter == "all") return requests;
    return requests.where((r) => r["status"] == selectedFilter).toList();
  }

  // 📅 DATE FORMAT
  String formatDate(String date) {
    final d = DateTime.parse(date);
    return "${d.day}-${d.month}-${d.year}";
  }

  // 🔘 FILTER BUTTON
  Widget filterButton(String status) {
    return ChoiceChip(
      label: Text(status.toUpperCase()),
      selected: selectedFilter == status,
      onSelected: (_) {
        setState(() {
          selectedFilter = status;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [

        /// 🔥 TITLE
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            "Boarding Requests",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF4E342E),
            ),
          ),
        ),

        /// 🔍 FILTERS
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              const SizedBox(width: 10),
              filterButton("all"),
              const SizedBox(width: 8),
              filterButton("pending"),
              const SizedBox(width: 8),
              filterButton("approved"),
              const SizedBox(width: 8),
              filterButton("cancelled"),
            ],
          ),
        ),

        const SizedBox(height: 10),

        /// 📋 LIST
        Expanded(
          child: filteredRequests.isEmpty
              ? const Center(child: Text("No requests found"))
              : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredRequests.length,
            itemBuilder: (context, index) {

              final req = filteredRequests[index];

              Color statusColor;
              if (req["status"] == "approved") {
                statusColor = Colors.green;
              } else if (req["status"] == "cancelled") {
                statusColor = Colors.red;
              } else {
                statusColor = Colors.orange;
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                    )
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [

                      /// 🐶 PET IMAGE
                      CircleAvatar(
                        radius: 28,
                        backgroundImage: req["pet_image"] != null
                            ? NetworkImage(req["pet_image"])
                            : const NetworkImage(
                            "https://via.placeholder.com/150"),
                      ),

                      const SizedBox(width: 12),

                      /// 📄 DETAILS
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              req["pet_name"] ?? "Pet",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text("User: ${req["user_name"]}"),
                            Text("From: ${formatDate(req["start_date"])}"),
                            Text("To: ${formatDate(req["end_date"])}"),

                            const SizedBox(height: 6),

                            /// 🎨 STATUS BADGE
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                req["status"].toUpperCase(),
                                style: TextStyle(
                                  color: statusColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      /// 🔘 ACTIONS
                      if (req["status"] == "pending")
                        Column(
                          children: [
                            ElevatedButton(
                              onPressed: () =>
                                  updateStatus(req["request_id"], "approved"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                minimumSize: const Size(80, 36),
                              ),
                              child: const Text("Approve"),
                            ),
                            const SizedBox(height: 6),
                            ElevatedButton(
                              onPressed: () =>
                                  updateStatus(req["request_id"], "cancelled"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                minimumSize: const Size(80, 36),
                              ),
                              child: const Text("Reject"),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}