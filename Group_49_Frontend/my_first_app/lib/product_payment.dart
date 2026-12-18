import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'cart.dart';
import 'base_layout.dart';
import 'common_app_bar.dart';

class ProductPaymentScreen extends StatefulWidget {
  final List<CartItem> cartItems;
  final Map<String, dynamic>? userData;

  const ProductPaymentScreen({
    super.key,
    required this.cartItems,
    this.userData,
  });

  @override
  State<ProductPaymentScreen> createState() => _ProductPaymentScreenState();
}

class _ProductPaymentScreenState extends State<ProductPaymentScreen>
    with WidgetsBindingObserver {
  late Razorpay _razorpay;
  String selectedMethod = "UPI";
  bool isLoading = false;

  double get totalAmount =>
      widget.cartItems.fold(0.0, (sum, item) => sum + (item.product.price * item.quantity));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initRazorpay();
  }

  void _initRazorpay() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, handleExternalWallet);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _razorpay.clear();
      _initRazorpay();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _razorpay.clear();
    super.dispose();
  }

  void openRazorpay() {
    setState(() => isLoading = true);

    String contact = widget.userData?['phone'] ?? '9999999999';
    String email = widget.userData?['email'] ?? 'test@example.com';

    var options = {
      'key': 'rzp_test_PvM4GxK9MYlCUc',
      'amount': (totalAmount * 100).toInt(),
      'name': 'HappyPaws',
      'description': 'Product Payment',
      'prefill': {'contact': contact, 'email': email},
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

  void handlePaymentSuccess(PaymentSuccessResponse paymentResponse) async {
    debugPrint("✅ PAYMENT SUCCESS CALLBACK FIRED");
    debugPrint("Payment ID: ${paymentResponse.paymentId}");
    debugPrint("User Data: ${widget.userData}");

    if (!mounted) return;
    setState(() => isLoading = true);

    try {
      final userId =
          widget.userData?['user_id'] ??
              widget.userData?['id'] ??
              widget.userData?['user']?['id'];

      debugPrint("Extracted User ID: $userId");

      if (userId == null) {
        throw Exception("User not logged in");
      }

      final apiResponse = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/api/create-order/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": int.tryParse(userId.toString()) ?? userId,
          "payment_id": paymentResponse.paymentId,
          "items": widget.cartItems.map((e) => {
            "product_id": e.product.id,
            "quantity": e.quantity,
            "unit_price": e.product.price,
          }).toList()
        }),
      );

      debugPrint("STATUS: ${apiResponse.statusCode}");
      debugPrint("BODY: ${apiResponse.body}");

      if (!mounted) return;
      setState(() => isLoading = false);

      if (apiResponse.statusCode == 201 || apiResponse.statusCode == 200) {
        Cart.items.clear();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Order placed successfully ✅")),
        );

        Navigator.popUntil(context, (route) => route.isFirst);
      } else {
        debugPrint("Order failed: ${apiResponse.body}");

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Order failed: ${apiResponse.body}")),
        );
      }
    } catch (e) {
      debugPrint("Error during order creation: $e");

      if (!mounted) return;
      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Something went wrong: $e")),
      );
    }
  }

  void handlePaymentError(PaymentFailureResponse response) {
    debugPrint("❌ PAYMENT ERROR: ${response.message}");

    if (!mounted) return;
    setState(() => isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Payment Failed: ${response.message}")),
    );
  }

  void handleExternalWallet(ExternalWalletResponse response) {
    debugPrint("👛 EXTERNAL WALLET: ${response.walletName}");

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Wallet: ${response.walletName}")),
    );
  }

  Widget paymentTile(String method, IconData icon) {
    return GestureDetector(
      onTap: () => setState(() => selectedMethod = method),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selectedMethod == method ? Colors.brown.shade50 : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: selectedMethod == method ? Colors.brown : Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.brown),
            const SizedBox(width: 10),
            Expanded(child: Text(method)),
            if (selectedMethod == method)
              const Icon(Icons.check_circle, color: Colors.green),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BaseLayout(
      title: "Payment",
      showSearch: false,
      showBackButton: true,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: widget.cartItems.length,
                itemBuilder: (context, index) {
                  final item = widget.cartItems[index];
                  final itemTotal = item.product.price * item.quantity;
                  return ListTile(
                    leading: Image.network(
                      item.product.image.startsWith("http")
                          ? item.product.image
                          : "${ApiConfig.baseUrl}${item.product.image}",
                      width: 50,
                      height: 50,
                      errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.image_not_supported),
                    ),
                    title: Text(item.product.name),
                    subtitle: Text("Qty: ${item.quantity}"),
                    trailing: Text("₹ $itemTotal"),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Total:", style: TextStyle(fontWeight: FontWeight.bold)),
                Text("₹ $totalAmount",
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),

            const SizedBox(height: 16),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text("Select Payment Method",
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 10),
            paymentTile("UPI", Icons.account_balance_wallet),
            paymentTile("Card", Icons.credit_card),
            paymentTile("Net Banking", Icons.account_balance),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.brown,
                    padding: const EdgeInsets.all(16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14))),
                onPressed: isLoading ? null : openRazorpay,
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text("Pay ₹ $totalAmount",
                    style: const TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}