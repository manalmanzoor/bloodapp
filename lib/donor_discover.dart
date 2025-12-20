import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';

class DonorDiscover extends StatefulWidget {
  const DonorDiscover({super.key});

  @override
  State<DonorDiscover> createState() => _DonorDiscoverState();
}

class _DonorDiscoverState extends State<DonorDiscover> {
  final List<String> _filters = ["All", "Nearby"];
  String _selectedFilter = "All";

  List<Map<String, String>> donors = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDonors();
  }

  Future<void> _loadDonors() async {
    try {
      setState(() => isLoading = true);

      // First, check if we need to filter by location for "Nearby"
      String? userLocation;
      if (_selectedFilter == "Nearby") {
        try {
          var user = FirebaseAuth.instance.currentUser;
          if (user != null) {
            var userDoc = await FirebaseFirestore.instance
                .collection("users")
                .doc(user.uid)
                .get();
            if (userDoc.exists) {
              Map<String, dynamic>? userData = userDoc.data() as Map<String, dynamic>?;
              userLocation = userData?['address']?.toString();
            }
          }
        } catch (e) {
          print("Error getting user location: $e");
        }
      }

      // Get all pending requests
      QuerySnapshot requestsSnapshot = await FirebaseFirestore.instance
          .collection("blood_requests")
          .where("status", isEqualTo: "pending")
          .get();

      if (requestsSnapshot.docs.isEmpty) {
        setState(() {
          donors = [];
          isLoading = false;
        });
        return;
      }

      // Get unique receiver IDs who have posted requests
      Set<String> receiverIdsWithRequests = {};
      Map<String, Map<String, dynamic>> requestMap = {};
      
      for (var doc in requestsSnapshot.docs) {
        Map<String, dynamic>? requestData = doc.data() as Map<String, dynamic>?;
        String? receiverId = requestData?["receiverId"]?.toString();
        if (receiverId != null && receiverId.isNotEmpty) {
          receiverIdsWithRequests.add(receiverId);
          // Store request info for later use
          if (!requestMap.containsKey(receiverId)) {
            requestMap[receiverId] = requestData!;
          }
        }
      }

      // Get all receivers in batch
      List<Map<String, String>> fetchedRequests = [];
      for (String receiverId in receiverIdsWithRequests) {
        try {
          DocumentSnapshot receiverDoc = await FirebaseFirestore.instance
              .collection("users")
              .doc(receiverId)
              .get();
          
          if (!receiverDoc.exists) continue;
          
          Map<String, dynamic>? data = receiverDoc.data() as Map<String, dynamic>?;
          if (data == null) continue;
          
          String receiverLocation = data['address']?.toString() ?? '';
          
          // If filtering by nearby, check location match
          if (_selectedFilter == "Nearby" && userLocation != null && userLocation.isNotEmpty) {
            if (receiverLocation.toLowerCase().trim() != userLocation.toLowerCase().trim()) {
              continue; // Skip if location doesn't match
            }
          }
          
          // Get the blood type from the request, not the receiver profile
          Map<String, dynamic>? requestInfo = requestMap[receiverId];
          String bloodType = requestInfo?["bloodType"]?.toString() ?? data['bloodGroup']?.toString() ?? '';
          
          fetchedRequests.add({
            "name": data['name']?.toString() ?? '',
            "location": receiverLocation,
            "blood": bloodType,
            "email": data['email']?.toString() ?? '',
            "userId": receiverId,
            "patientName": requestInfo?["patientName"]?.toString() ?? '',
            "city": requestInfo?["city"]?.toString() ?? receiverLocation,
          });
        } catch (e) {
          print("Error loading receiver $receiverId: $e");
        }
      }

      setState(() {
        donors = fetchedRequests;
        isLoading = false;
      });
    } catch (e) {
      print("Error loading requests: $e");
      setState(() => isLoading = false);
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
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
      _showSnack('Could not open email app');
    }
  }

  @override
  Widget build(BuildContext context) {
    const redTheme = Color(0xFFE53935);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: redTheme,
        title: const Text(
          'Discover Donation Requests',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Search bar
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                decoration: InputDecoration(
                  hintText: "Search requests, blood types, or locations...",
                  hintStyle: TextStyle(color: Colors.grey[500]),
                  prefixIcon: const Icon(Icons.search, color: Colors.redAccent),
                  border: InputBorder.none,
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                ),
                style: const TextStyle(fontSize: 15),
              ),
            ),
            const SizedBox(height: 20),

            // Filter chips
            SizedBox(
              height: 35,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                itemBuilder: (context, index) {
                  final filter = _filters[index];
                  final isSelected = _selectedFilter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: isSelected,
                      selectedColor: redTheme,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (_) {
                        setState(() {
                          _selectedFilter = filter;
                          isLoading = true;
                        });
                        _loadDonors(); // Reload data with new filter
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            // Request cards
            Expanded(
              child: donors.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.search_off,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _selectedFilter == "Nearby" 
                          ? "No nearby requests found"
                          : "No donation requests found",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Check back later for new requests",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                itemCount: donors.length,
                itemBuilder: (context, index) {
                  final request = donors[index];
                  return Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18)),
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 70,
                            height: 70,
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
                                request["blood"] ?? "?",
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  request["patientName"]?.isNotEmpty == true 
                                      ? request["patientName"]! 
                                      : request["name"] ?? "Unknown",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color: Colors.black87),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        request["city"]?.isNotEmpty == true 
                                            ? request["city"]! 
                                            : request["location"] ?? "Location not specified",
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[700],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (request["name"]?.isNotEmpty == true && 
                                    request["patientName"]?.isNotEmpty == true &&
                                    request["name"] != request["patientName"]) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    "Requested by: ${request["name"]!}",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () {
                              String receiverName = request["name"] ?? "there";
                              String patientName = request["patientName"]?.isNotEmpty == true 
                                  ? request["patientName"]! 
                                  : "the patient";
                              _sendEmail(
                                request["email"] ?? "",
                                "Blood Donation Request Accepted",
                                "Hi $receiverName,\n\nI have accepted your blood donation request for $patientName (${request["blood"]}). Please contact me for further details.\n\nThank you!",
                              );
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
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
