import 'package:flutter/material.dart';

class DeliveryMethodPage extends StatelessWidget {
  const DeliveryMethodPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select Delivery")),
      body: ListView(
        children: [
          ListTile(
            title: const Text("Standard Delivery"),
            subtitle: const Text("3 – 4 days • Free"),
            onTap: () => Navigator.pop(context, "Standard | 3–4 days (Free)"),
          ),
          ListTile(
            title: const Text("Express Delivery"),
            subtitle: const Text("1 – 2 days • \$4.99"),
            onTap: () => Navigator.pop(context, "Express | 1–2 days (\$4.99)"),
          ),
        ],
      ),
    );
  }
}
