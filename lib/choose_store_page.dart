import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ChooseStorePage extends StatelessWidget {
  const ChooseStorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Choose Store")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('stores').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final data = docs[i].data() as Map<String, dynamic>;

              return ListTile(
                leading: const Icon(Icons.store_mall_directory),
                title: Text(data['name']),
                subtitle: Text("${data['street']}, ${data['city']}\nPhone: ${data['phone']}"),
                isThreeLine: true,
                onTap: () {
                  Navigator.pop(context, docs[i]); // return selected store
                },
              );
            },
          );
        },
      ),
    );
  }
}
