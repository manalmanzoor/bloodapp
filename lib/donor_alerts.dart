import 'package:flutter/material.dart';

class DonorAlerts extends StatelessWidget {
  const DonorAlerts({super.key});

  @override
  Widget build(BuildContext context) {
    final List<String> notifications = [
      "New blood request in Shifa Hospital",
      "Your donation was successfully logged",
      "Reminder: Upcoming blood donation camp at PIMS",
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
        backgroundColor: const Color(0xFFE53935),
      ),
      body: ListView.builder(
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          return ListTile(
            leading: const Icon(Icons.notifications, color: Color(0xFFE53935)),
            title: Text(notifications[index]),
          );
        },
      ),
    );
  }
}
