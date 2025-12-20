import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'signup_screen.dart';
import 'donor_home.dart';
import 'donor_register.dart';

class ReceiverProfile extends StatefulWidget {
  final String receiverName;
  final String bloodGroup;

  const ReceiverProfile({
    Key? key,
    this.receiverName = "",
    this.bloodGroup = "",
  }) : super(key: key);

  @override
  State<ReceiverProfile> createState() => _ReceiverProfileState();
}

class _ReceiverProfileState extends State<ReceiverProfile> {
  bool isEditing = false;

  String name = "";
  String email = "";
  String bloodGroup = "";

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _bloodGroupController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfile(); // Load profile from SharedPreferences
  }

  Future<void> _loadProfile() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      name = prefs.getString("receiverName") ?? widget.receiverName;
      email = prefs.getString("receiverEmail") ?? "email@example.com";
      bloodGroup = prefs.getString("receiverBloodGroup") ?? widget.bloodGroup;

      _nameController.text = name;
      _bloodGroupController.text = bloodGroup;
    });
  }

  Future<void> _saveProfile() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString("receiverName", name);
    await prefs.setString("receiverEmail", email);
    await prefs.setString("receiverBloodGroup", bloodGroup);
  }

  Future<void> _switchToDonorMode() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      DocumentSnapshot snap = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .get();

      if (!snap.exists) return;

      Map<String, dynamic> userData = snap.data() as Map<String, dynamic>;
      
      // Check if user has donor role registered (has bloodGroup and address for donor)
      if (userData["role"] == "Donor" || 
          (userData.containsKey("bloodGroup") && 
           userData.containsKey("address") &&
           userData["bloodGroup"].toString().isNotEmpty)) {
        // Switch to donor home
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DonorHome()),
        );
      } else {
        // Navigate to donor registration
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DonorRegister()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error switching mode: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const redTheme = Color(0xFFE53935);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: redTheme,
        elevation: 0,
        title: const Text(
          'Receiver Profile',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(isEditing ? Icons.check : Icons.edit, color: Colors.white),
            onPressed: () {
              setState(() {
                if (isEditing) {
                  // Save updated data
                  name = _nameController.text;
                  bloodGroup = _bloodGroupController.text;
                  _saveProfile();

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Profile updated successfully")),
                  );
                }
                isEditing = !isEditing;
              });
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              color: redTheme,
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.favorite, size: 60, color: redTheme),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    name,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  Text(email,
                      style: const TextStyle(color: Colors.white70, fontSize: 16)),
                  const SizedBox(height: 5),
                  Text("Blood Group: $bloodGroup",
                      style: const TextStyle(color: Colors.white70, fontSize: 16)),
                ],
              ),
            ),

            // Editable fields
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  _buildProfileField("Full Name", _nameController, isEditing, redTheme),
                  _buildProfileField("Blood Group", _bloodGroupController, isEditing, redTheme),
                  const SizedBox(height: 30),
                  // Mode Switch
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Switch to Donor Mode",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                        IconButton(
                          icon: const Icon(Icons.swap_horiz, color: redTheme),
                          onPressed: _switchToDonorMode,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Sign Out
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const SignUpScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: redTheme,
                      padding:
                      const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text(
                      'Sign Out',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Profile field builder
  Widget _buildProfileField(
      String label, TextEditingController controller, bool editable, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: TextField(
        controller: controller,
        enabled: editable,
        style: const TextStyle(color: Colors.black),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: color, fontWeight: FontWeight.w600),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25),
            borderSide: BorderSide(color: color),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25),
            borderSide: BorderSide(color: color),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25),
            borderSide: BorderSide(color: color, width: 1.5),
          ),
        ),
      ),
    );
  }
}
