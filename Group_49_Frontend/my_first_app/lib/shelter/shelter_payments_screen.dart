import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../api_config.dart';

class ShelterPaymentsScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const ShelterPaymentsScreen({super.key, this.userData});

  @override
  State<ShelterPaymentsScreen> createState() => _ShelterPaymentsScreenState();
}

class _ShelterPaymentsScreenState extends State<ShelterPaymentsScreen> {
  List<dynamic> payments = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchPayments();
  }

  Future<void> fetchPayments() async {
    try {
      final shelterId = widget.userData?['shelter_id'];

      // Call API that filters by shelter_id
      final response = await http.get(
          Uri.parse(
              '${ApiConfig.baseUrl}/api/shelter-payments/?shelter_id=$shelterId')
      );

      if (response.statusCode == 200) {
        setState(() {
          payments = jsonDecode(response.body);
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load payments');
      }
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching payments: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    double totalAmount = 0;
    for (var p in payments) {
      totalAmount += double.tryParse(p["amount"].toString()) ?? 0;
    }

    return Column(
      children: [

        /// 🔥 TITLE
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            "Payments",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF4E342E),
            ),
          ),
        ),

        /// 💰 TOTAL EARNINGS CARD
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF6D4C41),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Total Earnings",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                Text(
                  "₹${totalAmount.toStringAsFixed(2)}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        /// 📋 PAYMENT LIST
        Expanded(
          child: payments.isEmpty
              ? const Center(child: Text("No payments received yet."))
              : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: payments.length,
            itemBuilder: (context, index) {
              final payment = payments[index];

              Color statusColor =
              payment["payment_status"] == "completed"
                  ? Colors.green
                  : Colors.orange;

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

                      /// 💰 ICON
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: statusColor.withOpacity(0.2),
                        child: Icon(
                          Icons.currency_rupee,
                          color: statusColor,
                        ),
                      ),

                      const SizedBox(width: 12),

                      /// 📄 DETAILS
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            /// 🐶 PET NAME
                            Text(
                              payment['pet_name'] ?? "Pet",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),

                            Text("User: ${payment['user_name']}"),
                            Text("Mode: ${payment['payment_mode']}"),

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
                                payment["payment_status"].toUpperCase(),
                                style: TextStyle(
                                  color: statusColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            const SizedBox(height: 4),

                            /// 📅 DATE
                            Text(
                              DateTime.parse(payment['payment_date'])
                                  .toLocal()
                                  .toString()
                                  .split(' ')[0],
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),

                      /// 💰 AMOUNT
                      Text(
                        "₹${payment['amount']}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.green,
                        ),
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