import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main_navigation_screen.dart';
import 'shelter/shelter_navigation_screen.dart';
import 'shelter/shelter_details_from.dart';
import 'login_screen.dart';
import 'api_config.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  bool hidePassword = true;
  bool hideConfirmPassword = true;
  bool isLoading = false;
  bool isGoogleLoading = false;

  String passwordError = "";
  String confirmPasswordError = "";
  String phoneError = "";
  String emailError = "";
  String usernameError = "";

  String selectedRole = "";

  final fullNameController        = TextEditingController();
  final emailController           = TextEditingController();
  final phoneController           = TextEditingController();
  final addressController         = TextEditingController();
  final usernameController        = TextEditingController();
  final passwordController        = TextEditingController();
  final confirmPasswordController = TextEditingController();


  final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId: "314947311521-1nndpp6so52q6i88n7qr210m4o5inui6.apps.googleusercontent.com",
    scopes: ['email', 'profile'],
  );

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000));

    _fade = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _slide = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _controller.forward();

    confirmPasswordController.addListener(() {
      setState(() {
        confirmPasswordError =
        confirmPasswordController.text != passwordController.text
            ? "Passwords do not match"
            : "";
      });
    });

    phoneController.addListener(() {
      setState(() {
        phoneError = phoneController.text.length != 10
            ? "Phone number must be 10 digits"
            : "";
      });
    });

    emailController.addListener(() async {
      final email = emailController.text.trim();
      if (email.isEmpty) {
        setState(() => emailError = "");
        return;
      }
      try {
        final response = await http.post(
          Uri.parse("${ApiConfig.baseUrl}/api/check-email/"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({"email": email}),
        );
        final data = jsonDecode(response.body);
        setState(() {
          emailError = data["exists"] ? "Email already registered" : "";
        });
      } catch (_) {}
    });

    usernameController.addListener(() async {
      final username = usernameController.text.trim();
      if (username.isEmpty) {
        setState(() => usernameError = "");
        return;
      }
      try {
        final response = await http.post(
          Uri.parse("${ApiConfig.baseUrl}/api/check-username/"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({"username": username}),
        );
        final data = jsonDecode(response.body);
        setState(() {
          usernameError = data["exists"] ? "Username already taken" : "";
        });
      } catch (_) {}
    });

    passwordController.addListener(() {
      setState(() {
        passwordError = validatePassword(passwordController.text);
        if (confirmPasswordController.text.isNotEmpty) {
          confirmPasswordError =
          confirmPasswordController.text != passwordController.text
              ? "Passwords do not match"
              : "";
        }
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    fullNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  String validatePassword(String password) {
    if (password.length < 8) return "Minimum 8 characters required";
    if (!RegExp(r'[A-Z]').hasMatch(password)) return "1 uppercase required";
    if (!RegExp(r'[a-z]').hasMatch(password)) return "1 lowercase required";
    if (!RegExp(r'[0-9]').hasMatch(password)) return "1 number required";
    if (!RegExp(r'[!@#$%^&*(),.?\":{}|<>]').hasMatch(password))
      return "1 special character required";
    return "";
  }

  // ─────────────────────────────────────────────
  //  NORMAL SIGNUP
  // ─────────────────────────────────────────────
  Future<void> signUp() async {
    if (passwordError.isNotEmpty ||
        confirmPasswordError.isNotEmpty ||
        phoneError.isNotEmpty ||
        emailError.isNotEmpty ||
        usernameError.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fix errors before submitting")),
      );
      return;
    }

    if (selectedRole.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a role")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/api/signup/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "full_name": fullNameController.text.trim(),
          "email": emailController.text.trim(),
          "contact": phoneController.text.trim(),
          "address": addressController.text.trim(),
          "username": usernameController.text.trim(),
          "password": passwordController.text,
          "role": selectedRole.toLowerCase().trim(),
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Signup successful")),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Signup failed")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Server error. Try again later.")),
      );
    }

    setState(() => isLoading = false);
  }



  // ─────────────────────────────────────────────
  //  GOOGLE SIGNUP
  // ─────────────────────────────────────────────
  Future<void> googleSignUp() async {
    print("GOOGLE SIGNUP CALLED");
    if (selectedRole.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Please select a role before continuing with Google")),
      );
      return;
    }

    setState(() => isGoogleLoading = true);

    try {
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      if (account == null) {
        setState(() => isGoogleLoading = false);
        return;
      }

      final GoogleSignInAuthentication auth = await account.authentication;
      final String? idToken = auth.idToken;

      print("ID TOKEN: $idToken");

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

      print("GOOGLE SIGNUP STATUS: ${response.statusCode}");
      print("GOOGLE SIGNUP BODY: ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // ✅ Save tokens
        final String accessToken = data["access_token"] ?? "";
        final String refreshToken = data["refresh_token"] ?? "";

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("access_token", accessToken);
        await prefs.setString("refresh_token", refreshToken);

        // ✅ Extract user
        final Map<String, dynamic> user = data["user"] ?? {};
        final dynamic shelterId = data["shelter_id"];
        final Map<String, dynamic> userData = {
          ...user,
          "shelter_id": shelterId,
        };

        String role = (userData["role"] ?? "").toString().toLowerCase().trim();

        // ✅ Navigate by role
        if (role == "shelter") {
          bool profileCompleted = data["profile_completed"] ?? false;
          if (!profileCompleted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => ShelterDetailsFormScreen(userData: userData),
              ),
            );
          } else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => ShelterNavigationScreen(userData: userData),
              ),
            );
          }
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => MainNavigationScreen(userData: userData),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Google signup failed")),
        );
      }
    } catch (e) {
      print("GOOGLE SIGNUP ERROR: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Server error. Try again later.")),
      );
    }

    setState(() => isGoogleLoading = false);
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

  Widget roleButton(String value, String label) {
    final isSelected = selectedRole == value;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => selectedRole = value),
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF5D4037) : Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFF5D4037)),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF5D4037),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  BUILD
  // ─────────────────────────────────────────────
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
                        const Text(
                          "Create Account",
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 25),

                        TextField(
                          controller: fullNameController,
                          decoration: fieldStyle("Full Name", Icons.person),
                        ),
                        const SizedBox(height: 15),

                        TextField(
                          controller: emailController,
                          decoration: fieldStyle("Email", Icons.email, error: emailError),
                        ),
                        const SizedBox(height: 15),

                        TextField(
                          controller: phoneController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(10),
                          ],
                          decoration: fieldStyle("Phone", Icons.phone, error: phoneError),
                        ),
                        const SizedBox(height: 15),

                        TextField(
                          controller: addressController,
                          decoration: fieldStyle("Address", Icons.home),
                        ),
                        const SizedBox(height: 15),

                        TextField(
                          controller: usernameController,
                          decoration: fieldStyle("Username", Icons.person_outline, error: usernameError),
                        ),
                        const SizedBox(height: 15),

                        TextField(
                          controller: passwordController,
                          obscureText: hidePassword,
                          decoration: fieldStyle("Password", Icons.lock, error: passwordError).copyWith(
                            suffixIcon: IconButton(
                              icon: Icon(
                                hidePassword ? Icons.visibility_off : Icons.visibility,
                                color: Colors.brown,
                              ),
                              onPressed: () => setState(() => hidePassword = !hidePassword),
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),

                        TextField(
                          controller: confirmPasswordController,
                          obscureText: hideConfirmPassword,
                          decoration: fieldStyle(
                            "Confirm Password",
                            Icons.lock_outline,
                            error: confirmPasswordError,
                          ).copyWith(
                            suffixIcon: IconButton(
                              icon: Icon(
                                hideConfirmPassword ? Icons.visibility_off : Icons.visibility,
                                color: Colors.brown,
                              ),
                              onPressed: () => setState(() => hideConfirmPassword = !hideConfirmPassword),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        Row(
                          children: [
                            roleButton("user", "User"),
                            const SizedBox(width: 10),
                            roleButton("shelter", "Shelter"),
                          ],
                        ),
                        const SizedBox(height: 25),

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
                            onPressed: isLoading ? null : signUp,
                            child: isLoading
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text(
                              "Sign Up",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Expanded(child: Divider(color: Colors.brown.shade300, thickness: 1)),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Text("or", style: TextStyle(color: Colors.brown.shade400)),
                            ),
                            Expanded(child: Divider(color: Colors.brown.shade300, thickness: 1)),
                          ],
                        ),
                        const SizedBox(height: 16),

                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: OutlinedButton.icon(
                            onPressed: isGoogleLoading ? null : googleSignUp,
                            icon: isGoogleLoading
                                ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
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
                              backgroundColor: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        TextButton(
                          onPressed: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => const LoginScreen()),
                          ),
                          child: const Text(
                            "Already have an account? Login",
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