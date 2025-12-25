import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'services/store_service.dart';

class AdminStorePage extends StatefulWidget {
  const AdminStorePage({super.key});

  @override
  State<AdminStorePage> createState() => _AdminStorePageState();
}

class _AdminStorePageState extends State<AdminStorePage> {
  final _service = StoreService();

  // Add/Edit store pop-up form
  Future<void> _showStoreForm({DocumentSnapshot? doc}) async {
    final isEditing = doc != null;
    final data = doc?.data() as Map<String, dynamic>?;

    final name = TextEditingController(text: data?['name'] ?? '');
    final street = TextEditingController(text: data?['street'] ?? '');
    final city = TextEditingController(text: data?['city'] ?? '');
    final phone = TextEditingController(text: data?['phone'] ?? '');

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isEditing ? 'Edit Store Location' : 'Add Store Location'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: name, decoration: const InputDecoration(labelText: 'Store Name')),
              TextField(controller: street, decoration: const InputDecoration(labelText: 'Street')),
              TextField(controller: city, decoration: const InputDecoration(labelText: 'City')),
              TextField(controller: phone, decoration: const InputDecoration(labelText: 'Phone Number')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final payload = {
                "name": name.text.trim(),
                "street": street.text.trim(),
                "city": city.text.trim(),
                "phone": phone.text.trim(),
              };

              if (isEditing) {
                await _service.updateStore(doc!.id, payload);
              } else {
                await _service.addStore(payload);
              }

              if (!mounted) return;
              Navigator.pop(context);
            },
            child: Text(isEditing ? 'Update' : 'Add'),
          )
        ],
      ),
    );
  }

  // Delete confirmation
  Future<void> _deleteStore(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Store Location?"),
        content: const Text("This action cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Delete")),
        ],
      ),
    );

    if (confirm == true) {
      await _service.deleteStore(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin — Store Locations"),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add_location),
        onPressed: () => _showStoreForm(),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _service.streamStores(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                "No store locations added yet",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              return Card(
                elevation: 3,
                child: ListTile(
                  leading: const Icon(Icons.store_mall_directory, size: 40, color: Colors.blue),
                  title: Text(data['name'] ?? "Store Name",
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    "${data['street']}\n${data['city']}\nPhone: ${data['phone']}",
                    style: const TextStyle(height: 1.3),
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.edit), onPressed: () => _showStoreForm(doc: doc)),
                      IconButton(icon: const Icon(Icons.delete), onPressed: () => _deleteStore(doc.id)),
                    ],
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
