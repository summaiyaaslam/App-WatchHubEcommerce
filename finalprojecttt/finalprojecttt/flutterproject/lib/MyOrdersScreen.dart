import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutterproject/Customer.dart';
import 'package:intl/intl.dart';

class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("My Orders"),
          backgroundColor: Colors.black,
        ),
        backgroundColor: Colors.black,
        body: const Center(
          child: Text(
            "Please log in to view your orders.",
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    final userEmail = user.email;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "My Orders",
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
      backgroundColor: Colors.black,
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('userEmail', isEqualTo: userEmail)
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

          final sortedDocs = snapshot.data!.docs.toList()
            ..sort((a, b) {
              final aTime = (a['timestamp'] as Timestamp?)?.toDate();
              final bTime = (b['timestamp'] as Timestamp?)?.toDate();
              return bTime?.compareTo(aTime ?? DateTime(0)) ?? 0;
            });

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: sortedDocs.length,
            itemBuilder: (context, index) {
              final doc = sortedDocs[index];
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
                  padding: EdgeInsets.all(isSmallScreen ? 12 : 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Order Date: $formattedDate",
                          style: TextStyle(
                              fontSize: isSmallScreen ? 14 : 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white70)),
                      const SizedBox(height: 4),
                      Text(
                        "Status: ${data['status'] ?? 'Pending'}",
                        style: TextStyle(
                          fontSize: isSmallScreen ? 13 : 15,
                          color: (data['status'] == 'Cancelled')
                              ? Colors.redAccent
                              : Colors.deepPurple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(color: Colors.white24),
                      Text("Name: ${data['name'] ?? ''}",
                          style: TextStyle(
                              fontSize: isSmallScreen ? 13 : 15,
                              color: Colors.white)),
                      Text("Phone: ${data['phone'] ?? ''}",
                          style: TextStyle(
                              fontSize: isSmallScreen ? 13 : 15,
                              color: Colors.white)),
                      Text("Address: ${data['address'] ?? ''}",
                          style: TextStyle(
                              fontSize: isSmallScreen ? 13 : 15,
                              color: Colors.white)),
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
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Row(
                            children: [
                              if (item['image'] != null)
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.memory(
                                    base64Decode(item['image']),
                                    width: isSmallScreen ? 50 : 60,
                                    height: isSmallScreen ? 50 : 60,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              else
                                Container(
                                  width: isSmallScreen ? 50 : 60,
                                  height: isSmallScreen ? 50 : 60,
                                  color: Colors.grey[800],
                                ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item['title'] ?? '',
                                        style: TextStyle(
                                            fontSize:
                                                isSmallScreen ? 13 : 15,
                                            color: Colors.white)),
                                    Text(
                                      "Rs. $price x $quantity = Rs. ${(price * quantity).toStringAsFixed(2)}",
                                      style: TextStyle(
                                          fontSize:
                                              isSmallScreen ? 12 : 14,
                                          color: Colors.white70),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      const Divider(color: Colors.white24),
                      Text("Total: Rs. ${data['total'] ?? 0}",
                          style: TextStyle(
                              fontSize: isSmallScreen ? 14 : 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurpleAccent)),
                      const SizedBox(height: 12),

                      // ---- Cancel Order Button ----
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.cancel, color: Colors.white),
                          label: Text(
                            "Cancel Order",
                            style: TextStyle(
                                fontSize: isSmallScreen ? 13 : 15),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepOrange,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(
                              horizontal: isSmallScreen ? 12 : 20,
                              vertical: isSmallScreen ? 8 : 12,
                            ),
                          ),
                          onPressed: data['status'] == 'Cancelled'
                              ? null
                              : () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      backgroundColor: Colors.grey[900],
                                      title: const Text("Cancel Order",
                                          style: TextStyle(
                                              color: Colors.white)),
                                      content: const Text(
                                        "Are you sure you want to cancel this order?",
                                        style: TextStyle(
                                            color: Colors.white70),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, false),
                                          child: const Text("No",
                                              style: TextStyle(
                                                  color: Colors.white)),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, true),
                                          child: const Text("Yes, Cancel",
                                              style: TextStyle(
                                                  color: Colors.red)),
                                        ),
                                      ],
                                    ),
                                  );

                                  if (confirm == true) {
                                    await FirebaseFirestore.instance
                                        .collection('orders')
                                        .doc(doc.id)
                                        .update({'status': 'Cancelled'});
                                  }
                                },
                        ),
                      ),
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
}
