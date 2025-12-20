import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart'; // 🔥 ADD THIS

import 'signup_screen.dart';
import 'signin_screen.dart';
import 'donor_register.dart';
import 'welcome_receiver.dart';
import 'receiver_dashboard.dart';
import 'donor_home.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform, // 🔥 REQUIRED FOR WEB
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Blood Donation App',
      theme: ThemeData(
        textTheme: GoogleFonts.poppinsTextTheme(),
        primaryColor: Colors.redAccent,
      ),
      home: const SplashScreen(),
    );
  }
}

//
// ---------------------------
// 🔥 SPLASH SCREEN (Checks Auth)
// ---------------------------
//
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), _checkLogin);
  }

  Future<void> _checkLogin() async {
    User? user = FirebaseAuth.instance.currentUser;

    if (!mounted) return;

    if (user == null) {
      // Not logged in → Go to onboarding
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    } else {
      // Logged in → Get role from Firestore
      DocumentSnapshot snap = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .get();

      if (!snap.exists) {
        // If user exists in Auth but not in Firestore → Force sign in again
        FirebaseAuth.instance.signOut();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const SignInScreen()),
        );
        return;
      }

      String role = snap["role"] ?? "";
      Map<String, dynamic> userData = snap.data() as Map<String, dynamic>;

      if (role == "Donor") {
        // Check if donor has completed registration (has bloodGroup)
        if (userData.containsKey("bloodGroup") && 
            userData["bloodGroup"] != null && 
            userData["bloodGroup"].toString().isNotEmpty) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const DonorHome()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const DonorRegister()),
          );
        }
      } else if (role == "Receiver") {
        // Receiver
        String receiverEmail = userData["email"] ?? user.email ?? "";
        String receiverName = userData["name"] ?? "Receiver";
        String bloodGroup = userData["bloodGroup"] ?? "";
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ReceiverDashboard(
              email: receiverEmail,
              receiverName: receiverName,
              bloodGroup: bloodGroup,
            ),
          ),
        );
      } else {
        // Unknown role, go to onboarding
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const OnboardingScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.redAccent,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bloodtype_rounded, size: 100, color: Colors.white),
            const SizedBox(height: 20),
            Text(
              'Blood Connect',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//
// ---------------------------
// 🔥 ONBOARDING SCREEN
// ---------------------------
//

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentIndex = 0;

  void _nextPage() {
    if (_currentIndex < 2) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    } else {
      // LAST PAGE → Go to Sign Up (with sign in link at bottom)
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SignUpScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _controller,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        children: const [
          OnboardPage(
            title: "Check Eligibility",
            description:
            "Take a quick test to know if you're fit enough to donate blood by answering a few questions.",
            showIcon: false,
          ),
          OnboardPage(
            title: "Schedule Appointment",
            description:
            "Schedule your blood donation by picking available date and time slots.",
            showIcon: false,
          ),
          OnboardPage(
            title: "Post a Request",
            description:
            "Request for blood donation easily in just a few steps.",
            showIcon: true,
          ),
        ],
      ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            padding: const EdgeInsets.symmetric(vertical: 15),
          ),
          onPressed: _nextPage,
          child: Text(
            _currentIndex == 2 ? "Get Started" : "Next",
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

//
// ---------------------------
// 🔥 Single Onboard Page
// ---------------------------
//

class OnboardPage extends StatelessWidget {
  final String title;
  final String description;
  final bool showIcon;

  const OnboardPage({
    super.key,
    required this.title,
    required this.description,
    required this.showIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
            top: -60,
            left: -60,
            child: _circle(150, Colors.redAccent.withOpacity(0.3))),
        Positioned(
            bottom: -80,
            right: -80,
            child: _circle(200, Colors.redAccent.withOpacity(0.2))),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (showIcon)
                  Icon(Icons.phone_in_talk_rounded,
                      color: Colors.redAccent, size: 80),
                const SizedBox(height: 30),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.redAccent,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _circle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}
