import 'package:flutter/material.dart';

class DonorBank extends StatelessWidget {
  const DonorBank({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> banks = [
      {"name": "PIMS (Pakistan Institute of Medical Sciences)", "city": "Islamabad"},
      {"name": "Shifa International Hospital", "city": "Islamabad"},
      {"name": "Liaquat National Hospital", "city": "Karachi"},
      {"name": "Indus Hospital", "city": "Karachi"},
      {"name": "Aga Khan University Hospital (AKUH)", "city": "Karachi"},
      {"name": "Combined Military Hospital (CMH)", "city": "Rawalpindi"},
      {"name": "Mayo Hospital", "city": "Lahore"},
      {"name": "Services Hospital", "city": "Lahore"},
      {"name": "Jinnah Hospital", "city": "Lahore"},
      {"name": "Fatima Jinnah Medical University", "city": "Lahore"},
      {"name": "JPMC (Jinnah Postgraduate Medical Centre)", "city": "Karachi"},
      {"name": "Civil Hospital", "city": "Karachi"},
      {"name": "Civil Hospital", "city": "Lahore"},
      {"name": "Bahawal Victoria Hospital", "city": "Bahawalpur"},
      {"name": "Nishtar Hospital", "city": "Multan"},
      {"name": "Khyber Teaching Hospital", "city": "Peshawar"},
      {"name": "Lady Reading Hospital", "city": "Peshawar"},
      {"name": "Ayub Teaching Hospital", "city": "Abbottabad"},
      {"name": "Faisalabad Institute of Cardiology", "city": "Faisalabad"},
      {"name": "Allied Hospital", "city": "Faisalabad"},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Select a Bank"),
        backgroundColor: const Color(0xFFE53935),
      ),
      body: ListView.builder(
        itemCount: banks.length,
        itemBuilder: (context, index) {
          final bank = banks[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: ListTile(
              leading: const Icon(Icons.local_hospital, color: Colors.redAccent),
              title: Text(bank["name"]!),
              subtitle: Text(bank["city"]!),
              trailing: const Icon(Icons.keyboard_arrow_right),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("${bank["name"]} in ${bank["city"]} selected")),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
