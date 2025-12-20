import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

class ViewDonors extends StatefulWidget {
  const ViewDonors({super.key});

  @override
  State<ViewDonors> createState() => _ViewDonorsState();
}

class _ViewDonorsState extends State<ViewDonors> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Available Donors"),
        backgroundColor: Colors.redAccent,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("users")
            .where("role", isEqualTo: "Donor") // Only donors
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No donors available yet."));
          }

          final donors = snapshot.data!.docs;

          return ListView.builder(
            itemCount: donors.length,
            itemBuilder: (context, index) {
              final donorDoc = donors[index];
              // Safely get data from document
              Map<String, dynamic>? donorData = donorDoc.data() as Map<String, dynamic>?;
              if (donorData == null) {
                return const SizedBox.shrink();
              }
              
              String email = donorData["email"]?.toString() ?? "";
              String name = donorData["name"]?.toString() ?? "";
              String bloodGroup = donorData["bloodGroup"]?.toString() ?? "N/A";
              String address = donorData["address"]?.toString() ?? "N/A";
              
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 2,
                child: ListTile(
                  leading: const Icon(Icons.person, color: Colors.redAccent),
                  title: Text(name),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Blood Group: $bloodGroup"),
                      Text("City: $address"),
                    ],
                  ),
                  trailing: ElevatedButton(
                    onPressed: () async {
                      if (email.isNotEmpty) {
                        final Uri emailUri = Uri(
                          scheme: 'mailto',
                          path: email,
                          query: 'subject=${Uri.encodeComponent("Blood Donation Request")}&body=${Uri.encodeComponent("Hi $name,\n\nI request for blood donation. Please let me know if you can help.\n\nThank you!")}',
                        );

                        if (await canLaunchUrl(emailUri)) {
                          await launchUrl(emailUri, mode: LaunchMode.externalApplication);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Could not open email app')),
                          );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text("Contact"),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
