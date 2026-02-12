import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutterproject/customer.dart';

class OrderSuccessScreen extends StatelessWidget {
  final List<Map<String, dynamic>> cartItems;
  final double total;

  const OrderSuccessScreen({Key? key, required this.cartItems, required this.total}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          "PLACED",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color.fromARGB(255, 44, 44, 44),
          iconTheme: const IconThemeData(color: Colors.white),
          elevation: 2,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const Customer()),
              );
            },
          ),
        
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Icon(Icons.check_circle, size: 80, color: Colors.deepPurple),
            const SizedBox(height: 16),
            const Text(
              "Your order has been placed successfully!",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: cartItems.length,
                itemBuilder: (context, index) {
                  final item = cartItems[index];
                  final quantity = item['quantity'] ?? 1;
                  final price = item['price'] ?? 0;
                  return Card(
                    color: Colors.grey[900],
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: item['image'] != null
                          ? Image.memory(
                              base64Decode(item['image']),
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              width: 50,
                              height: 50,
                              color: Colors.grey[800],
                            ),
                      title: Text(item['title'] ?? '',
                          style: const TextStyle(color: Colors.white)),
                      subtitle: Text(
                        "Rs. $price x $quantity = Rs. ${(price * quantity).toStringAsFixed(2)}",
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                  );
                },
              ),
            ),
            Text(
              "Total Paid: Rs. ${total.toStringAsFixed(2)}",
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurpleAccent),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const Customer()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
              ),
              child: const Text("Continue Shopping", style: TextStyle(fontSize: 16)),
            )
          ],
        ),
      ),
    );
  }
}
