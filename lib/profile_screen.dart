import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'wishlist_screen.dart';
import 'sign_in_screen.dart';
import 'payment_method_screen.dart';
import 'my_order_screen.dart';
import 'contact_support_screen.dart';
import 'address_book_screen.dart';
import 'send_feedback_screen.dart';
import 'admin_store_page.dart';
import 'admin_config.dart';
import 'add_product_screen.dart';



class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? _userName;
  String? _photoUrl;
  File? _localImageFile;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  /// LOAD PROFILE
  Future<void> _loadProfile() async {
    final User? user = _auth.currentUser;
    if (user == null) return;

    // 1. Load local image FIRST (so it always overrides Firebase)
    final prefs = await SharedPreferences.getInstance();
    final localPath = prefs.getString("local_profile_image");

    if (localPath != null && File(localPath).existsSync()) {
      setState(() {
        _localImageFile = File(localPath);
      });
    }

    // 2. Load Firebase profile NEXT
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (doc.exists && doc.data() != null && doc.data()!['profile'] != null) {
        final profile = doc.data()!['profile'];

        setState(() {
          _userName = profile['displayName'] ?? user.displayName ?? "User";
          _photoUrl = profile['photoUrl'] ?? user.photoURL;
        });
        return;
      }
    } catch (_) {}

    // 3. Fallback to stored username
    setState(() {
      _userName =
          prefs.getString('name_${user.email}') ?? user.displayName ?? "User";
      _photoUrl = user.photoURL;
    });
  }


  /// SAVE USER NAME
  Future<void> _saveUserName(String name) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      "profile": {
        "displayName": name,
        "photoUrl": _photoUrl,
        "email": user.email,
      }
    }, SetOptions(merge: true));

    await user.updateDisplayName(name);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('name_${user.email}', name);

    setState(() {
      _userName = name;
    });
  }

  /// PICK & UPLOAD PHOTO
  Future<void> _pickImageLocal() async {
    final ImagePicker picker = ImagePicker();
    final XFile? picked =
    await picker.pickImage(source: ImageSource.gallery, imageQuality: 75);

    if (picked == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("local_profile_image", picked.path);

    setState(() {
      _localImageFile = File(picked.path);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Profile picture updated")),
    );
  }


  /// NAME EDIT POPUP
  void _editNameDialog() {
    final controller = TextEditingController(text: _userName);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Change Your Name"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: "Enter new name",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                await _saveUserName(name);
                if (!mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Name updated")),
                );
              }
            },
            child: const Text("Save"),
          )
        ],
      ),
    );
  }

  /// MAIN UI
  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        centerTitle: true,
        elevation: 1,
      ),
      body: user == null
          ? _buildGuestView()
          : _buildProfileView(context, user),
    );
  }

  /// LOGGED-IN VIEW
  Widget _buildProfileView(BuildContext context, User user) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: _pickImageLocal,
              child: CircleAvatar(
                radius: 40,
                backgroundImage: _localImageFile != null
                    ? FileImage(_localImageFile!)
                    : (_photoUrl != null && _photoUrl!.isNotEmpty
                    ? NetworkImage(_photoUrl!)
                    : const AssetImage('assets/images/profile_placeholder.png')
                as ImageProvider),
              ),
            ),


            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _userName ?? "User",
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: _editNameDialog,
                      ),
                    ],
                  ),
                  Text(
                    user.email ?? "",
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            )
          ],
        ),

        const SizedBox(height: 25),

        _option(
          icon: Icons.shopping_bag_outlined,
          label: "My Orders",
          page: const MyOrdersScreen(),
        ),
        _option(
          icon: Icons.location_on_outlined,
          label: "Address Book",
          page: const AddressBookScreen(),
        ),
        _option(
          icon: Icons.payment_outlined,
          label: "Payment Methods",
          page: const PaymentMethodsScreen(),
        ),
        _option(
          icon: Icons.favorite_border,
          label: "Wishlist",
          page: const WishlistScreen(),
        ),
        _option(
          icon: Icons.feedback_outlined,
          label: "Send Feedback",
          page: const SendFeedbackScreen(productId: "app_feedback"),
        ),
        _option(
          icon: Icons.support_agent_outlined,
          label: "Contact Support",
          page: const ContactSupportScreen(),
        ),

        // ⭐ ADMIN OPTION (visible only to your email)
        if (AdminConfig.adminEmails.contains(user.email))
          _option(
            icon: Icons.add_box_outlined,
            label: "Add Product",
            page: AddProductScreen(),
          ),



        const Divider(height: 40),

        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            minimumSize: const Size.fromHeight(50),
          ),
          onPressed: () async {
            await _auth.signOut();
            if (!mounted) return;
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const SignInScreen()),
            );
          },
          icon: const Icon(Icons.logout),
          label: const Text("Sign Out"),
        ),
      ],
    );
  }

  /// OPTION TILE (fixed + inside class)
  Widget _option({
    required IconData icon,
    required String label,
    required Widget page,
  }) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: Colors.blue),
          title: Text(label),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () =>
              Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
        ),
        const Divider(height: 1),
      ],
    );
  }

  /// GUEST VIEW
  Widget _buildGuestView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.person_outline, size: 80, color: Colors.grey),
          const SizedBox(height: 20),
          const Text("You are not signed in",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Text("Sign in to manage your profile and orders.",
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
