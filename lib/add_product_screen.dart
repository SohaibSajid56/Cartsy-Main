import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final TextEditingController title = TextEditingController();
  final TextEditingController price = TextEditingController();
  final TextEditingController category = TextEditingController();
  final TextEditingController description = TextEditingController();
  final TextEditingController imageUrl = TextEditingController();

  final List<String> categories = [
    "Mobile Phones",
    "Electronics",
    "Fashion",
    "Bikes",
    "Groceries",
    "Cars",
    "Pets",
    "Home Appliances",
    "Furniture",
    "Sports & Fitness",
    "Toys and Kids",
    "Books",
    "Beauty & Health",
    "Others",
  ];

  bool isFeatured = false;
  bool saving = false;

  Future<void> saveProduct() async {
    if (title.text.isEmpty ||
        price.text.isEmpty ||
        category.text.isEmpty ||
        description.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields except image")),
      );
      return;
    }

    setState(() => saving = true);

    final String finalImageUrl = imageUrl.text.trim().isEmpty
        ? "https://via.placeholder.com/300?text=No+Image"
        : imageUrl.text.trim();

    await FirebaseFirestore.instance.collection("products").add({
      "title": title.text.trim(),
      "price": double.tryParse(price.text.trim()) ?? 0.0,
      "category": category.text.trim(),
      "description": description.text.trim(),
      "image": finalImageUrl,
      "featured": isFeatured,
      "createdAt": FieldValue.serverTimestamp(),
    });

    setState(() => saving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Product saved successfully")),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Product")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: imageUrl,
              decoration: const InputDecoration(
                labelText: "Image URL (optional)",
                hintText: "Leave empty to use default image",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: title,
              decoration: const InputDecoration(
                labelText: "Product Title",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: price,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Price",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: "Category",
                border: OutlineInputBorder(),
              ),
              items: categories.map((cat) {
                return DropdownMenuItem(
                  value: cat,
                  child: Text(cat),
                );
              }).toList(),
              onChanged: (value) {
                category.text = value!;
              },
            ),
            const SizedBox(height: 12),

            TextField(
              controller: description,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Description",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Checkbox(
                  value: isFeatured,
                  onChanged: (v) {
                    setState(() => isFeatured = v!);
                  },
                ),
                const Text("Featured Product"),
              ],
            ),

            const SizedBox(height: 20),

            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: saving ? null : saveProduct,
                child: saving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Save Product"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
