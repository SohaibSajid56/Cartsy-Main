// lib/wishlist_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'services/wishlist.dart';
import 'cart.dart';
import 'product_model.dart';
import 'models/cart_item.dart';
import 'services/wishlist.dart';


class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(body: Center(child: Text('Not signed in')));
    }
    final svc = WishlistService();

    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: svc.stream(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) return const Center(child: Text('Your wishlist is empty'));

          // Grid layout, nice card per product
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.66,
            ),
            itemBuilder: (context, i) {
              final d = docs[i];
              final data = d.data();
              final title = data['title'] ?? '';
              final image = data['image'];
              final price = data['price']?.toString() ?? '';

              return Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                        child: image != null
                            ? (image.toString().startsWith('http')
                            ? Image.network(image, fit: BoxFit.cover, width: double.infinity)
                            : Image.asset(image, fit: BoxFit.cover, width: double.infinity))
                            : Container(color: Colors.grey[200], child: const Icon(Icons.image, size: 48)),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(
                        price.isNotEmpty ? '\$${double.tryParse(price)?.toStringAsFixed(2) ?? price}' : '',
                        style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () async {
                              await svc.remove(d.id);
                            },
                            child: const Text(
                              'Remove',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              final p = ProductModel(
                                image: image ?? '',
                                title: title,
                                price: double.tryParse(price) ?? 0,
                                rating: 0,
                                reviews: 0,
                                category: "wishlist",
                              );

                              Cart.add(
                                CartItem(
                                  title: p.title,
                                  price: p.price,
                                  image: p.image,
                                ),
                              );

                              ScaffoldMessenger.of(context)
                                  .showSnackBar(const SnackBar(content: Text('Added to cart')));
                              },
                              child: const Text(
                                'Add',
                                overflow: TextOverflow.ellipsis,
                              ),
                          ),
                        ),
                      ],
                    ),


                    const SizedBox(height: 8),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
