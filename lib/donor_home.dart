import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

import 'donor_discover.dart';   // Discover page
import 'donor_chat.dart';       // Chat page
import 'donor_alerts.dart';     // Notifications page
import 'donor_profile.dart';    // Profile page
import 'donor_donations.dart';  // Donations page
import 'donor_campaigns.dart';  // Campaigns page

class DonorHome extends StatefulWidget {
  const DonorHome({super.key});

  @override
  State<DonorHome> createState() => _DonorHomeState();
}

class _DonorHomeState extends State<DonorHome> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const DonorHomeContent(),  // Home
    const DonorDiscover(),     // Discover
    const DonorChat(),         // Chat
    const DonorAlerts(),       // Notifications
    DonorProfile(),      // Profile
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFFE53935),
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Discover'),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Chat'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Alerts'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

// ================================
// Donor Home Content
// ================================

class DonorHomeContent extends StatefulWidget {
  const DonorHomeContent({super.key});

  @override
  State<DonorHomeContent> createState() => _DonorHomeContentState();
}

class _DonorHomeContentState extends State<DonorHomeContent> {
  String name = "";
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        isLoading = false;
      });
      return;
    }

    DocumentSnapshot snap = await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .get();

    if (!snap.exists) {
      setState(() {
        isLoading = false;
      });
      return;
    }

    setState(() {
      name = snap["name"] ?? "";
      isLoading = false;
    });
  }


  Future<void> _approveRequest(String requestId, Map<String, dynamic> requestData) async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // Mark request as approved and add to my donations
      await FirebaseFirestore.instance
          .collection("blood_requests")
          .doc(requestId)
          .update({
        "status": "approved",
        "approvedBy": user.uid,
        "approvedAt": FieldValue.serverTimestamp(),
      });

      // Add to my donations
      await FirebaseFirestore.instance.collection("my_donations").add({
        "donorId": user.uid,
        "requestId": requestId,
        "patientName": requestData["patientName"],
        "bloodType": requestData["bloodType"],
        "city": requestData["city"],
        "receiverEmail": requestData["receiverEmail"],
        "approvedAt": FieldValue.serverTimestamp(), // Use server timestamp for consistency
      });

      // Request will automatically be removed from the list via StreamBuilder
      // when status changes to "approved"

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Request approved! Added to My Donations.")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error approving request: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading && name.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔴 Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFE53935),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Hi, $name 👋", // ✅ Dynamic user name
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        "Ready to save lives today?",
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                  const CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, color: Color(0xFFE53935)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // 🔍 Search
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                decoration: InputDecoration(
                  hintText: "Search blood requests or groups",
                  hintStyle: TextStyle(color: Colors.grey[500]),
                  prefixIcon: const Icon(Icons.search, color: Color(0xFFE53935)),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
                style: const TextStyle(fontSize: 15),
              ),
            ),

            const SizedBox(height: 30),

            // ⚡ Quick Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildQuickAction(Icons.favorite, "Donate Now", Colors.redAccent,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text("You're already on the Donate Now page")),
                      );
                    }),
                _buildQuickAction(Icons.history, "My Donations", Colors.redAccent,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const DonorDonations()),
                      );
                    }),
                _buildQuickAction(
                    Icons.campaign, "Campaigns", Colors.redAccent,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const DonorCampaigns()),
                      );
                    }),
              ],
            ),

            const SizedBox(height: 30),

            // 🩸 Requests Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Recent Requests",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const DonorDiscover()),
                    );
                  },
                  child: const Text(
                    "See All",
                    style: TextStyle(
                      color: Color(0xFFE53935),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 🧾 Request Cards - Using StreamBuilder for real-time updates
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("blood_requests")
                  .where("status", isEqualTo: "pending")
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                if (snapshot.hasError) {
                  // If there's an error (like missing index), show a message
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          const Text(
                            "Error loading requests",
                            style: TextStyle(color: Colors.red),
                          ),
                          Text(
                            snapshot.error.toString(),
                            style: const TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Text(
                        "No recent requests",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  );
                }

                final requests = snapshot.data!.docs;
                
                // Sort by createdAt in descending order (newest first) manually
                requests.sort((a, b) {
                  Map<String, dynamic>? aData = a.data() as Map<String, dynamic>?;
                  Map<String, dynamic>? bData = b.data() as Map<String, dynamic>?;
                  Timestamp? aTime = aData?["createdAt"] as Timestamp?;
                  Timestamp? bTime = bData?["createdAt"] as Timestamp?;
                  if (aTime == null && bTime == null) return 0;
                  if (aTime == null) return 1;
                  if (bTime == null) return -1;
                  return bTime.compareTo(aTime); // Descending order
                });
                
                // Limit to 5 most recent
                final limitedRequests = requests.take(5).toList();

                return Column(
                  children: limitedRequests.map((doc) {
                    Map<String, dynamic> request = doc.data() as Map<String, dynamic>;
                    request["requestId"] = doc.id;
                    
                    return Column(
                      children: [
                        _buildRequestCard(
                          request["patientName"] ?? "",
                          request["bloodType"] ?? "",
                          request["city"] ?? "",
                          _getTimeAgo(request["createdAt"] as Timestamp?),
                          request["requestId"] as String,
                          request,
                        ),
                        const SizedBox(height: 15),
                      ],
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ⚙️ Quick Action Builder
  Widget _buildQuickAction(IconData icon, String label, Color color,
      {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 6),
            Text(label,
                style: TextStyle(color: color, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  String _getTimeAgo(Timestamp? timestamp) {
    if (timestamp == null) return "Unknown";
    DateTime dateTime = timestamp.toDate();
    Duration difference = DateTime.now().difference(dateTime);
    
    if (difference.inDays > 0) {
      return "${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago";
    } else if (difference.inHours > 0) {
      return "${difference.inHours} hr${difference.inHours > 1 ? 's' : ''} ago";
    } else if (difference.inMinutes > 0) {
      return "${difference.inMinutes} min${difference.inMinutes > 1 ? 's' : ''} ago";
    } else {
      return "Just now";
    }
  }

  Future<void> _sendEmail(String email, String subject, String body) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      query: 'subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}',
    );

    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open email app')),
      );
    }
  }

  // 🩸 Request Card
  Widget _buildRequestCard(String name, String bloodType, String location, 
      String time, String requestId, Map<String, dynamic> requestData) {
    const redTheme = Color(0xFFE53935);
    
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 65,
            height: 65,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  redTheme.withOpacity(0.9),
                  redTheme.withOpacity(0.7),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                bloodType,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.location_on, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        location,
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      time,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () async {
              // Approve request and contact
              String receiverEmail = requestData["receiverEmail"]?.toString() ?? "";
              String receiverName = requestData["receiverName"]?.toString() ?? "";
              await _approveRequest(requestId, requestData);
              if (receiverEmail.isNotEmpty) {
                _sendEmail(
                  receiverEmail,
                  "Blood Donation Request Approved",
                  "Hi $receiverName, I have approved your blood donation request for ${requestData["bloodType"]}. Please contact me for further details.",
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: redTheme,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
            ),
            child: const Text(
              "Contact",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
