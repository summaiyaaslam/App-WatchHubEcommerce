import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutterproject/FeedbackScreen.dart';
import 'package:flutterproject/MyOrdersScreen.dart';
import 'package:flutterproject/ProductDetailScreen.dart';
import 'package:flutterproject/ProductPage.dart';
import 'package:flutterproject/ProfilePage.dart';
import 'package:flutterproject/admin/ProductListScreen.dart';
import 'package:flutterproject/cart_screen.dart';
import 'package:flutterproject/login.dart';
import 'package:video_player/video_player.dart';

class Customer extends StatefulWidget {
  const Customer({super.key});

  @override
  State<Customer> createState() => _CustomerState();
}

class _CustomerState extends State<Customer> {
  late VideoPlayerController _controller;
  final ScrollController _scrollController = ScrollController();

  String aboutTitle = "";
  String aboutDescription = "";
  String? aboutImageBase64;
  List<Map<String, dynamic>> categories = [];
  List<Map<String, dynamic>> allProducts = [];
  List<Map<String, dynamic>> displayedProducts = [];

  int tappedIndex = -1;
  String selectedCategory = "All";

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset("assets/videos/hero.mp4")
      ..initialize().then((_) {
        _controller.setLooping(true);
        _controller.setVolume(0);
        _controller.play();
        setState(() {});
      });

