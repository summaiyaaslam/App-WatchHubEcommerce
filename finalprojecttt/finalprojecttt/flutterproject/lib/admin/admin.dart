import 'package:flutter/material.dart';
import 'package:flutterproject/admin/AboutListScreen.dart';
import 'package:flutterproject/admin/CatAdd.dart';
import 'package:flutterproject/admin/CategoryList.dart';
import 'package:flutterproject/admin/DashboardSummary.dart';
import 'package:flutterproject/admin/FeedbackListScreen.dart';
import 'package:flutterproject/admin/ProductListScreen.dart';
import 'package:flutterproject/admin/AboutAdd.dart';
import 'package:flutterproject/admin/ProfilePage.dart';
import 'package:flutterproject/admin/productadd.dart';
import 'package:flutterproject/login.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutterproject/admin/AdminOrderListScreen.dart';

class Admin extends StatefulWidget {
  const Admin({Key? key}) : super(key: key);

  @override
  State<Admin> createState() => _AdminState();
}

class _AdminState extends State<Admin> {
  Future<Map<String, dynamic>> _fetchAdminData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("No logged-in user");

    final snapshot = await FirebaseFirestore.instance
        .collection('userAccount')
        .doc(user.uid)
        .get();

    final userData = snapshot.data() ?? {};
    userData['email'] = user.email;
    return userData;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        title: const Text("Admin Panel", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF2C2C2C),
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: const Center(
        child: Text(
          "Manage Products, Categories & Orders Seamlessly",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.black87),
        ),
      ),
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 93, 94, 95),
              ),
              child: FutureBuilder(
                future: _fetchAdminData(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: Colors.white));
                  } else if (snapshot.hasError) {
                    return const Text("Error loading user", style: TextStyle(color: Colors.white));
                  } else {
                    final userData = snapshot.data as Map<String, dynamic>;
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const CircleAvatar(
                          backgroundColor: Colors.white,
                          radius: 30,
                          child: Icon(Icons.person, size: 30, color: Color(0xFF2C2C2C)),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userData['username'] ?? 'Admin',
                              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              userData['email'] ?? '',
                              style: const TextStyle(color: Colors.white70, fontSize: 14),
                            ),
                          ],
                        ),
                      ],
                    );
                  }
                },
              ),
            ),

            _buildDrawerSection("Dashboard", [
              _buildDrawerItem(context, Icons.dashboard_outlined, "Dashboard Summary", const DashboardSummary()),
            ]),

            _buildDrawerSection("Category Management", [
              _buildDrawerItem(context, Icons.category_outlined, "Add Category", const CatAdd()),
              _buildDrawerItem(context, Icons.list_alt_outlined, "Category List", const CategoryList()),
            ]),

            _buildDrawerSection("Product Management", [
              _buildDrawerItem(context, Icons.add_business_outlined, "Add Product", const ProductAdd()),
              _buildDrawerItem(context, Icons.inventory_2_outlined, "Product List", const ProductListScreen()),
            ]),

         _buildDrawerSection("Order Management", [
  _buildDrawerItem(context, Icons.receipt_long_outlined, "Order List", const AdminOrderListScreen()),
]),


            _buildDrawerSection("About Us Management", [
             _buildDrawerItem(context, Icons.add_business_outlined, "Add About us", const AboutAdd()),
              _buildDrawerItem(context, Icons.inventory_2_outlined, "About List", const AboutListScreen()),
            ]),

            _buildDrawerSection("Feedback", [
              _buildDrawerItem(context, Icons.reviews_outlined, "Feedback List", const FeedbackListScreen()),
            ]),

             _buildDrawerSection("My Profile", [
              _buildDrawerItem(context, Icons.reviews_outlined, "My Profile", const ProfilePage()),
            ]),

            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Color(0xFF2C2C2C)),
              title: const Text("Logout", style: TextStyle(color: Color(0xFF2C2C2C))),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const Login()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        Padding(
          padding: const EdgeInsets.only(left: 16.0, top: 8, bottom: 4),
          child: Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black54),
          ),
        ),
        ...items,
      ],
    );
  }

  Widget _buildDrawerItem(BuildContext context, IconData icon, String title, Widget? page) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF2C2C2C)),
      title: Text(title, style: const TextStyle(color: Color(0xFF2C2C2C))),
      onTap: page == null
          ? null
          : () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => page),
              );
            },
    );
  }
}