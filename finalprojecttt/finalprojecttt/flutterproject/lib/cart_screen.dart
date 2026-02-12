import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutterproject/checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({Key? key}) : super(key: key);

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  List<Map<String, dynamic>> _cartItems = [];

  @override
  void initState() {
    super.initState();
    fetchCartItems();
  }

  Future<void> fetchCartItems() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection("Cart")
        .where("userId", isEqualTo: user.uid)
        .get();

    setState(() {
      _cartItems = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          "id": doc.id,
          "title": data["productName"],
          "image": data["productImageBase64"],
          "price": data["price"],
          "quantity": data["quantity"] ?? 1,
        };
      }).toList();
    });
  }

  Future<void> updateQuantity(String docId, int newQuantity) async {
    if (newQuantity < 1) return;

    await FirebaseFirestore.instance
        .collection("Cart")
        .doc(docId)
        .update({"quantity": newQuantity});

    fetchCartItems();
  }

  Future<void> removeCartItem(String docId) async {
    await FirebaseFirestore.instance.collection("Cart").doc(docId).delete();
    fetchCartItems();
  }

  double getTotalPrice() {
    return _cartItems.fold(
      0,
      (sum, item) => sum + ((item['price'] as num).toDouble() * (item['quantity'] ?? 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text("🛒 My Cart",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: _cartItems.isEmpty
          ? const Center(
              child: Text("Your cart is empty", style: TextStyle(color: Colors.white70)),
            )
          : ListView.builder(
              itemCount: _cartItems.length,
              itemBuilder: (context, index) {
                final item = _cartItems[index];
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[900],
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: item['image'] != null
                            ? Image.memory(
                                base64Decode(item['image']),
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                              )
                            : const Icon(Icons.image, size: 80, color: Colors.white30),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item['title'],
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
                            const SizedBox(height: 6),
                            Text("Rs. ${item['price']}",
                                style: const TextStyle(color: Colors.amber, fontSize: 16)),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove, color: Colors.white),
                                  onPressed: () {
                                    updateQuantity(item['id'], item['quantity'] - 1);
                                  },
                                ),
                                Text("${item['quantity']}",
                                    style: const TextStyle(color: Colors.white, fontSize: 16)),
                                IconButton(
                                  icon: const Icon(Icons.add,),
                                  onPressed: () {
                                    updateQuantity(item['id'], item['quantity'] + 1);
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () => removeCartItem(item['id']),
                      ),
                    ],
                  ),
                );
              },
            ),
      bottomNavigationBar: _cartItems.isNotEmpty
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border(top: BorderSide(color: Colors.grey.shade800)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Total:",
                          style: TextStyle(color: Colors.white70, fontSize: 18)),
                      Text("Rs. ${getTotalPrice().toStringAsFixed(2)}",
                          style: const TextStyle(
                              color: Colors.amber,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 12),
            ElevatedButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(
          cartItems: _cartItems,
          total: getTotalPrice(),
        ),
      ),
    );
  },
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.amber,
    foregroundColor: Colors.black,
    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  ),
  child: const Text("Checkout", style: TextStyle(fontSize: 16)),
),

                ],
              ),
            )
          : null,
    );
  }
}
