// lib/services/chat_service.dart
import 'package:http/http.dart' as http;
import 'dart:convert';

class ChatService {
  static const String apiUrl = "http://YOUR_SERVER_IP:8000/api/dog-chat/";

  Future<String> askTheExpert(String message) async {
    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"message": message}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body)['reply'];
    } else {
      return "Sorry, I couldn't connect to the vet database.";
    }
  }
}