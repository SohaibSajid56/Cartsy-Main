import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'cart.dart';
import 'models/cart_item.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final user = FirebaseAuth.instance.currentUser;
  final Map<int, bool> isSelected = {};

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Your Cart")),
        body: const Center(
          child: Text("Please sign in to view your cart."),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Your Cart")),
      body: Cart.items.isEmpty
          ? const Center(child: Text("Your cart is empty."))
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: Cart.items.length,
              itemBuilder: (context, index) {
                final item = Cart.items[index];

                isSelected.putIfAbsent(index, () => false);

                return CheckboxListTile(
                  value: isSelected[index],
                  onChanged: (v) {
                    setState(() => isSelected[index] = v!);
                  },
                  title: Text(item.title),
                  subtitle:
                  Text("Rs. ${item.price.toStringAsFixed(2)}"),
                  secondary: Image.network(
                    item.image,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) =>
                    const Icon(Icons.broken_image, size: 40),
                  ),
                );
              },
            ),
          ),

          // Checkout button moved UP and safe
          SafeArea(
            minimum: const EdgeInsets.only(bottom: 16),
            child: Container(
              padding: const EdgeInsets.all(16),
              color: Colors.grey.shade200,
              child: ElevatedButton(
                onPressed: () {
                  final selectedItems = <CartItem>[];

                  isSelected.forEach((index, selected) {
                    if (selected) selectedItems.add(Cart.items[index]);
                  });

                  if (selectedItems.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Select at least 1 item"),
                      ),
                    );
                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CheckoutScreen(
                        store: {},
                        items: selectedItems,
                      ),
                    ),
                  );
                },
                child: const Text("Checkout Selected"),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
