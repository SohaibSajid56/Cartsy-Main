import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'services/firestore_services.dart';
import 'services/order_services.dart';

class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return Scaffold(body: Center(child: Text('Not signed in')));

    final fs = FirestoreService();
    final ordersService = OrdersService(fs);

    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: StreamBuilder<QuerySnapshot>(
        stream: ordersService.ordersStream(user.uid),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) return const Center(child: Text('No orders yet'));

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final d = docs[i];
              final data = d.data() as Map<String, dynamic>;
              final status = data['status'] ?? 'unknown';
              final created = (data['createdAt'] as Timestamp?)?.toDate();
              final total = data['total'] ?? 0;

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.receipt_long),
                  title: Text('Order ${d.id.substring(0,6)}'),
                  subtitle: Text('Placed: ${created != null ? created.toLocal().toString().split(" ").first : "—"}'),
                  trailing: Chip(label: Text(status.toString())),
                  onTap: () => showModalBottomSheet(
                    context: context,
                    builder: (_) => Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Order ID: ${d.id}'),
                        const SizedBox(height: 8),
                        Text('Total: \$${total.toString()}'),
                        const SizedBox(height: 8),
                        Text('Status: $status'),
                      ]),
                    ),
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
