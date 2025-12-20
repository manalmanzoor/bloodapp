import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'receiver_dashboard.dart';
import 'receiver_registration.dart';

class WelcomeReceiver extends StatelessWidget {
  const WelcomeReceiver({super.key});

  Future<void> _navigateNext(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? email = prefs.getString("receiverEmail");
    String? name = prefs.getString("receiverName");
    String? bloodGroup = prefs.getString("receiverBloodGroup");

    // If email not found → cannot continue
    if (email == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No receiver email found")),
      );
      return;
    }

    // If name & blood group already saved → user completed registration
    if (name != null && bloodGroup != null) {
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
      return;
    }

    // If only email is saved → go to registration screen
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const ReceiverRegisterScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE53935), Color(0xFFFF8A80)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.favorite, size: 80, color: Colors.white),
                const SizedBox(height: 20),
                const Text(
                  "Welcome Receiver",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 40),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 14),
                  ),
                  onPressed: () => _navigateNext(context),
                  child: const Text(
                    "Continue",
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
