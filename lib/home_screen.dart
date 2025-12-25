import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'navbar.dart';
import 'hero_section.dart';
import 'category_card.dart';
import 'product_card.dart';
import 'footer.dart';
import 'category_model.dart';
import 'category_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _featuredKey = GlobalKey();

  late AnimationController _heroAnimationController;
  late AnimationController _categoryAnimationController;
  late AnimationController _productAnimationController;

  late Animation<double> _heroAnimation;
  late Animation<double> _categoryAnimation;
  late Animation<double> _productAnimation;

  @override
  void initState() {
    super.initState();

    _heroAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _heroAnimation =
        CurvedAnimation(parent: _heroAnimationController, curve: Curves.easeIn);
    _heroAnimationController.forward();

    _categoryAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _categoryAnimation = CurvedAnimation(
        parent: _categoryAnimationController, curve: Curves.easeIn);
    _categoryAnimationController.forward();

    _productAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _productAnimation =
        CurvedAnimation(parent: _productAnimationController, curve: Curves.easeIn);
    _productAnimationController.forward();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _heroAnimationController.dispose();
    _categoryAnimationController.dispose();
    _productAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = _buildCategories();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const Navbar(),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeTransition(
              opacity: _heroAnimation,
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: HeroSection(onShopNow: _scrollToFeatured),
              ),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const Text(
                    "Shop by Category",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Explore our wide range of product categories",
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            FadeTransition(
              opacity: _categoryAnimation,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: categories.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 20,
                    crossAxisSpacing: 20,
                    childAspectRatio: 0.78,
                  ),
                  itemBuilder: (context, index) {
                    final c = categories[index];

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CategoryScreen(
                              categoryName: c.title,
                            ),
                          ),
                        );
                      },
                      child: CategoryCard(
                        icon: c.icon,
                        title: c.title,
                        tagline: c.tagline,
                        gradient: c.gradient,
                      ),
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 30),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const Text("Featured Products",
                      style: TextStyle(
                          fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text("Check out our best deals",
                      style: TextStyle(color: Colors.grey.shade600)),
                ],
              ),
            ),

            const SizedBox(height: 16),

            FadeTransition(
              opacity: _productAnimation,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: StreamBuilder(
                  key: _featuredKey,
                  stream: FirebaseFirestore.instance
                      .collection("products")
                      .where("featured", isEqualTo: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final docs = snapshot.data!.docs;

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: docs.length,
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: 0.66,
                      ),
                      itemBuilder: (context, index) {
                        final p = docs[index].data() as Map<String, dynamic>;
                        p["id"] = docs[index].id;  // attach firestore document ID
                        return ProductCard(data: p);
                      },
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 20),
            const Footer(),
          ],
        ),
      ),
    );
  }

  void _scrollToFeatured() {
    Scrollable.ensureVisible(
      _featuredKey.currentContext!,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeInOut,
    );
  }

  List<CategoryModel> _buildCategories() {
    return [
      CategoryModel(
        icon: Icons.smartphone,
        title: "Mobile Phones",
        tagline: "Stay Connected",
        gradient: [Colors.deepPurple, Colors.purpleAccent],
      ),
      CategoryModel(
        icon: Icons.laptop,
        title: "Electronics",
        tagline: "Smart Living",
        gradient: [Colors.blue, Colors.blueAccent],
      ),
      CategoryModel(
        icon: Icons.checkroom,
        title: "Fashion",
        tagline: "Style Your Way",
        gradient: [Colors.orange, Colors.deepOrange],
      ),
      CategoryModel(
        icon: Icons.pedal_bike,
        title: "Bikes",
        tagline: "Ride with Passion",
        gradient: [Colors.red, Colors.redAccent],
      ),

      // NEW CATEGORIES
      CategoryModel(
        icon: Icons.shopping_cart,
        title: "Groceries",
        tagline: "Daily Essentials",
        gradient: [Colors.green, Colors.lightGreen],
      ),
      CategoryModel(
        icon: Icons.directions_car,
        title: "Cars",
        tagline: "Buy & Sell Cars",
        gradient: [Colors.grey, Colors.blueGrey],
      ),
      CategoryModel(
        icon: Icons.kitchen,
        title: "Home Appliances",
        tagline: "Upgrade Your Home",
        gradient: [Colors.cyan, Colors.teal],
      ),
      CategoryModel(
        icon: Icons.chair,
        title: "Furniture",
        tagline: "Comfort & Style",
        gradient: [Colors.brown, Colors.brown],
      ),
      CategoryModel(
        icon: Icons.sports_soccer,
        title: "Sports & Fitness",
        tagline: "Gear Up",
        gradient: [Colors.indigo, Colors.indigoAccent],
      ),
      CategoryModel(
        icon: Icons.child_care,
        title: "Toys & Kids",
        tagline: "Fun for Everyone",
        gradient: [Colors.pink, Colors.pinkAccent],
      ),
      CategoryModel(
        icon: Icons.menu_book,
        title: "Books",
        tagline: "Read & Learn",
        gradient: [Colors.amber, Colors.orangeAccent],
      ),
      CategoryModel(
        icon: Icons.brush,
        title: "Beauty & Health",
        tagline: "Care & Glow",
        gradient: [Colors.pink, Colors.deepPurpleAccent],
      ),
      CategoryModel(
        icon: Icons.pets,
        title: "Pets",
        tagline: "Pet Supplies",
        gradient: [Colors.lime, Colors.greenAccent],
      ),
      CategoryModel(
        icon: Icons.more_horiz,
        title: "Others",
        tagline: "More Items",
        gradient: [Colors.grey, Colors.black26],
      ),
    ];
  }
}
