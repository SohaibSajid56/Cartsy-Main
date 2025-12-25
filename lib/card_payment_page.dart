import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'services/firestore_services.dart';
import 'services/payment_services.dart';

class CardPaymentPage extends StatefulWidget {
  const CardPaymentPage({super.key});

  @override
  State<CardPaymentPage> createState() => _CardPaymentPageState();
}

class _CardPaymentPageState extends State<CardPaymentPage> {
  final brand = TextEditingController();
  final number = TextEditingController();
  final expiry = TextEditingController();
  final cvv = TextEditingController();

  final fs = FirestoreService();
  late final PaymentService svc;

  @override
  void initState() {
    super.initState();
    svc = PaymentService(fs);
    _prefillIfAvailable();
  }

  Future<void> _prefillIfAvailable() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final saved = await svc.paymentsStream(user.uid).first;
    if (saved.docs.isEmpty) return;

    final m = saved.docs.first.data();
    setState(() {
      brand.text = m['brand'] ?? "";
      number.text = "**** **** **** ${m['last4']}";
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Card Payment")),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _input(brand, "Card Brand (Visa / Mastercard)"),
            _input(number, "Card Number"),
            _input(expiry, "Expiry (MM/YY)"),
            _input(cvv, "CVV"),

            const SizedBox(height: 25),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  backgroundColor: Colors.black),
              child: const Text("Save & Continue"),
              onPressed: () async {
                if (user == null) return;

                await svc.addMethod(user.uid, {
                  "brand": brand.text.trim(),
                  "last4": number.text.trim().substring(number.text.length - 4),
                  "token": "fake-token"
                });

                Navigator.pop(context, {
                  "brand": brand.text.trim(),
                  "last4": number.text.trim().substring(number.text.length - 4),
                });
              },
            )
          ],
        ),
      ),
    );
  }

  Widget _input(TextEditingController c, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: c,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
