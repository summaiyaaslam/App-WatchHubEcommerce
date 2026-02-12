import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AdminOrderListScreen extends StatelessWidget {
  const AdminOrderListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("All Orders (Admin)"),
        backgroundColor: Colors.black,
      ),
      backgroundColor: Colors.black,
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.deepPurple),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("No orders found.",
                  style: TextStyle(color: Colors.white)),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final docId = doc.id;
              final data = doc.data() as Map<String, dynamic>;
              final items = (data['items'] ?? []) as List<dynamic>;
              final formattedDate = data['timestamp'] != null
                  ? DateFormat('dd MMM yyyy, hh:mm a')
                      .format(data['timestamp'].toDate())
                  : 'Unknown';

              return Card(
                color: Colors.grey[900],
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Order Date: $formattedDate",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white70)),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Status: ${data['status'] ?? 'Pending'}",
                              style: const TextStyle(
                                  color: Colors.deepPurple,
                                  fontWeight: FontWeight.bold)),
                          TextButton(
                            onPressed: () {
                              _updateStatus(
                                  context, docId, data['status'] ?? 'Pending');
                            },
                            child: const Text("Toggle Status"),
                          ),
                        ],
                      ),
                      const Divider(color: Colors.white24),
                      Text("Name: ${data['name'] ?? ''}",
                          style: const TextStyle(color: Colors.white)),
                      Text("Phone: ${data['phone'] ?? ''}",
                          style: const TextStyle(color: Colors.white)),
                      Text("Email: ${data['userEmail'] ?? ''}",
                          style: const TextStyle(color: Colors.white70)),
                      Text("Address: ${data['address'] ?? ''}",
                          style: const TextStyle(color: Colors.white)),
                      const Divider(color: Colors.white24),
                      const Text("Items:",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      const SizedBox(height: 8),
                      if (items.isEmpty)
                        const Text("No items found.",
                            style: TextStyle(color: Colors.white54)),
                      ...items.map((item) {
                        final quantity = item['quantity'] ?? 1;
                        final price = item['price'] ?? 0;
                        return ListTile(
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
                        );
                      }).toList(),
                      const Divider(color: Colors.white24),
                      Text("Total: Rs. ${data['total'] ?? 0}",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurpleAccent)),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  
  void _updateStatus(BuildContext context, String docId, String currentStatus) async {
    final newStatus = currentStatus == "Pending" ? "Delivered" : "Pending";

    await FirebaseFirestore.instance.collection('orders').doc(docId).update({
      'status': newStatus,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Order status changed to $newStatus")),
    );
  }
}