    fetchAboutData();
    fetchCategories();
    fetchProducts();
  }

  Future<void> fetchAboutData() async {
    final doc =
        await FirebaseFirestore.instance.collection("about").doc("main").get();
    if (doc.exists) {
      final data = doc.data()!;
      setState(() {
        aboutTitle = data['title'] ?? '';
        aboutDescription = data['description'] ?? '';
        aboutImageBase64 = data['image'];
      });
    }
  }

  Future<void> fetchCategories() async {
    final snapshot =
        await FirebaseFirestore.instance.collection("CategoryList").get();
    setState(() {
      categories = snapshot.docs
          .map((doc) => {
                "title": doc['catName'],
                "image": doc['catImageBase64'],
              })
          .toList();
    });
  }

  Future<void> fetchProducts() async {
    final snapshot =
        await FirebaseFirestore.instance.collection("products").get();
    final products = snapshot.docs.map((doc) {
      return {
        "title": doc['title'],
        "image": doc['image'],
        "price": doc['price'],
        "category": doc['cateogory'], // ✅ correct spelling
        "description": doc['description'] ?? '', // ✅ new
      };
    }).toList();

    setState(() {
      allProducts = products;
      displayedProducts = products;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final userEmail = user?.email ?? "Guest";
    final userName = user?.displayName ?? "User";

    return Scaffold(
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 43, 42, 41),
              ),
              accountName: Text(userName, style: const TextStyle(fontSize: 18)),
              accountEmail: Text(userEmail),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 40, color: Colors.black),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text("Home"),
              onTap: () =>
                  Navigator.pushReplacementNamed(context, '/customer'),
            ),
            ListTile(
              leading: const Icon(Icons.watch),
              title: const Text("Product"),
              onTap: () => Navigator.pushReplacement(context, 
               MaterialPageRoute(builder: (context) => const ProductPage()),
              ),
            ),
             ListTile(
  leading: const Icon(Icons.shopping_cart,),
  title: const Text("My Cart"),
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CartScreen()),
    );
  },
),

            const Divider(),
            ListTile(
              leading: const Icon(Icons.feedback),
              title: const Text("My Orders"),
              onTap: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const MyOrdersScreen()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.info),
              title: const Text("About Us"),
              onTap: () {
                Navigator.pop(context);
                _scrollController.animateTo(
                  _scrollController.position.maxScrollExtent,
                  duration: const Duration(seconds: 1),
                  curve: Curves.easeInOut,
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.feedback),
              title: const Text("Feedback"),
              onTap: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const FeedbackScreen()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text("My profile"),
              onTap: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const ProfilePage()),
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Logout"),
              onTap: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const Login()),
              ),
            ),
          ],
        ),
      ),
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("WATCH HUB", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _controller.value.isInitialized
          ? RawScrollbar(
              thumbColor: Colors.white,
              radius: const Radius.circular(10),
              thickness: 6,
              controller: _scrollController,
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    // Hero Section
                    Stack(
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height,
                          width: double.infinity,
                          child: FittedBox(
                            fit: BoxFit.cover,
                            child: SizedBox(
                              width: _controller.value.size.width,
                              height: _controller.value.size.height,
                              child: VideoPlayer(_controller),
                            ),
                          ),
                        ),
                        Container(
                          height: MediaQuery.of(context).size.height,
                          width: double.infinity,
                          color: Colors.black.withOpacity(0.5),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  "Welcome to Watch Hub",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  "Where Time Meets Style",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(height: 30),
                    GestureDetector(
  onTap: () => Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => const ProductPage()),
  ),
  child: MouseRegion(
    cursor: SystemMouseCursors.click,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.amber.shade700, Colors.orange.shade600],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: const Text(
        "🚀 Start Exploring",
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          letterSpacing: 1.2,
        ),
      ),
    ),
  ),
),

                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 60),

                    // Categories
                    const Text(
                      "CATEGORIES",
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.amber,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedCategory = "All";
                              displayedProducts = allProducts;
                              tappedIndex = -1;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 10),
                            margin:
                                const EdgeInsets.only(left: 16, right: 8),
                            decoration: BoxDecoration(
                              color: tappedIndex == -1
                                  ? Colors.amber
                                  : Colors.grey[900],
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              "All",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                        Expanded(
                          child: SizedBox(
                            height: 180,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: categories.length,
                              itemBuilder: (context, index) {
                                final cat = categories[index];
                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      tappedIndex = index;
                                      selectedCategory = cat['title'];
                                      displayedProducts = allProducts
                                          .where((p) =>
                                              (p['category'] ?? '')
                                                  .toString()
                                                  .toLowerCase()
                                                  .trim() ==
                                              selectedCategory
                                                  .toLowerCase()
                                                  .trim())
                                          .toList();
                                    });
                                  },
                                  child: Container(
                                    width: 140,
                                    margin: const EdgeInsets.only(right: 16),
                                    decoration: BoxDecoration(
                                      color: tappedIndex == index
                                          ? Colors.amber
                                          : Colors.grey[900],
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        if (cat['image'] != null)
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            child: Image.memory(
                                              base64Decode(cat['image']),
                                              width: 80,
                                              height: 80,
                                              fit: BoxFit.cover,
                                            ),
                                          )
                                        else
                                          const Icon(
                                            Icons.category,
                                            color: Colors.white,
                                            size: 60,
                                          ),
                                        const SizedBox(height: 12),
                                        Text(
                                          cat['title'],
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),

                  const SizedBox(height: 40),

// PRODUCTS SECTION
const Text(
  "ALL PRODUCTS",
  style: TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.bold,
    color: Colors.amber,
  ),
),
const SizedBox(height: 20),

if (displayedProducts.isNotEmpty)
  Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: LayoutBuilder(
      builder: (context, constraints) {
        double maxWidth = constraints.maxWidth;
        double maxCrossAxisExtent;
        double childAspectRatio;

        if (maxWidth > 1200) {
          maxCrossAxisExtent = 300;
          childAspectRatio = 0.75;
        } else if (maxWidth > 900) {
          maxCrossAxisExtent = 250;
          childAspectRatio = 0.7;
        } else if (maxWidth > 600) {
          maxCrossAxisExtent = 200;
          childAspectRatio = 0.65;
        } else {
          maxCrossAxisExtent = 160;
          childAspectRatio = 0.55; // More vertical space on mobile
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: displayedProducts.length,
          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: maxCrossAxisExtent,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: childAspectRatio,
          ),
          itemBuilder: (context, index) {
            final product = displayedProducts[index];
            Uint8List? imageBytes;
            try {
              imageBytes = base64Decode(product['image']);
            } catch (_) {}

            return Container(
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (imageBytes != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.memory(
                        imageBytes,
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.cover,
                      ),
                    )
                  else
                    Container(
                      height: 120,
                      color: Colors.grey[700],
                      child: const Center(
                        child: Icon(Icons.image, color: Colors.white38, size: 40),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Text(
                    product['title'] ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "\Rs.${product['price'].toString()}",
                    style: const TextStyle(
                      color: Colors.amber,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const Spacer(),
                  FittedBox(
                    child: Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: () async {
                            final user = FirebaseAuth.instance.currentUser;
                            if (user == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Please log in to add items to cart."),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }

                            final cartItem = {
                              'userId': user.uid,
                              'productName': product['title'],
                              'productImageBase64': product['image'],
                              'price': product['price'],
                              'quantity': 1,
                              'timestamp': Timestamp.now(),
                            };

                            await FirebaseFirestore.instance
                                .collection('Cart')
                                .add(cartItem);

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Row(
                                  children: [
                                    Icon(Icons.check_circle_outline, color: Colors.white),
                                    SizedBox(width: 8),
                                    Text("Item added to cart"),
                                  ],
                                ),
                                backgroundColor: Color.fromARGB(255, 39, 83, 140),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          ),
                          icon: const Icon(Icons.add_shopping_cart, size: 14),
                          label: const Text("Add"),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ProductDetailScreen(product: product),
                              ),
                            );
                          },
                          icon: const Icon(Icons.info_outline, size: 14),
                          label: const Text("Details"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(255, 248, 248, 248),
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    ),
  )
else
  const Padding(
    padding: EdgeInsets.all(20),
    child: Text(
      "No products found in this category.",
      style: TextStyle(color: Colors.white70, fontSize: 16),
    ),
  ),

const SizedBox(height: 30),



                    // About Us Section
         // About Us Section
const SizedBox(height: 40),
Container(
  width: double.infinity,
  color: Colors.black,
  padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
  child: LayoutBuilder(
    builder: (context, constraints) {
      final screenWidth = constraints.maxWidth;
      double headingFontSize = screenWidth > 800 ? 36 : 28;
      double titleFontSize = screenWidth > 800 ? 26 : 20;
      double descriptionFontSize = screenWidth > 800 ? 18 : 16;
      double spacing = screenWidth > 800 ? 32 : 16;

      final imageWidget = aboutImageBase64 != null
          ? Image.memory(
              base64Decode(aboutImageBase64!),
              fit: BoxFit.cover,
            )
          : Container(height: 200, color: Colors.grey[700]);

      final textWidget = AnimatedContainer(
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
        padding: EdgeInsets.all(screenWidth > 800 ? 32 : 20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.07),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              aboutTitle,
              style: TextStyle(
                fontSize: titleFontSize,
                fontWeight: FontWeight.bold,
                color: Colors.amber,
              ),
            ),
            SizedBox(height: spacing / 2),
            Text(
              aboutDescription,
              style: TextStyle(
                fontSize: descriptionFontSize,
                color: Colors.white70,
                height: 1.8,
              ),
            ),
          ],
        ),
      );

      return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            "ABOUT US",
            style: TextStyle(
              fontSize: headingFontSize,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          SizedBox(height: spacing),
          screenWidth > 600
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: imageWidget,
                      ),
                    ),
                    SizedBox(width: spacing),
                    Expanded(child: textWidget),
                  ],
                )
              : Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: imageWidget,
                    ),
                    SizedBox(height: spacing),
                    textWidget,
                  ],
                ),
        ],
      );
    },
  ),



                    ),
                  ],
                ),
              ),
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}
