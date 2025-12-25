import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'services/firestore_services.dart';
import 'services/address_services.dart';

class AddressBookScreen extends StatefulWidget {
  const AddressBookScreen({super.key});

  @override
  State<AddressBookScreen> createState() => _AddressBookScreenState();
}

class _AddressBookScreenState extends State<AddressBookScreen> {
  final _fs = FirestoreService();
  late final AddressService _svc;

  @override
  void initState() {
    super.initState();
    _svc = AddressService(_fs);
  }

  Future<void> _showForm({DocumentSnapshot? doc}) async {
    final isEdit = doc != null;
    final data = doc?.data() as Map<String, dynamic>?;
    final label = TextEditingController(text: data?['label'] ?? '');
    final street = TextEditingController(text: data?['street'] ?? '');
    final city = TextEditingController(text: data?['city'] ?? '');
    final phone = TextEditingController(text: data?['phone'] ?? '');

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isEdit ? 'Edit Address' : 'Add Address'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: label, decoration: const InputDecoration(labelText: 'Label')),
              TextField(controller: street, decoration: const InputDecoration(labelText: 'Street')),
              TextField(controller: city, decoration: const InputDecoration(labelText: 'City')),
              TextField(controller: phone, decoration: const InputDecoration(labelText: 'Phone')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final user = FirebaseAuth.instance.currentUser;
              if (user == null) return;
              final payload = {
                'label': label.text.trim(),
                'street': street.text.trim(),
                'city': city.text.trim(),
                'phone': phone.text.trim(),
              };
              if (isEdit) {
                await _svc.updateAddress(user.uid, doc!.id, payload);
              } else {
                await _svc.addAddress(user.uid, payload);
              }
              if (!mounted) return;
              Navigator.pop(context);
            },
            child: const Text('Save'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Scaffold(body: Center(child: Text('Not signed in')));

    final stream = _svc.streamAddresses(user.uid);

    return Scaffold(
      appBar: AppBar(title: const Text('Address Book')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: stream,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) return const Center(child: Text('No saved addresses'));

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final d = docs[i];
              final data = d.data() as Map<String, dynamic>;
              return Card(
                child: ListTile(
                  title: Text(data['label'] ?? 'Address'),
                  subtitle: Text('${data['street'] ?? ''}\n${data['city'] ?? ''}\n${data['phone'] ?? ''}'),
                  isThreeLine: true,
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(icon: const Icon(Icons.edit), onPressed: () => _showForm(doc: d)),
                    IconButton(icon: const Icon(Icons.delete), onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Delete address?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                            ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        await _svc.deleteAddress(user.uid, d.id);
                      }
                    }),
                  ]),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
