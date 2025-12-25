import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'services/firestore_services.dart';
import 'services/order_services.dart';
import 'package:flutter/material.dart';
import 'add_address_page.dart';
import 'services/user_address_service.dart';
import 'cart.dart';

import 'payment_method_screen.dart';
import 'delivery_method_page.dart';
import 'models/cart_item.dart';

class CheckoutScreen extends StatefulWidget {
  final Map<String, dynamic> store;
  final List<CartItem> items;

  const CheckoutScreen({
    super.key,
    required this.store,
    required this.items,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _addressService = UserAddressService();

  Map<String, dynamic>? selectedAddress;
  String delivery = "Standard | 3–4 days (Free)";
  String? paymentMethodType; // "cod" | "card"
  Map<String, dynamic>? cardDetails;

  @override
  void initState() {
    super.initState();
    _loadAddress();
  }

  Future<void> _loadAddress() async {
    final list = await _addressService.getAddresses();
    if (list.isNotEmpty) {
      setState(() => selectedAddress = list.last);
    }
  }

  @override
  Widget build(BuildContext context) {
    double itemsTotal =
    widget.items.fold(0, (s, item) => s + item.price);
    double taxes = itemsTotal * 0.10;
    double total = itemsTotal + taxes;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Checkout"),
        centerTitle: true,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section("SHIPPING"),
          _shippingTile(),
          const Divider(),

          _section("DELIVERY"),
          _menuTile(
            text: delivery,
            onTap: () async {
              final r = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DeliveryMethodPage()),
              );
              if (r != null) setState(() => delivery = r);
            },
          ),
          const Divider(),

          _section("PAYMENT"),
          _paymentTile(),
          const Divider(),

          _section("ITEMS"),
          ...widget.items.map(_itemTile).toList(),

          const Divider(),

          _summary("Subtotal (${widget.items.length})",
              "\$${itemsTotal.toStringAsFixed(2)}"),
          _summary("Shipping", "Free"),
          _summary("Taxes", "\$${taxes.toStringAsFixed(2)}"),

          const Divider(),
          _summary("TOTAL", "\$${total.toStringAsFixed(2)}", bold: true),
        ],
      ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(55),
            backgroundColor: Colors.black,
          ),
          child: const Text("Place Order", style: TextStyle(fontSize: 17)),
          onPressed: _placeOrder,
        ),
      ),
    );
  }

  // UI Helpers ------------------------------------------------------

  Widget _section(String t) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Text(
      t,
      style: const TextStyle(
          fontSize: 13,
          letterSpacing: 1,
          color: Colors.grey,
          fontWeight: FontWeight.bold),
    ),
  );

  Widget _menuTile({
    required String text,
    required VoidCallback onTap,
  }) {
    return ListTile(
      title: Text(text),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  Widget _shippingTile() {
    return ListTile(
      title: Text(
        selectedAddress != null
            ? "${selectedAddress!['street']}, ${selectedAddress!['city']}"
            : "Add Shipping Address",
      ),
      subtitle: selectedAddress != null
          ? Text(
          "${selectedAddress!['fullName']} • ${selectedAddress!['phone']}")
          : null,
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () async {
        final r = await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddAddressPage()),
        );
        if (r == true) _loadAddress();
      },
    );
  }

  Widget _paymentTile() {
    String text;

    if (paymentMethodType == "cod") {
      text = "Cash on Delivery";
    } else if (paymentMethodType == "card") {
      text = "${cardDetails!['brand']} •••• ${cardDetails!['last4']}";
    } else {
      text = "Select payment method";
    }

    return ListTile(
      title: Text(text),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () async {
        final r = await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PaymentMethodsScreen()),
        );

        if (r == null) return;

        setState(() {
          paymentMethodType = r["method"];
          cardDetails = r["card"];
        });
      },
    );
  }

  Widget _itemTile(CartItem item) {
    return ListTile(
      leading: Image.network(
        item.image,
        width: 55,
        height: 55,
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) => const Icon(Icons.broken_image, size: 40),
      ),
      title: Text(item.title),
      trailing: Text("\$${item.price.toStringAsFixed(2)}"),
    );
  }


  Widget _summary(String key, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(key,
              style:
              TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
          Text(value,
              style:
              TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }

  // Order Logic ------------------------------------------------------

  void _placeOrder() async {
    if (selectedAddress == null) {
      _err("Please add a shipping address");
      return;
    }

    if (paymentMethodType == null) {
      _err("Please select a payment method");
      return;
    }

    final user = FirebaseAuth.instance.currentUser!;
    final fs = FirestoreService();
    final ordersService = OrdersService(fs);

    double itemsTotal = widget.items.fold(0, (s, item) => s + item.price);
    double taxes = itemsTotal * 0.10;
    double total = itemsTotal + taxes;

    await ordersService.createOrder(
      user.uid,
      {
        "items": widget.items.map((item) => {
          "title": item.title,
          "price": item.price,
          "image": item.image,
        }).toList(),
        "address": selectedAddress!,
        "paymentMethod": paymentMethodType!,
        "total": total,
        "status": "placed",
        "createdAt": FieldValue.serverTimestamp(),
      },
    );


    // Clear cart
    for (var item in widget.items) {
      Cart.remove(item);
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const _OrderDone()),
    );
  }



  void _err(String msg) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(msg)));
}

class _OrderDone extends StatelessWidget {
  const _OrderDone({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, size: 100, color: Colors.green),
            const SizedBox(height: 20),
            const Text("Order Successful!",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text("Your order has been placed."),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                Navigator.pushNamedAndRemoveUntil(
                    context, "/home", (route) => false);
              },
              child: const Text("Continue Shopping"),
            )
          ],
        ),
      ),
    );
  }
}
