import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AboutAdd extends StatefulWidget {
  const AboutAdd({Key? key}) : super(key: key);

  @override
  State<AboutAdd> createState() => _AboutAddState();
}

class _AboutAddState extends State<AboutAdd> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  String aboutImageBase64 = "";

  Future<void> pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final Uint8List bytes = await image.readAsBytes();
      setState(() {
        aboutImageBase64 = base64Encode(bytes);
      });
    }
  }

  Future<void> addOrUpdateAboutUs() async {
    if (!_formKey.currentState!.validate()) return;

    if (aboutImageBase64.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Please select an image"),
        backgroundColor: Colors.red,
      ));
      return;
    }

    final aboutCollection = FirebaseFirestore.instance.collection("about");
    final snapshot = await aboutCollection.get();

    if (snapshot.docs.isNotEmpty) {
      // 🔁 Update first existing document
      final docId = snapshot.docs.first.id;
      await aboutCollection.doc(docId).update({
        'title': titleController.text.trim(),
        'description': descriptionController.text.trim(),
        'image': aboutImageBase64,
      });
    } else {
      // ➕ Add new document
      await aboutCollection.add({
        'title': titleController.text.trim(),
        'description': descriptionController.text.trim(),
        'image': aboutImageBase64,
      });
    }

    titleController.clear();
    descriptionController.clear();
    setState(() {
      aboutImageBase64 = "";
    });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text("About Us saved successfully"),
      backgroundColor: Colors.black,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        centerTitle: true,
        title: const Text("➕ Add About Us", style: TextStyle(color: Colors.white)),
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
                "New About Us",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: titleController,
                decoration: InputDecoration(
                  hintText: "Enter About Title",
                  prefixIcon: Icon(Icons.title),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Title is required' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: descriptionController,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: "Enter About Description",
                  prefixIcon: Icon(Icons.description),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Description is required' : null,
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
              if (aboutImageBase64.isNotEmpty)
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(
                      base64Decode(aboutImageBase64),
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
                  onPressed: addOrUpdateAboutUs,
                  child: const Text("Save About Us"),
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
