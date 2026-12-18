import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'api_config.dart';

class PaymentScreen extends StatefulWidget {
  final int bookingId;
  final int amount;
  final String startDate;
  final String endDate;
  final int pricePerDay;

  /// ✅ ADD USER DATA
  final Map<String, dynamic>? userData;

  const PaymentScreen({
    super.key,
    required this.bookingId,
    required this.amount,
    required this.startDate,
    required this.endDate,
    required this.pricePerDay,
    this.userData, // ✅ REQUIRED

  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String selectedMethod = "UPI";
  bool isLoading = false;

  late Razorpay _razorpay;

  @override
  void initState() {
    super.initState();

    _razorpay = Razorpay();

    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  int get totalDays {
    final start = DateTime.parse(widget.startDate);
    final end = DateTime.parse(widget.endDate);
    return end.difference(start).inDays + 1;
  }

  /// =========================
  /// OPEN RAZORPAY
  /// =========================
  void openRazorpay() {
    setState(() => isLoading = true);

    String? contact = widget.userData?['phone'] ?? '9999999999';
    String? email = widget.userData?['email'] ?? 'test@example.com';

    var options = {
      'key': 'rzp_test_PvM4GxK9MYlCUc',

      /// 🔥 amount in paisa
      'amount': widget.amount * 100,

      'name': 'HappyPaws',
      'description': 'Pet Boarding Payment',

      'prefill': {
        'contact': contact,
        'email': email,
      },

      /// ✅ ENABLE METHODS BASED ON SELECTION
      'method': {
        'upi': selectedMethod == "UPI",
        'card': selectedMethod == "Card",
        'netbanking': selectedMethod == "Net Banking",
      },

      'external': {
        'wallets': ['paytm']
      }
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint("Razorpay error: $e");
    }
  }

  /// =========================
  /// SUCCESS
  /// =========================
  void handlePaymentSuccess(PaymentSuccessResponse response) async {
    print("✅ PAYMENT SUCCESS CALLED");
    print("FULL USER DATA: ${widget.userData}");
    print("SENDING USER ID: ${widget.userData?['user_id'] ?? widget.userData?['id']}");

    try {
      final res = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/api/make-pay/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "request_id": widget.bookingId,

          /// ✅ FIXED USER ID (handles both cases)
          "user_id": widget.userData?['user_id'] ?? widget.userData?['id'],

          "amount": widget.amount,
          "payment_mode": "online",
          "payment_status": "completed",
        }),
      );

      print("✅ RESPONSE: ${res.statusCode}");
      print("✅ BODY: ${res.body}");

      /// ✅ STOP LOADING HERE
      setState(() => isLoading = false);

      if (res.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Payment Successful 🎉")),
        );

        Navigator.pop(context); // or go to success screen
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Payment saved failed ❌")),
        );
      }

    } catch (e) {
      setState(() => isLoading = false);
      print("❌ ERROR: $e");
    }
  }

  /// =========================
  /// FAILED
  /// =========================
  void handlePaymentError(PaymentFailureResponse response) {
    print("✅ PAYMENT SUCCESS CALLED");
    setState(() => isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Payment Failed ❌ ${response.message}"),
      ),
    );
  }

  /// =========================
  /// WALLET
  /// =========================
  void handleExternalWallet(ExternalWalletResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Wallet: ${response.walletName}")),
    );
  }

  /// =========================
  /// PAYMENT TILE
  /// =========================
  Widget paymentTile(String method, IconData icon) {
    return GestureDetector(
      onTap: () => setState(() => selectedMethod = method),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selectedMethod == method
              ? Colors.brown.shade50
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selectedMethod == method
                ? Colors.brown
                : Colors.grey.shade300,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.brown),
            const SizedBox(width: 10),
            Expanded(child: Text(method)),
            if (selectedMethod == method)
              const Icon(Icons.check_circle, color: Colors.green)
          ],
        ),
      ),
    );
  }

  /// =========================
  /// UI
  /// =========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Payment")),
      backgroundColor: Colors.grey.shade100,

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            /// BOOKING DETAILS
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Booking Details",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  Text("From: ${widget.startDate}"),
                  Text("To: ${widget.endDate}"),
                  Text("Days: $totalDays"),
                  const Divider(),
                  Text("Price/Day: ₹${widget.pricePerDay}"),
                  Text(
                    "Total: ₹${widget.amount}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.brown,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// METHODS
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Select Payment Method",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 10),

            paymentTile("UPI", Icons.account_balance_wallet),
            paymentTile("Card", Icons.credit_card),
            paymentTile("Net Banking", Icons.account_balance),

            const Spacer(),

            /// PAY BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.brown,
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: isLoading ? null : openRazorpay,
                child: isLoading
                    ? const CircularProgressIndicator(
                    color: Colors.white)
                    : const Text(
                  "Pay Now",
                  style:
                  TextStyle(color: Colors.white),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}