import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'donor_home.dart';
import 'receiver_dashboard.dart';
import 'signup_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  // ✅ Check if user already logged in
  Future<void> _checkLoginStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool isLoggedIn = prefs.getBool("isLoggedIn") ?? false;
    String role = prefs.getString("role") ?? "";

    if (isLoggedIn) {
      if (role == "Donor") {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DonorHome()),
        );
      } else if (role == "Receiver") {
        String email = prefs.getString("receiverEmail") ?? "";
        String name = prefs.getString("receiverName") ?? "Receiver";
        String bloodGroup = prefs.getString("receiverBloodGroup") ?? "";

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ReceiverDashboard(
              email: email,
              receiverName: name,
              bloodGroup: bloodGroup,
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
              colors: [Color(0xFFE53935), Color(0xFFFF8A80)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
              child: Column(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(height: 20),
                  const Text("Welcome Back",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 40),

                  _buildTextField(
                    controller: _emailController,
                    label: "Email",
                    hint: "Enter your email",
                    icon: Icons.email_outlined,
                  ),
                  const SizedBox(height: 20),

                  _buildTextField(
                    controller: _passwordController,
                    label: "Password",
                    hint: "Enter your password",
                    icon: Icons.lock_outline,
                    isPassword: true,
                  ),
                  const SizedBox(height: 40),

                  ElevatedButton(
                    onPressed: isLoading ? null : _loginUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 60, vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.red)
                        : const Text("Login",
                        style: TextStyle(
                            color: Color(0xFFE53935),
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 35),

                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const SignUpScreen()),
                      );
                    },
                    child: RichText(
                      text: const TextSpan(
                        children: [
                          TextSpan(
                            text: "Don't have an account? ",
                            style:
                            TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                          TextSpan(
                            text: "Create One",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline),
                          ),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _loginUser() async {
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showMsg("Please fill all fields");
      return;
    }

    setState(() => isLoading = true);

    try {
      // 🔹 Sign in with FirebaseAuth
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);

      User? currentUser = userCredential.user;
      if (currentUser == null) {
        _showMsg("User not found");
        return;
      }

      // 🔹 Fetch user data from Firestore using UID
      String uid = currentUser.uid;
      DocumentSnapshot userSnap = await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .get();

      if (!userSnap.exists) {
        _showMsg("No user data found");
        return;
      }

      Map<String, dynamic> userData =
          userSnap.data() as Map<String, dynamic>? ?? {};

      String role = userData["role"] ?? "";
      String name = userData["name"] ?? "User";

      // bloodGroup may not exist yet
      String bloodGroup = userData.containsKey("bloodGroup")
          ? userData["bloodGroup"]
          : "";

      // 🔹 Save login state in SharedPreferences
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool("isLoggedIn", true);
      await prefs.setString("role", role);

      if (role == "Receiver") {
        await prefs.setString("receiverEmail", email);
        await prefs.setString("receiverName", name);
        await prefs.setString("receiverBloodGroup", bloodGroup);
      }

      // 🔹 Navigate based on role
      if (role == "Donor") {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DonorHome()),
        );
      } else if (role == "Receiver") {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ReceiverDashboard(
              email: email,
              receiverName: name,
              bloodGroup: bloodGroup,
            ),
          ),
        );
      } else {
        _showMsg("Unknown role, please contact support");
      }
    } on FirebaseAuthException catch (e) {
      _showMsg(e.message ?? "Login failed");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _showMsg(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: Colors.white70),
        hintStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: Colors.white),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.white70),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.white),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
