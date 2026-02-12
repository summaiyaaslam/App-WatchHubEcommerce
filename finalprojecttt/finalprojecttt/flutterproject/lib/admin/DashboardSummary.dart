import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DashboardSummary extends StatefulWidget {
  const DashboardSummary({Key? key}) : super(key: key);

  @override
  State<DashboardSummary> createState() => _DashboardSummaryState();
}

class _DashboardSummaryState extends State<DashboardSummary> {
  int categoryCount = 0;
  int productCount = 0;
  int userCount = 0;
  int feedbackCount = 0;  // Added this
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchCounts();
  }

  Future<void> fetchCounts() async {
    try {
      final categorySnapshot = await FirebaseFirestore.instance.collection('CategoryList').get();
      final productSnapshot = await FirebaseFirestore.instance.collection('products').get();
      final userSnapshot = await FirebaseFirestore.instance.collection('userAccount').get();
      final feedbackSnapshot = await FirebaseFirestore.instance.collection('feedback').get();

      setState(() {
        categoryCount = categorySnapshot.size;
        productCount = productSnapshot.size;
        userCount = userSnapshot.size;
        feedbackCount = feedbackSnapshot.size;
        isLoading = false;
      });
    } catch (e) {
      print('Error fetching dashboard counts: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  Widget buildStatCard(String title, int count, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, size: 28, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        trailing: Text(
          count.toString(),
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Dashboard Summary", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF2C2C2C),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  buildStatCard("Categories", categoryCount, Icons.category_outlined, Colors.teal),
                  buildStatCard("Products", productCount, Icons.inventory_2_outlined, Colors.indigo),
                  buildStatCard("Users", userCount, Icons.people_outline, Colors.deepPurple),
                  buildStatCard("Feedbacks", feedbackCount, Icons.reviews_outlined, Colors.orangeAccent),
                ],
              ),
            ),
    );
  }
}
