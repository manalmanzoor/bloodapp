import 'package:flutter/material.dart';

class DonorCampaigns extends StatelessWidget {
  const DonorCampaigns({super.key});

  @override
  Widget build(BuildContext context) {
    const redTheme = Color(0xFFE53935);

    final List<Map<String, dynamic>> campaigns = [
      {
        "title": "Save a Life, Donate Blood",
        "description": "Every donation can save up to three lives. Your blood donation helps patients in need of surgery, cancer treatment, chronic illnesses, and traumatic injuries.",
        "icon": Icons.favorite,
        "color": Colors.red,
      },
      {
        "title": "Be a Hero Today",
        "description": "It takes less than 15 minutes to donate blood. One donation can help multiple patients. Become a regular donor and make a lasting impact in your community.",
        "icon": Icons.stars,
        "color": Colors.orange,
      },
      {
        "title": "Your Blood Replenishes Quickly",
        "description": "Your body replaces the donated blood within 24-48 hours. You can donate blood every 8-12 weeks. Regular donation is safe and beneficial for your health.",
        "icon": Icons.refresh,
        "color": Colors.green,
      },
      {
        "title": "Help Cancer Patients",
        "description": "Cancer patients often need blood transfusions during chemotherapy. Your donation provides crucial support to those fighting cancer and helps them recover.",
        "icon": Icons.healing,
        "color": Colors.purple,
      },
      {
        "title": "Emergency Situations",
        "description": "Accidents and emergencies happen every day. Having a ready supply of blood can mean the difference between life and death. Your donation saves lives in critical moments.",
        "icon": Icons.emergency,
        "color": Colors.redAccent,
      },
      {
        "title": "Safe and Simple Process",
        "description": "Blood donation is a simple, safe process. Trained medical professionals ensure your safety throughout the process. There's minimal discomfort and maximum impact.",
        "icon": Icons.security,
        "color": Colors.blue,
      },
    ];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Blood Donation Campaigns',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: redTheme,
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: campaigns.length,
        itemBuilder: (context, index) {
          final campaign = campaigns[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    campaign["color"] as Color,
                    (campaign["color"] as Color).withOpacity(0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      campaign["icon"] as IconData,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          campaign["title"] as String,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          campaign["description"] as String,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

