import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class CatAdd extends StatefulWidget {
  const CatAdd({Key? key}) : super(key: key);

  @override
  State<CatAdd> createState() => _CatAddState();
}

class _CatAddState extends State<CatAdd> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController catNameController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  String catImageBase64 = "";

  Future<void> pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final Uint8List bytes = await image.readAsBytes();
      setState(() {
        catImageBase64 = base64Encode(bytes);
      });
    }
  }

  Future<void> addCategory() async {
    if (!_formKey.currentState!.validate()) return;

    if (catImageBase64.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Please select an image"),
        backgroundColor: Colors.red,
      ));
      return;
    }

    await FirebaseFirestore.instance.collection("CategoryList").add({
      'catName': catNameController.text.trim(),
      'catImageBase64': catImageBase64,
    });

    catNameController.clear();
    setState(() {
      catImageBase64 = "";
    });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text("Category added successfully"),
      backgroundColor: const Color.fromARGB(255, 2, 2, 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        centerTitle: true,
        title: const Text("➕ Add Category", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF2C2C2C),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const Text(
                "New Category",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: catNameController,
                decoration: InputDecoration(
                  hintText: "Enter category name",
                  prefixIcon: Icon(Icons.category),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Category name required' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: pickImage,
                icon: Icon(Icons.image),
                label: Text("Select Image"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black87,
                  foregroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              if (catImageBase64.isNotEmpty)
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(
                      base64Decode(catImageBase64),
                      height: 120,
                      width: 120,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: addCategory,
                  child: const Text("Add Category"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
