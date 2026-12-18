import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'products_screen.dart';
import 'signup_screen.dart';
import 'main_navigation_screen.dart';
import 'forgot_password_screen.dart';
import 'shelter_home_screen.dart';
import 'shelter/shelter_navigation_screen.dart';
import 'shelter/shelter_details_from.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart';  // ✅ added
import 'api_config.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  final identifierController = TextEditingController();
  final passwordController = TextEditingController();

  bool hidePassword = true;
  bool isLoading = false;
  bool isGoogleLoading = false;  // ✅ added

  String selectedRole = "user";

  String identifierError = "";
  String passwordError = "";

  // ✅ Google Sign-In instance (same as signup)
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId: "314947311521-1nndpp6so52q6i88n7qr210m4o5inui6.apps.googleusercontent.com",
    scopes: ['email', 'profile'],
  );

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _slide = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> login() async {
    setState(() {
      identifierError = "";
      passwordError = "";
    });

    if (identifierController.text.isEmpty) {
      setState(() => identifierError = "Enter email or username");
      return;
    }

    if (passwordController.text.isEmpty) {
      setState(() => passwordError = "Enter password");
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/api/login/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "identifier": identifierController.text.trim(),
          "password": passwordController.text.trim(),
          "role": selectedRole.toLowerCase().trim(),
        }),
      );

      final Map<String, dynamic> data = jsonDecode(response.body);

      print("FULL RESPONSE: $data");

      if (response.statusCode == 200) {

        // 🔐 ✅ SAVE TOKENS
        final String accessToken = data["access_token"] ?? "";
        final String refreshToken = data["refresh_token"] ?? "";

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("access_token", accessToken);
        await prefs.setString("refresh_token", refreshToken);

        print("ACCESS TOKEN SAVED: $accessToken");

        // ✅ SAFE USER EXTRACTION
        final Map<String, dynamic> user = data["user"] ?? {};

        // ✅ SAFE shelter_id (can be null)
        final dynamic shelterId = data["shelter_id"];

        // ✅ FINAL COMBINED DATA
        final Map<String, dynamic> userData = {
          ...user,
          "shelter_id": shelterId,
        };

        print("FINAL USER DATA: $userData");

        String role = (userData["role"] ?? "")
            .toString()
            .toLowerCase()
            .trim();

        _navigateByRole(role, data, userData, shelterId);

      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Login failed")),
        );
      }

    } catch (e) {
      print("LOGIN ERROR: $e");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Server error. Try again later.")),
      );
    }

    setState(() => isLoading = false);
  }

  // ─────────────────────────────────────────────
  //  GOOGLE LOGIN  ✅ added
  // ─────────────────────────────────────────────
  Future<void> googleLogin() async {
    if (selectedRole.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a role before continuing with Google")),
      );
      return;
    }

    setState(() => isGoogleLoading = true);

    try {
      // ✅ Force account picker every time
      await _googleSignIn.signOut();

      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      if (account == null) {
        setState(() => isGoogleLoading = false);
        return;
      }

      final GoogleSignInAuthentication auth = await account.authentication;
      final String? idToken = auth.idToken;

      if (idToken == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Google sign-in failed. Try again.")),
        );
        setState(() => isGoogleLoading = false);
        return;
      }

      final response = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/api/auth/google/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "id_token": idToken,
          "role": selectedRole.toLowerCase().trim(),
        }),
      );

      print("GOOGLE AUTH STATUS: ${response.statusCode}");
      print("GOOGLE AUTH BODY: ${response.body}");
      print("ID TOKEN: $idToken");
      print("ACCESS TOKEN: ${auth.accessToken}");
      print("RESPONSE STATUS: ${response.statusCode}");
      print("RESPONSE BODY: ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {

        // 🔐 Save tokens
        final String accessToken = data["access_token"] ?? "";
        final String refreshToken = data["refresh_token"] ?? "";

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("access_token", accessToken);
        await prefs.setString("refresh_token", refreshToken);

        final Map<String, dynamic> user = data["user"] ?? {};
        final dynamic shelterId = data["shelter_id"];
        final Map<String, dynamic> userData = {
          ...user,
          "shelter_id": shelterId,
        };

        String role = (userData["role"] ?? "")
            .toString()
            .toLowerCase()
            .trim();

        _navigateByRole(role, data, userData, shelterId);

      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Google login failed")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Server error. Try again later.")),
      );
    }

    setState(() => isGoogleLoading = false);
  }

  // ─────────────────────────────────────────────
  //  SHARED NAVIGATION HELPER  ✅ extracted
  // ─────────────────────────────────────────────
  void _navigateByRole(
      String role,
      Map<String, dynamic> data,
      Map<String, dynamic> userData,
      dynamic shelterId,
      ) {
    if (role == "user") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => MainNavigationScreen(userData: userData),
        ),
      );

    } else if (role == "shelter") {

      bool profileCompleted = data["profile_completed"] ?? false;

      if (profileCompleted && shelterId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Shelter ID missing. Contact admin.")),
        );
        return;
      }

      if (!profileCompleted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ShelterDetailsFormScreen(userData: userData),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ShelterNavigationScreen(userData: userData),
          ),
        );
      }

    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid role")),
      );
    }
  }

  // ─────────────────────────────────────────────
  //  HELPERS
  // ─────────────────────────────────────────────
  InputDecoration fieldStyle(String label, IconData icon, {String error = ""}) {
    return InputDecoration(
      labelText: label,
      errorText: error.isEmpty ? null : error,
      prefixIcon: Icon(icon, color: const Color(0xFF6D4C41)),
      filled: true,
      fillColor: Colors.white.withOpacity(0.95),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFF8F2),
              Color(0xFFD7CCC8),
              Color(0xFF6D4C41),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                position: _slide,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    color: Colors.white.withOpacity(0.25),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [

                        const Icon(Icons.pets, size: 50, color: Color(0xFF5D4037)),

                        const SizedBox(height: 15),

                        const Text(
                          "Welcome Back",
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF4E342E),
                          ),
                        ),

                        const SizedBox(height: 20),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Radio(
                              value: "user",
                              groupValue: selectedRole,
                              activeColor: const Color(0xFF5D4037),
                              onChanged: (value) {
                                setState(() => selectedRole = value!);
                              },
                            ),
                            const Text("User"),

                            Radio(
                              value: "shelter",
                              groupValue: selectedRole,
                              activeColor: const Color(0xFF5D4037),
                              onChanged: (value) {
                                setState(() => selectedRole = value!);
                              },
                            ),
                            const Text("Shelter"),
                          ],
                        ),

                        const SizedBox(height: 15),

                        TextField(
                          controller: identifierController,
                          decoration: fieldStyle(
                            "Email or Username",
                            Icons.person,
                            error: identifierError,
                          ),
                        ),

                        const SizedBox(height: 15),

                        TextField(
                          controller: passwordController,
                          obscureText: hidePassword,
                          decoration: fieldStyle(
                            "Password",
                            Icons.lock,
                            error: passwordError,
                          ).copyWith(
                            suffixIcon: IconButton(
                              icon: Icon(
                                hidePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Colors.brown,
                              ),
                              onPressed: () {
                                setState(() {
                                  hidePassword = !hidePassword;
                                });
                              },
                            ),
                          ),
                        ),

                        const SizedBox(height: 8),

                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                  const ForgotPasswordScreen(),
                                ),
                              );
                            },
                            child: const Text(
                              "Forgot Password?",
                              style: TextStyle(
                                color: Color(0xFF5D4037),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 15),

                        // ── Login button ─────────────────────────────
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF5D4037),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(22),
                              ),
                            ),
                            onPressed: isLoading ? null : login,
                            child: isLoading
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text(
                              "Login",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // ── Divider ──────────────────────────────────  ✅ added
                        Row(
                          children: [
                            Expanded(
                              child: Divider(
                                  color: Colors.brown.shade300, thickness: 1),
                            ),
                            Padding(
                              padding:
                              const EdgeInsets.symmetric(horizontal: 10),
                              child: Text("or",
                                  style: TextStyle(
                                      color: Colors.brown.shade400)),
                            ),
                            Expanded(
                              child: Divider(
                                  color: Colors.brown.shade300, thickness: 1),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // ── Google button ────────────────────────────  ✅ added
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: OutlinedButton.icon(
                            onPressed: isGoogleLoading ? null : googleLogin,
                            icon: isGoogleLoading
                                ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2),
                            )
                                : Image.network(
                              "https://www.google.com/favicon.ico",
                              height: 22,
                              width: 22,
                            ),
                            label: const Text("Continue with Google"),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.brown.shade700,
                              side: BorderSide(color: Colors.brown.shade300),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              backgroundColor:
                              Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // ── Signup link ──────────────────────────────
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                const SignUpScreen(),
                              ),
                            );
                          },
                          child: const Text(
                            "Don't have an account? Create Account",
                            style: TextStyle(
                              color: Color(0xFF5D4037),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}