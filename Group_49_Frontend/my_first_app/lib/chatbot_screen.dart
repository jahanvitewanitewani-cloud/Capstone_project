import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'api_config.dart';

class ChatbotScreen extends StatefulWidget {
  final int userId;

  const ChatbotScreen({super.key, required this.userId});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Map<String, String>> messages = [];
  bool _isLoading = false;

  // 🔥 Change to your real device IP if not using emulator
  final String baseApiUrl = "${ApiConfig.baseUrl}/api";

  @override
  void initState() {
    super.initState();
    fetchChatHistory();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ✅ Fetch chat history from backend
  Future<void> fetchChatHistory() async {
    try {
      final response = await http
          .get(Uri.parse("$baseApiUrl/get-chat-history/${widget.userId}/"))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> history = data['history'] ?? [];

        setState(() {
          messages = history
              .map((item) => {
            "role": item['role'].toString(),
            "text": item['text'].toString(),
          })
              .toList();

          if (messages.isEmpty) {
            messages.add({
              "role": "bot",
              "text": "Hello! I am your dog expert 🐶. Ask me anything about your pet!",
            });
          }
        });

        _scrollToBottom();
      }
    } catch (e) {
      debugPrint("History fetch error: $e");
      // Show default welcome message if history fails
      if (mounted && messages.isEmpty) {
        setState(() {
          messages.add({
            "role": "bot",
            "text": "Hello! I am your dog expert 🐶. Ask me anything about your pet!",
          });
        });
      }
    }
  }

  // ✅ Send message to backend
  Future<void> sendMessage() async {
    final message = _controller.text.trim();
    if (message.isEmpty || _isLoading) return;

    setState(() {
      messages.add({"role": "user", "text": message});
      _isLoading = true;
    });

    _controller.clear();
    _scrollToBottom();

    try {
      final response = await http
          .post(
        Uri.parse("$baseApiUrl/dog-chat/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "message": message,
          "user_id": widget.userId,
        }),
      )
          .timeout(const Duration(seconds: 20)); // longer timeout for AI

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _addBotMessage(data["reply"] ?? "No response received.");
      } else {
        _addBotMessage("Server error (${response.statusCode}). Please try again.");
      }
    } on Exception catch (e) {
      debugPrint("Send error: $e");
      _addBotMessage("Connection error. Please check your internet and try again.");
    } finally {
      if (mounted) setState(() => _isLoading = false);
      _scrollToBottom();
    }
  }

  void _addBotMessage(String text) {
    if (mounted) {
      setState(() {
        messages.add({"role": "bot", "text": text});
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          "HappyPaws Expert 🐶",
          style: TextStyle(
            color: Colors.brown,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          // ✅ Refresh button to reload history
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.brown),
            onPressed: fetchChatHistory,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? const Center(
              child: CircularProgressIndicator(color: Colors.brown),
            )
                : ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                final isUser = msg["role"] == "user";
                return _buildBubble(msg["text"]!, isUser);
              },
            ),
          ),

          // Typing indicator
          if (_isLoading)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.brown[300],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Expert is thinking...",
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                ],
              ),
            ),

          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildBubble(String text, bool isUser) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        decoration: BoxDecoration(
          color: isUser ? Colors.brown[400] : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 18),
          ),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 3, offset: Offset(0, 1)),
          ],
        ),
        child: SelectableText(
          text,
          style: TextStyle(
            color: isUser ? Colors.white : Colors.black87,
            height: 1.5,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, -1)),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                onSubmitted: (_) => sendMessage(),
                textCapitalization: TextCapitalization.sentences,
                maxLines: null, // allows multiline input
                decoration: InputDecoration(
                  hintText: "Ask about your dog...",
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  filled: true,
                  fillColor: Colors.grey[100],
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor: _isLoading ? Colors.grey[300] : Colors.brown,
              child: IconButton(
                icon: Icon(
                  Icons.send_rounded,
                  color: _isLoading ? Colors.grey : Colors.white,
                  size: 20,
                ),
                onPressed: _isLoading ? null : sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}