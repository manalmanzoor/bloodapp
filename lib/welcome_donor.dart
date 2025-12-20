import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'donor_home.dart';

class WelcomeDonor extends StatelessWidget {
  const WelcomeDonor({super.key});

  // When entering this page, mark that user is no longer new
  Future<void> markUserAsOld() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool('isNewDonor', false);
  }

  @override
  Widget build(BuildContext context) {
    // Call this when screen builds
    markUserAsOld();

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
                const Icon(
                  Icons.volunteer_activism,
                  color: Colors.white,
                  size: 90,
                ),
                const SizedBox(height: 40),
                const Text(
                  'Welcome to the Squad of\nBloodConnect!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'You’ve joined a community of heroes\nsaving lives every day.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 60),

                // ➡️ Next arrow button
                GestureDetector(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const DonorHome()),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(50),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.25),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(18),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      color: Color(0xFFE53935),
                      size: 28,
                    ),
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
