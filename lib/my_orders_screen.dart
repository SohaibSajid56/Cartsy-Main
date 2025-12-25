import 'package:flutter/material.dart';

class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Orders"),
        centerTitle: true,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 5, // sample items
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          return Card(
            child: ListTile(
              leading: const Icon(Icons.receipt_long, size: 40),
              title: Text("Order #${1000 + index}"),
              subtitle: const Text("Placed on Jan 12, 2025"),
              trailing: Chip(
                label: Text(
                  index % 2 == 0 ? "Delivered" : "Processing",
                  style: const TextStyle(color: Colors.white),
                ),
                backgroundColor:
                index % 2 == 0 ? Colors.green : Colors.orange,
              ),
              onTap: () {},
            ),
          );
        },
      ),
    );
  }
}
