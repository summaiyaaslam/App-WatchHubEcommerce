import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class CategoryList extends StatefulWidget {
  const CategoryList({Key? key}) : super(key: key);

  @override
  State<CategoryList> createState() => _CategoryListState();
}

class _CategoryListState extends State<CategoryList> {
  final picker = ImagePicker();

  Future<void> updateCategory(String docId, String newName, String newImage) async {
    await FirebaseFirestore.instance
        .collection("CategoryList")
        .doc(docId)
        .update({'catName': newName, 'catImageBase64': newImage});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Category updated successfully"),
        backgroundColor: const Color.fromARGB(255, 13, 13, 14),
      ),
    );
  }

  Future<void> deleteCategory(String docId) async {
    await FirebaseFirestore.instance
        .collection("CategoryList")
        .doc(docId)
        .delete();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Category deleted successfully"),
        backgroundColor: Colors.red[900],
      ),
    );
  }

  void showEditDialog(String docId, String currentName, String currentImage) {
    final _editFormKey = GlobalKey<FormState>();
    final TextEditingController editController = TextEditingController(text: currentName);
    String imageBase64 = currentImage;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setStateDialog) {
          Future<void> pickImage() async {
            final XFile? image = await picker.pickImage(source: ImageSource.gallery);
            if (image != null) {
              final bytes = await image.readAsBytes();
              setStateDialog(() {
                imageBase64 = base64Encode(bytes);
              });
            }
          }

          return AlertDialog(
            title: Text("Edit Category"),
            content: Form(
              key: _editFormKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: editController,
                      decoration: InputDecoration(labelText: "Category Name"),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Category name can't be empty";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: pickImage,
                      child: Text("Pick Image"),
                    ),
                    const SizedBox(height: 10),
                    if (imageBase64.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          base64Decode(imageBase64),
                          height: 100,
                          width: 100,
                          fit: BoxFit.cover,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () {
                  if (_editFormKey.currentState!.validate()) {
                    updateCategory(docId, editController.text.trim(), imageBase64);
                    Navigator.pop(context);
                  }
                },
                child: Text("Update"),
              ),
            ],
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Category List", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF2C2C2C),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection("CategoryList").snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) return Center(child: Text("Something went wrong"));
            if (snapshot.connectionState == ConnectionState.waiting)
              return Center(child: CircularProgressIndicator());

            final docs = snapshot.data!.docs;
            if (docs.isEmpty) return Center(child: Text("No categories found"));

            return ListView.builder(
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final doc = docs[index];
                final data = doc.data() as Map<String, dynamic>;
                final name = data['catName'] ?? 'No Name';
                final imageBase64 = data['catImageBase64'] ?? '';
                Uint8List? imageBytes;

                try {
                  imageBytes = base64Decode(imageBase64);
                } catch (_) {
                  imageBytes = null;
                }

                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  margin: EdgeInsets.symmetric(vertical: 10),
                  child: ListTile(
                    leading: imageBytes != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.memory(
                              imageBytes,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Icon(Icons.image_not_supported, size: 50),
                    title: Text(name, style: TextStyle(fontWeight: FontWeight.w600)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: Colors.orange),
                          onPressed: () => showEditDialog(doc.id, name, imageBase64),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text("Delete Category"),
                              content: Text("Are you sure you want to delete this category?"),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: Text("Cancel"),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    deleteCategory(doc.id);
                                    Navigator.pop(ctx);
                                  },
                                  child: Text("Delete"),
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                ),
                              ],
                            ),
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
      ),
    );
  }
}
