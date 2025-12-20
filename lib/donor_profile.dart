import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'signup_screen.dart';
import 'receiver_dashboard.dart';

class DonorProfile extends StatefulWidget {
  const DonorProfile({super.key});

  @override
  State<DonorProfile> createState() => _DonorProfileState();
}

class _DonorProfileState extends State<DonorProfile> {
  bool isEditing = false;
  bool isLoading = true;

  String name = "";
  String email = "";
  String address = "";
  String bloodGroup = "";

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _bloodGroupController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        // Not logged in → go to signup
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const SignUpScreen()),
        );
        return;
      }

      DocumentSnapshot snap = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .get();

      if (!snap.exists) {
        // User doc missing → redirect to signup
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const SignUpScreen()),
        );
        return;
      }

      setState(() {
        name = snap["name"] ?? "";
        email = snap["email"] ?? user.email ?? "";
        address = snap["address"] ?? "";
        bloodGroup = snap["bloodGroup"] ?? "";

        _nameController.text = name;
        _addressController.text = address;
        _bloodGroupController.text = bloodGroup;

        isLoading = false;
      });
    } catch (e) {
      print("Error loading user data: $e");
      setState(() => isLoading = false);
    }
  }

  Future<void> _saveProfileChanges() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      await FirebaseFirestore.instance.collection("users").doc(user.uid).update({
        "name": _nameController.text.trim(),
        "address": _addressController.text.trim(),
        "bloodGroup": _bloodGroupController.text.trim(),
      });

      setState(() {
        name = _nameController.text.trim();
        address = _addressController.text.trim();
        bloodGroup = _bloodGroupController.text.trim();
        isEditing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to update profile: $e")),
      );
    }
  }

  Future<void> _switchToReceiverMode() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      DocumentSnapshot snap = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .get();

      if (!snap.exists) return;

      Map<String, dynamic> userData = snap.data() as Map<String, dynamic>;
      
      // Check if user has receiver role registered
      if (userData["role"] == "Receiver" || 
          (userData.containsKey("hasReceiverRole") && userData["hasReceiverRole"] == true)) {
        // Switch to receiver dashboard
        String receiverEmail = userData["email"] ?? user.email ?? "";
        String receiverName = userData["name"] ?? "Receiver";
        String receiverBloodGroup = userData["bloodGroup"] ?? "";
        
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ReceiverDashboard(
              email: receiverEmail,
              receiverName: receiverName,
              bloodGroup: receiverBloodGroup,
            ),
          ),
        );
      } else {
        // Show dialog to register as receiver
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Register as Receiver"),
            content: const Text("You need to register as a receiver first. Would you like to register now?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  // Navigate to receiver registration (would need to create this or use existing)
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please log out and register as a receiver")),
                  );
                },
                child: const Text("Register"),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error switching mode: $e")),
      );
    }
  }

  Future<void> _logOut() async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const SignUpScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    const redTheme = Color(0xFFE53935);

    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("My Profile"),
        centerTitle: true,
        backgroundColor: redTheme,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(isEditing ? Icons.check : Icons.edit, color: Colors.white),
            onPressed: () async {
              if (isEditing) await _saveProfileChanges();
              setState(() => isEditing = !isEditing);
            },
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 50,
                backgroundColor: redTheme,
                child: Icon(Icons.person, size: 60, color: Colors.white),
              ),
              const SizedBox(height: 20),
              Text(
                email,
                style: const TextStyle(color: Colors.grey, fontSize: 16),
              ),
              const SizedBox(height: 30),
              _buildProfileField("Full Name", _nameController, isEditing),
              _buildProfileField("Address", _addressController, isEditing),
              _buildProfileField("Blood Group", _bloodGroupController, isEditing),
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
                      "Switch to Receiver Mode",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                    IconButton(
                      icon: const Icon(Icons.swap_horiz, color: redTheme),
                      onPressed: _switchToReceiverMode,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _logOut,
                style: ElevatedButton.styleFrom(
                  backgroundColor: redTheme,
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  "Log Out",
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileField(String label, TextEditingController controller, bool editable) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: TextField(
        controller: controller,
        enabled: editable,
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(25)),
        ),
      ),
    );
  }
}
