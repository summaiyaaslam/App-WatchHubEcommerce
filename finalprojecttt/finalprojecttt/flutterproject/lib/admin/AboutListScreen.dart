import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AboutListScreen extends StatefulWidget {
  const AboutListScreen({Key? key}) : super(key: key);

  @override
  State<AboutListScreen> createState() => _AboutListScreenState();
}

class _AboutListScreenState extends State<AboutListScreen> {
  final picker = ImagePicker();

  Future<void> updateAbout(String docId, String newTitle, String newDesc, String newImage) async {
    await FirebaseFirestore.instance.collection("about").doc(docId).update({
      'title': newTitle,
      'description': newDesc,
      'image': newImage,
    });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text("About content updated"),
      backgroundColor: Colors.black,
    ));
  }

  void showEditDialog(String docId, String currentTitle, String currentDesc, String currentImage) {
    final _editFormKey = GlobalKey<FormState>();
    final titleController = TextEditingController(text: currentTitle);
    final descController = TextEditingController(text: currentDesc);
    String imageBase64 = currentImage;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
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
              title: Text("Edit About Content"),
              content: Form(
                key: _editFormKey,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      TextFormField(
                        controller: titleController,
                        decoration: InputDecoration(labelText: "Title"),
                        validator: (val) => val == null || val.isEmpty ? "Title required" : null,
                      ),
                      TextFormField(
                        controller: descController,
                        decoration: InputDecoration(labelText: "Description"),
                        maxLines: 3,
                        validator: (val) => val == null || val.isEmpty ? "Description required" : null,
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: pickImage,
                        child: Text("Pick Image"),
                      ),
                      const SizedBox(height: 10),
                      if (imageBase64.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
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
                TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
                ElevatedButton(
                  onPressed: () {
                    if (_editFormKey.currentState!.validate()) {
                      updateAbout(docId, titleController.text.trim(), descController.text.trim(), imageBase64);
                      Navigator.pop(context);
                    }
                  },
                  child: Text("Update"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        centerTitle: true,
        title: const Text("About Us", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF2C2C2C),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('about').doc('main').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(child: Text("No About Us content found"));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final title = data['title'] ?? '';
          final desc = data['description'] ?? '';
          final img64 = data['image'] ?? '';
          Uint8List? imageBytes;

          try {
            imageBytes = base64Decode(img64);
          } catch (_) {}

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: imageBytes != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.memory(
                            imageBytes,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                          ),
                        )
                      : const Icon(Icons.image, size: 40),
                  title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(desc, maxLines: 3, overflow: TextOverflow.ellipsis),
                  trailing: IconButton(
                    icon: Icon(Icons.edit, color: Colors.amber),
                    onPressed: () => showEditDialog("main", title, desc, img64),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
