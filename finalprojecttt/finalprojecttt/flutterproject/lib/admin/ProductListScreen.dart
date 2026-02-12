import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({Key? key}) : super(key: key);

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final CollectionReference products = FirebaseFirestore.instance.collection('products');
  final CollectionReference categories = FirebaseFirestore.instance.collection('CategoryList');

  List<String> categoryNames = [];
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    fetchCategories();
  }

  Future<void> fetchCategories() async {
    final snapshot = await categories.get();
    final fetched = snapshot.docs.map((doc) => doc['catName'].toString()).toList();
    setState(() {
      categoryNames = fetched;
    });
  }

  Future<void> deleteProduct(String docId) async {
    await products.doc(docId).delete();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Product deleted ✅"), backgroundColor: Colors.red),
    );
  }

  bool matchesSearch(String title) {
    return title.toLowerCase().contains(searchQuery.toLowerCase());
  }

  Future<void> updateProduct(
    String docId,
    String newTitle,
    String newDesc,
    double newPrice,
    String newCategory,
    String newImage,
  ) async {
    await products.doc(docId).update({
      'title': newTitle,
      'description': newDesc,
      'price': newPrice,
      'cateogory': newCategory,
      'image': newImage,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Product updated ✅"), backgroundColor: Colors.green),
    );
  }

  void showEditDialog(String docId, Map<String, dynamic> data) {
    final _formKey = GlobalKey<FormState>();
    final titleController = TextEditingController(text: data['title']);
    final descController = TextEditingController(text: data['description']);
    final priceController = TextEditingController(text: data['price'].toString());
    String selectedCategory = data['cateogory'] ?? '';
    String imageBase64 = data['image'] ?? '';

    final picker = ImagePicker();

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
            title: Text("Edit Product"),
            content: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: titleController,
                      decoration: InputDecoration(labelText: "Title"),
                      validator: (val) => val == null || val.trim().isEmpty ? "Required" : null,
                    ),
                    TextFormField(
                      controller: descController,
                      decoration: InputDecoration(labelText: "Description"),
                      validator: (val) => val == null || val.trim().isEmpty ? "Required" : null,
                    ),
                    TextFormField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: "Price"),
                      validator: (val) => val == null || val.trim().isEmpty ? "Required" : null,
                    ),
                    DropdownButtonFormField<String>(
                      value: categoryNames.contains(selectedCategory) ? selectedCategory : null,
                      items: categoryNames.map((cat) {
                        return DropdownMenuItem(value: cat, child: Text(cat));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setStateDialog(() => selectedCategory = val);
                        }
                      },
                      decoration: InputDecoration(labelText: "Category"),
                      validator: (val) => val == null || val.isEmpty ? "Select category" : null,
                    ),
                    SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: pickImage,
                      child: Text("Choose New Image"),
                    ),
                    if (imageBase64.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Image.memory(base64Decode(imageBase64), height: 100),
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
                  if (_formKey.currentState!.validate()) {
                    updateProduct(
                      docId,
                      titleController.text.trim(),
                      descController.text.trim(),
                      double.parse(priceController.text.trim()),
                      selectedCategory,
                      imageBase64,
                    );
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
      appBar: AppBar(
        centerTitle: true,
        title: Text("Category List", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black87,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: "Search by title",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (val) => setState(() => searchQuery = val.trim()),
            ),
            SizedBox(height: 10),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: products.snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) return Center(child: Text("Error loading products"));
                  if (snapshot.connectionState == ConnectionState.waiting)
                    return Center(child: CircularProgressIndicator());

                  final docs = snapshot.data!.docs;
                  final filtered = docs.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return matchesSearch(data['title'] ?? '');
                  }).toList();

                  if (filtered.isEmpty) return Center(child: Text("No products found"));

                  return ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final doc = filtered[index];
                      final data = doc.data() as Map<String, dynamic>;

                      Uint8List? imageBytes;
                      try {
                        imageBytes = base64Decode(data['image']);
                      } catch (_) {}

                      return Card(
                        margin: EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          leading: imageBytes != null
                              ? Image.memory(imageBytes, width: 60, height: 60, fit: BoxFit.cover)
                              : Icon(Icons.image_not_supported, size: 60),
                          title: Text(data['title'] ?? 'No Title'),
                          subtitle: Text("${data['cateogory']} | \$${data['price']}"),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => showEditDialog(doc.id, data),
                              ),
                              IconButton(
                                icon: Icon(Icons.delete, color: Colors.red),
                                onPressed: () => deleteProduct(doc.id),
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
          ],
        ),
      ),
    );
  }
}
