import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'payment_screen.dart';
import 'base_layout.dart';

class NotificationModel {
  final int bookingId;
  final String message;
  final String status;
  final String notifType; // ✅ NEW: "approval" or "payment"
  final int? amount;
  final String startDate;
  final String endDate;
  final int? pricePerDay;
  final String shelterName;

  NotificationModel({
    required this.bookingId,
    required this.message,
    required this.status,
    required this.notifType,
    required this.amount,
    required this.startDate,
    required this.endDate,
    required this.pricePerDay,
    required this.shelterName,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      bookingId: json['booking_id'],
      message: json['message'],
      status: json['status'],
      notifType: json['notif_type'] ?? 'approval',
      amount: json['amount'] != null ? (json['amount'] as num).toInt() : null,
      startDate: json['start_date'],
      endDate: json['end_date'],
      pricePerDay: json['price_per_day'] != null
          ? (json['price_per_day'] as num).toInt()
          : null,
      shelterName: json['shelter_name'] ?? "Unknown Shelter",
    );
  }
}

class NotificationScreen extends StatefulWidget {
  final int userId;
  final Map<String, dynamic> userData;

  const NotificationScreen({
    super.key,
    required this.userId,
    required this.userData,
  });

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  List<NotificationModel> notifications = [];
  bool isLoading = true;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    fetchNotifications();
    timer = Timer.periodic(const Duration(seconds: 5), (t) {
      fetchNotifications();
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> fetchNotifications() async {
    try {
      final res = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/api/user-notifications/${widget.userId}/"),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          notifications = (data as List)
              .map((e) => NotificationModel.fromJson(e))
              .toList();
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("Error: $e");
      setState(() => isLoading = false);
    }
  }

  /// ✅ CANCEL BOOKING
  Future<void> cancelBooking(int bookingId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Cancel Booking"),
        content: const Text("Are you sure you want to cancel this booking?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("No"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              "Yes, Cancel",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final res = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/api/cancel-booking/$bookingId/"),
      );
      if (res.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Booking cancelled"),
            backgroundColor: Colors.red,
          ),
        );
        fetchNotifications(); // ✅ refresh list
      } else {
        final err = jsonDecode(res.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(err['error'] ?? "Failed to cancel")),
        );
      }
    } catch (e) {
      debugPrint("Cancel error: $e");
    }
  }

  /// ✅ ICON + COLOR based on type
  Widget _notifIcon(String type) {
    if (type == "payment") {
      return const CircleAvatar(
        backgroundColor: Color(0xFFE8F5E9),
        child: Icon(Icons.payment, color: Colors.green),
      );
    }
    return const CircleAvatar(
      backgroundColor: Color(0xFFFFF3E0),
      child: Icon(Icons.home, color: Colors.brown),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BaseLayout(
      userData: widget.userData,
      title: "Notifications",
      showBackButton: true,
      child: isLoading
          ? const Center(child: CircularProgressIndicator())
          : notifications.isEmpty
          ? const Center(child: Text("No notifications yet"))
          : RefreshIndicator(
        onRefresh: fetchNotifications,
        child: ListView.builder(
          itemCount: notifications.length,
          itemBuilder: (context, index) {
            final n = notifications[index];

            return Container(
              margin: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 6),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  // ✅ green border for payment, brown for approval
                  color: n.notifType == "payment"
                      ? Colors.green.shade200
                      : Colors.brown.shade100,
                ),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 6,
                    color: Colors.black.withOpacity(0.07),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  /// ── TOP ROW: icon + message + cancel ──
                  Row(
                    children: [
                      _notifIcon(n.notifType),
                      const SizedBox(width: 10),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            /// ✅ LABEL CHIP
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: n.notifType == "payment"
                                    ? Colors.green.shade50
                                    : Colors.brown.shade50,
                                borderRadius:
                                BorderRadius.circular(20),
                              ),
                              child: Text(
                                n.notifType == "payment"
                                    ? "💳 Payment"
                                    : "🏠 Booking Approved",
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: n.notifType == "payment"
                                      ? Colors.green.shade700
                                      : Colors.brown.shade700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),

                            /// MESSAGE
                            Text(
                              n.message,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),

                      /// ✅ CANCEL BUTTON (only for approved)
                      if (n.status == "approved")
                        IconButton(
                          tooltip: "Cancel Booking",
                          icon: const Icon(Icons.cancel,
                              color: Colors.red),
                          onPressed: () =>
                              cancelBooking(n.bookingId),
                        ),
                    ],
                  ),

                  const Divider(height: 16),

                  /// ── DETAILS ROW ──
                  Row(
                    children: [
                      const Icon(Icons.store,
                          size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        n.shelterName,
                        style: const TextStyle(
                            fontSize: 13, color: Colors.grey),
                      ),
                      const Spacer(),
                      const Icon(Icons.currency_rupee,
                          size: 14, color: Colors.grey),
                      Text(
                        "${n.amount ?? 0}",
                        style: const TextStyle(
                            fontSize: 13, color: Colors.grey),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  /// ── ACTION BUTTON ──
                  if (n.status == "approved")
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.payment, size: 16),
                        label: const Text("Pay Now"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5D4037),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PaymentScreen(
                                bookingId: n.bookingId,
                                amount: n.amount ?? 0,
                                startDate: n.startDate,
                                endDate: n.endDate,
                                pricePerDay: n.pricePerDay ?? 0,
                                userData: widget.userData,
                              ),
                            ),
                          );
                        },
                      ),
                    )
                  else if (n.status == "paid")
                    Container(
                      width: double.infinity,
                      padding:
                      const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle,
                              color: Colors.green, size: 16),
                          SizedBox(width: 6),
                          Text(
                            "Payment Completed",
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}