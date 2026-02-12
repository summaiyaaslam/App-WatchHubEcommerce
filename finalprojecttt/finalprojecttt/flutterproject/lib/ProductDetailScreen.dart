import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutterproject/checkout_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Map<String, dynamic> product;

  const ProductDetailScreen({Key? key, required this.product})
      : super(key: key);

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen>
    with SingleTickerProviderStateMixin {
  bool _isHoveredCart = false;
  int quantity = 1;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 40, 39, 39),
      appBar: AppBar(
        title: const Text(
          "Product Details",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 850),
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                elevation: 16,
                color: Colors.grey[900],
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 600;

                      return isWide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 1,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(20),
                                    child: Image.memory(
                                      base64Decode(product['image']),
                                      height: 350,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 28),
                                Expanded(
                                  flex: 1,
                                  child: _buildDetails(product, true),
                                ),
                              ],
                            )
                          : Column(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Image.memory(
                                    base64Decode(product['image']),
                                    height: 300,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                _buildDetails(product, false),
                              ],
                            );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetails(Map<String, dynamic> product, bool leftAligned) {
    return Column(
      crossAxisAlignment:
          leftAligned ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Text(
          product['title'],
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Colors.amber,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Category: ${product['category']}",
          style: const TextStyle(fontSize: 16, color: Colors.white70),
        ),
        const SizedBox(height: 8),
        Text(
          "Price: \Rs.${product['price']}",
          style: const TextStyle(
            fontSize: 20,
            color: Colors.greenAccent,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "Description:",
          style: TextStyle(
            fontSize: 18,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          product['description'],
          style: const TextStyle(fontSize: 16, color: Colors.white),
          textAlign: TextAlign.justify,
        ),
        const SizedBox(height: 30),

        // Quantity Selector
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: () {
                setState(() {
                  if (quantity > 1) quantity--;
                });
              },
              icon:
                  const Icon(Icons.remove_circle_outline, color: Colors.amber),
              iconSize: 32,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                quantity.toString(),
                style: const TextStyle(
                  fontSize: 20,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            IconButton(
              onPressed: () {
                setState(() {
                  quantity++;
                });
              },
              icon: const Icon(Icons.add_circle_outline, color: Colors.amber),
              iconSize: 32,
            ),
          ],
        ),

        const SizedBox(height: 24),

        // Order Now + Add to Cart Button
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Order Now Button
            MouseRegion(
              onEnter: (_) => setState(() => _isHoveredCart = true),
              onExit: (_) => setState(() => _isHoveredCart = false),
              child: AnimatedScale(
                duration: const Duration(milliseconds: 200),
                scale: _isHoveredCart ? 1.05 : 1.0,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.greenAccent,
                    side: const BorderSide(color: Colors.greenAccent),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    final productWithQty = Map<String, dynamic>.from(product);
                    productWithQty['quantity'] = quantity;

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CheckoutScreen(
                          cartItems: [productWithQty],
                          total: productWithQty['price'] * quantity,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.shopping_bag),
                  label: const Text(
                    "Order Now",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 16),

            // Add to Cart Button with Firestore
            MouseRegion(
              onEnter: (_) => setState(() => _isHoveredCart = true),
              onExit: (_) => setState(() => _isHoveredCart = false),
              child: AnimatedScale(
                duration: const Duration(milliseconds: 200),
                scale: _isHoveredCart ? 1.05 : 1.0,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.amber,
                    side: const BorderSide(color: Colors.amber),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  final cartCollection = FirebaseFirestore.instance.collection('Cart');

  // Check if this product already exists in user's cart
  final existing = await cartCollection
      .where('userId', isEqualTo: user.uid)
      .where('productName', isEqualTo: product['title'])
      .get();

  if (existing.docs.isNotEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: const [
            Icon(Icons.warning_amber_rounded, color: Colors.white),
            SizedBox(width: 8),
            Text("Item already in cart"),
          ],
        ),
        backgroundColor: Colors.orange[800],
      ),
    );
    return;
  }

  // Add to cart if not already present
  final cartItem = {
    'productName': product['title'],
    'price': product['price'],
    'quantity': quantity,
    'productImageBase64': product['image'],
    'userId': user.uid,
    'timestamp': FieldValue.serverTimestamp(),
  };

  await cartCollection.add(cartItem);

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: const [
          Icon(Icons.shopping_cart_outlined, color: Colors.white),
          SizedBox(width: 8),
          Text("Item added to cart"),
        ],
      ),
      backgroundColor: Colors.green[700],
    ),
  );
},

                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text(
                    "Add to Cart",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
