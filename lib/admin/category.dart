import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'admin_category_page.dart';

class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  final TextEditingController _titleController = TextEditingController();

  Uint8List? selectedImage;
  String? editingDocId;
  String? oldImageUrl;

  bool isSaving = false;
  bool showForm = false;

  final ImagePicker _picker = ImagePicker();
  final String cloudName = "dre1hcks8";
  final String uploadPreset = "flutter_upload";
  Future<void> pickImage() async {
    final image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      selectedImage = await image.readAsBytes();
      setState(() {});
    }
  }

  /* CLOUDINARY */
  Future<String?> uploadToCloudinary(Uint8List bytes) async {
    final uri =
    Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/image/upload");

    final request = http.MultipartRequest("POST", uri)
      ..fields['upload_preset'] = uploadPreset
      ..files.add(http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: 'category.jpg',
      ));

    final response = await request.send();
    final body = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      return jsonDecode(body)['secure_url'];
    }
    return null;
  }

  /* ADD */
  Future<void> addCategory() async {
    if (_titleController.text.isEmpty || selectedImage == null) return;

    setState(() => isSaving = true);

    final imageUrl = await uploadToCloudinary(selectedImage!);
    if (imageUrl == null) {
      setState(() => isSaving = false);
      return;
    }

    await FirebaseFirestore.instance.collection('categories').add({
      'title': _titleController.text.trim(),
      'image': imageUrl,
      'createdAt': Timestamp.now(),
    });

    resetForm();
  }

  /* UPDATE */
  Future<void> updateCategory() async {
    if (editingDocId == null) return;

    setState(() => isSaving = true);

    String finalImage = oldImageUrl ?? "";
    if (selectedImage != null) {
      final uploaded = await uploadToCloudinary(selectedImage!);
      if (uploaded != null) finalImage = uploaded;
    }

    await FirebaseFirestore.instance
        .collection('categories')
        .doc(editingDocId)
        .update({
      'title': _titleController.text.trim(),
      'image': finalImage,
    });

    resetForm();
  }

  /* DELETE */
  Future<void> deleteCategory(String id) async {
    await FirebaseFirestore.instance.collection('categories').doc(id).delete();
  }

  void resetForm() {
    _titleController.clear();
    selectedImage = null;
    oldImageUrl = null;
    editingDocId = null;
    isSaving = false;
    showForm = false;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false,),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                icon: Icon(showForm ? Icons.close : Icons.add),
                label: Text(showForm ? "Close" : "Add Category"),
                onPressed: () => setState(() => showForm = !showForm),
              ),
            ),

            if (showForm) buildForm(),
            const SizedBox(height: 12),

            Expanded(child: buildList()),
          ],
        ),
      ),
    );
  }

  Widget buildForm() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(hintText: "Category title"),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: pickImage,
                  icon: const Icon(Icons.image),
                  label: const Text("Pick Image"),
                ),
                const SizedBox(width: 12),
                if (selectedImage != null)
                  imageBox(Image.memory(selectedImage!))
                else if (oldImageUrl != null)
                  imageBox(Image.network(oldImageUrl!)),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isSaving
                    ? null
                    : (editingDocId == null ? addCategory : updateCategory),
                child: Text(editingDocId == null ? "Add" : "Save"),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget buildList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('categories')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        return ListView(
          children: snap.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;

            return ListTile(
              leading: imageBox(Image.network(data['image'])),
              title: Text(data['title'],
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AdminCategoryProductsPage(
                      categoryId: doc.id,
                      categoryTitle: data['title'],
                    ),
                  ),
                );
              },
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () {
                      _titleController.text = data['title'];
                      editingDocId = doc.id;
                      oldImageUrl = data['image'];
                      showForm = true;
                      setState(() {});
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => deleteCategory(doc.id),
                  ),
                  const Icon(Icons.arrow_forward_ios, size: 16),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget imageBox(Widget child) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(width: 60, height: 60, child: child),
    );
  }
}
