import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'services/firestore_services.dart';

class ContactSupportScreen extends StatelessWidget {
  const ContactSupportScreen({super.key});

  Future<void> _createTicket(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final docRef = FirestoreService().userDoc(user.uid).collection('support').doc();
    await docRef.set({
      'userId': user.uid,
      'email': user.email,
      'status': 'open',
      'createdAt': FieldValue.serverTimestamp(),
    });
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Support ticket created')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contact Support')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          ListTile(leading: const Icon(Icons.phone), title: const Text('Call Us'), subtitle: const Text('+1 234 567 890'), onTap: () {}),
          const Divider(),
          ListTile(leading: const Icon(Icons.email), title: const Text('Email Support'), subtitle: const Text('support@myapp.com'), onTap: () {}),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.chat),
            title: const Text('Create Support Ticket'),
            subtitle: const Text('We will respond within 24-48 hours'),
            onTap: () => _createTicket(context),
          ),
        ]),
      ),
    );
  }
}
