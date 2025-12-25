import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'services/firestore_services.dart';
import 'services/payment_services.dart';
import 'card_payment_page.dart';

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  final fs = FirestoreService();
  late final PaymentService svc;

  @override
  void initState() {
    super.initState();
    svc = PaymentService(fs);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Scaffold(body: Center(child: Text("Not logged in")));

    return Scaffold(
      appBar: AppBar(title: const Text("Payment Method")),
      body: Column(
        children: [
          /// CASH ON DELIVERY OPTION
          ListTile(
            leading: const Icon(Icons.money),
            title: const Text("Cash on Delivery"),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.pop(context, {"method": "cod"}),
          ),

          const Divider(height: 1),

          /// SAVED CARD + ADD NEW
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: svc.paymentsStream(user.uid),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snap.data!.docs;

                return ListView(
                  children: [
                    if (docs.isNotEmpty)
                      ...docs.map((d) {
                        final m = d.data() as Map<String, dynamic>;
                        return ListTile(
                          leading: const Icon(Icons.credit_card),
                          title: Text("${m['brand']} •••• ${m['last4']}"),
                          subtitle: Text("Saved card"),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () {
                            Navigator.pop(context, {
                              "method": "card",
                              "card": m,
                            });
                          },
                        );
                      }),

                    /// ADD NEW CARD BUTTON
                    ListTile(
                      leading: const Icon(Icons.add_card),
                      title: const Text("Add New Card"),
                      onTap: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const CardPaymentPage()),
                        );

                        if (result != null) {
                          Navigator.pop(context, {
                            "method": "card",
                            "card": result,
                          });
                        }
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
