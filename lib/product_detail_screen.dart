import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'cart.dart';
import 'models/cart_item.dart';
import 'services/wishlist.dart';
import 'services/feedback_services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'checkout_screen.dart'; // <-- Your checkout screen

class ProductDetailScreen extends StatefulWidget {
  final Map<String, dynamic> product;

  const ProductDetailScreen({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final TextEditingController reviewCtrl = TextEditingController();
  int selectedRating = 5;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final reviewService = FeedbackService();
    final product = widget.product;
    final productId = product["id"].toString();

    return Scaffold(
      appBar: AppBar(
        title: Text(product['title'] ?? 'Product'),
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // IMAGE
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              product['image'] ?? '',
              height: 260,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
              const Icon(Icons.image_not_supported, size: 80),
            ),
          ),

          const SizedBox(height: 16),

          // TITLE
          Text(
            product['title'] ?? '',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            "Category: ${product['category'] ?? 'Unknown'}",
            style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
          ),

          const SizedBox(height: 12),

          Text(
            "Rs. ${product['price']}",
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          Text(
            product['description'] ?? 'No description available.',
            style: const TextStyle(fontSize: 16, height: 1.4),
          ),

          const SizedBox(height: 25),

          // BUTTON ROW --------------------------------------------------------------
          Row(
            children: [
              // ADD TO CART
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    if (user == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Please login first.")),
                      );
                      return;
                    }

                    Cart.add(
                      CartItem(
                        title: product['title'],
                        price: (product['price'] as num).toDouble(),
                        image: product['image'],
                      ),
                    );

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("${product['title']} added to cart!")),
                    );
                  },
                  child: const Text("Add to Cart"),
                ),
              ),

              const SizedBox(width: 10),

              // BUY NOW
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                  onPressed: () {
                    if (user == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Please login first.")),
                      );
                      return;
                    }

                    // Navigate to checkout
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CheckoutScreen(
                          store: {}, // ← if needed
                          items: [
                            CartItem(
                              title: product["title"],
                              price: (product["price"] as num).toDouble(),
                              image: product["image"],
                            )
                          ],
                        ),
                      ),
                    );
                  },
                  child: const Text("Buy Now"),
                ),
              ),

              const SizedBox(width: 10),

              // WISHLIST
              Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: const Icon(Icons.favorite_border, color: Colors.red),
                  onPressed: () async {
                    if (user == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Please login first.")),
                      );
                      return;
                    }

                    final svc = WishlistService();
                    await svc.add({
                      "id": productId,
                      "title": product["title"],
                      "price": product["price"],
                      "image": product["image"],
                      "category": product["category"],
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Added to wishlist")),
                    );
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 30),

          // --------------------- REVIEW SECTION ---------------------

          const Text(
            "Reviews",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          // WRITE REVIEW BOX
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey.shade100,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Write a review:"),

                TextField(
                  controller: reviewCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: "Enter your review…",
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 10),

                // Rating stars
                Row(
                  children: List.generate(5, (i) {
                    return IconButton(
                      icon: Icon(
                        Icons.star,
                        color: i < selectedRating ? Colors.amber : Colors.grey,
                      ),
                      onPressed: () {
                        setState(() => selectedRating = i + 1);
                      },
                    );
                  }),
                ),

                ElevatedButton(
                  onPressed: () async {
                    if (user == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Please login first.")),
                      );
                      return;
                    }

                    if (reviewCtrl.text.trim().isEmpty) return;

                    await reviewService.addReview(
                      productId,
                      reviewCtrl.text.trim(),
                      selectedRating,
                    );

                    reviewCtrl.clear();

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Review added!")),
                    );
                  },
                  child: const Text("Submit Review"),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // LIST OF REVIEWS
          StreamBuilder(
            stream: reviewService.streamReviews(productId),
            builder: (context,
                AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snap.data!.docs;

              if (docs.isEmpty) {
                return const Text("No reviews yet.");
              }

              return Column(
                children: docs.map((d) {
                  final data = d.data();
                  return ListTile(
                    leading: const Icon(Icons.account_circle, size: 40),
                    title: Text(data["userName"] ?? "User"),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: List.generate(
                            5,
                                (i) => Icon(
                              Icons.star,
                              size: 18,
                              color: i < (data["rating"] ?? 0)
                                  ? Colors.amber
                                  : Colors.grey,
                            ),
                          ),
                        ),
                        Text(data["comment"] ?? ""),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
