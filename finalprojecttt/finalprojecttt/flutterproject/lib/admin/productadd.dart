import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ProductAdd extends StatefulWidget {
  const ProductAdd({Key? key}) : super(key: key);

  @override
  State<ProductAdd> createState() => _ProductAddState();
}

class _ProductAddState extends State<ProductAdd> {
  final CollectionReference products = FirebaseFirestore.instance.collection('products');
  final TextEditingController titleController = TextEditingController();
  final TextEditingController desController = TextEditingController();
  final TextEditingController priceController = TextEditingController();

  final ImagePicker picker = ImagePicker();
  String imgUrl = "";
  List<String> categoryList = [];
  String? selectedCategory;

  @override
  void initState() {
    super.initState();
    fetchCategories();
  }

  void fetchCategories() async {
    QuerySnapshot snapshot = await FirebaseFirestore.instance.collection('CategoryList').get();
    setState(() {
      categoryList = snapshot.docs.map((doc) => doc['catName'].toString()).toList();
    });
  }

  Future<void> getImage() async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final Uint8List byteImage = await image.readAsBytes();
      setState(() {
        imgUrl = base64Encode(byteImage);
      });
    }
  }

  void addProduct() {
    if (titleController.text.isEmpty ||
        desController.text.isEmpty ||
        priceController.text.isEmpty ||
        imgUrl.isEmpty ||
        selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Please fill all fields, select an image, and choose a category"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    products.add({
      'title': titleController.text,
      'description': desController.text,
      'price': double.parse(priceController.text),
      'image': imgUrl,
      'cateogory': selectedCategory,
    }).then((_) {
      titleController.clear();
      desController.clear();
      priceController.clear();
      imgUrl = "";
      selectedCategory = null;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Product added successfully", style: TextStyle(color: Colors.white)),
          backgroundColor: const Color.fromARGB(255, 5, 5, 5),
        ),
      );
      Navigator.pop(context);
    }).catchError((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to add product")),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        centerTitle: true,
        title: const Text("➕ Add Product", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF2C2C2C),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            buildTextInputField(
              icon: Icons.title,
              label: "Title",
              hint: "Enter product title",
              controller: titleController,
            ),
            SizedBox(height: 15),
            buildTextInputField(
              icon: Icons.description,
              label: "Description",
              hint: "Enter product description",
              controller: desController,
            ),
            SizedBox(height: 15),
            buildTextInputField(
              icon: Icons.attach_money,
              label: "Price",
              hint: "Enter product price",
              controller: priceController,
              isNumber: true,
            ),
            SizedBox(height: 15),

            // 🔽 Category Dropdown
            Row(
              children: [
                Icon(Icons.category, color: const Color.fromARGB(255, 3, 3, 3)),
                SizedBox(width: 8),
                Text("Select Category", style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: selectedCategory,
              hint: Text("Choose category"),
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
              items: categoryList.map((cat) {
                return DropdownMenuItem(
                  value: cat,
                  child: Text(cat),
                );
              }).toList(),
              onChanged: (val) {
                setState(() {
                  selectedCategory = val;
                });
              },
            ),
            SizedBox(height: 20),

            // 📷 Image Picker
            Row(
              children: [
                Icon(Icons.image, color: const Color.fromARGB(255, 3, 3, 3)),
                SizedBox(width: 8),
                Text("Upload Image", style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: getImage,
              icon: Icon(Icons.upload),
              label: Text("Choose Image"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
            ),
            SizedBox(height: 10),
            if (imgUrl.isNotEmpty)
              Container(
                margin: EdgeInsets.only(top: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(base64Decode(imgUrl), height: 160, fit: BoxFit.cover),
                ),
              ),
            if (imgUrl.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text("No image selected", style: TextStyle(color: Colors.grey)),
              ),

            SizedBox(height: 30),

            // ✅ Add Button
            ElevatedButton.icon(
              onPressed: addProduct,
              icon: Icon(Icons.check),
              label: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14),
                child: Text("Add Product", style: TextStyle(fontSize: 16)),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 0, 0, 0),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTextInputField({
    required IconData icon,
    required String label,
    required String hint,
    required TextEditingController controller,
    bool isNumber = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: const Color.fromARGB(255, 10, 10, 10)),
            SizedBox(width: 8),
            Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }
}
