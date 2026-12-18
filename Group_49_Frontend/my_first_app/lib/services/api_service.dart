import 'dart:convert';
import 'package:http/http.dart' as http;
import '../cart.dart';

class ApiService {
  /// 🔗 Change this if your server IP changes
  static const String baseUrl = "http://10.0.2.2:8000/api";

  /// ✅ CREATE ORDER (Cart / Buy Now)
  static Future<bool> createOrder(int userId) async {
    try {
      List<Map<String, dynamic>> items = [];

      /// 🔄 Convert Cart → JSON
      for (var item in Cart.items) {
        items.add({
          "product_id": item.product.id,
          "quantity": item.quantity,
          "unit_price": item.product.price,
        });
      }

      final body = {
        "user_id": userId,
        "items": items,
      };

      final response = await http.post(
        Uri.parse("$baseUrl/create-order/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      print("Response: ${response.body}");

      if (response.statusCode == 200 ||
          response.statusCode == 201) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print("Error: $e");
      return false;
    }
  }

  /// ✅ BUY NOW (Single Product)
  static Future<bool> buyNow({
    required int userId,
    required int productId,
    required int quantity,
    required double price,
  }) async {
    try {
      final body = {
        "user_id": userId,
        "items": [
          {
            "product_id": productId,
            "quantity": quantity,
            "unit_price": price,
          }
        ]
      };

      final response = await http.post(
        Uri.parse("$baseUrl/create-order/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      print("BuyNow Response: ${response.body}");

      if (response.statusCode == 200 ||
          response.statusCode == 201) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print("Error: $e");
      return false;
    }
  }

  /// ✅ GET USER ORDERS (optional future use)
  static Future<List<dynamic>> getOrders(int userId) async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/orders/$userId/"),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return [];
      }
    } catch (e) {
      print("Error: $e");
      return [];
    }
  }
}