import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class AdminCategoryProductsPage extends StatefulWidget {
  final String categoryId;
  final String categoryTitle;

  const AdminCategoryProductsPage({
    super.key,
    required this.categoryId,
    required this.categoryTitle,
  });

  @override
  State<AdminCategoryProductsPage> createState() =>
      _AdminCategoryProductsPageState();
}

class _AdminCategoryProductsPageState extends State<AdminCategoryProductsPage> {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  Uint8List? selectedImage;
  String? editingDocId;
  String? oldImageUrl;
  bool showForm = false;
  bool isSaving = false;

  final String cloudName = "dre1hcks8";
  final String uploadPreset = "flutter_upload";

  /* PICK IMAGE */
  Future<void> pickImage() async {
    final image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      selectedImage = await image.readAsBytes();
      setState(() {});
    }
  }

  /* UPLOAD IMAGE TO CLOUDINARY */
  Future<String?> uploadToCloudinary(Uint8List bytes) async {
    final uri =
    Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/image/upload");
    final request = http.MultipartRequest("POST", uri)
      ..fields['upload_preset'] = uploadPreset
      ..files.add(http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: 'drink.jpg',
      ));

    final response = await request.send();
    final body = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      return jsonDecode(body)['secure_url'] as String;
    }
    return null;
  }

  /* SAVE OR UPDATE DRINK */
  Future<void> saveDrink() async {
    if (_titleController.text.isEmpty ||
        _priceController.text.isEmpty ||
        (selectedImage == null && oldImageUrl == null)) return;

    setState(() => isSaving = true);

    String finalImage = oldImageUrl ?? "";
    if (selectedImage != null) {
      final uploaded = await uploadToCloudinary(selectedImage!);
      if (uploaded != null) finalImage = uploaded;
    }

    final drinksRef = FirebaseFirestore.instance.collection('drinks');

    if (editingDocId == null) {
      await drinksRef.add({
        'title': _titleController.text.trim(),
        'price': double.tryParse(_priceController.text) ?? 0,
        'categoryId': widget.categoryId,
        'image': finalImage,
        'createdAt': FieldValue.serverTimestamp(),
        'rating': 4.5,
        'reviews': 100,
      });
    } else {
      await drinksRef.doc(editingDocId).update({
        'title': _titleController.text.trim(),
        'price': double.tryParse(_priceController.text) ?? 0,
        'image': finalImage,
      });
    }

    resetForm();
  }

  /* DELETE DRINK */
  Future<void> deleteDrink(String docId) async {
    await FirebaseFirestore.instance.collection('drinks').doc(docId).delete();
  }

  void resetForm() {
    _titleController.clear();
    _priceController.clear();
    selectedImage = null;
    oldImageUrl = null;
    editingDocId = null;
    showForm = false;
    isSaving = false;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final drinksRef = FirebaseFirestore.instance.collection('drinks');

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryTitle,
            style: const TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1460A2),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () {
              showForm = true;
              editingDocId = null;
              oldImageUrl = null;
              selectedImage = null;
              _titleController.clear();
              _priceController.clear();
              setState(() {});
            },
          )
        ],
      ),
      body: Column(
        children: [
          if (showForm) buildForm(),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: drinksRef
                  .where('categoryId', isEqualTo: widget.categoryId)
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                // Debug prints
                print('Snapshot state: ${snapshot.connectionState}');
                print('Snapshot hasData: ${snapshot.hasData}');
                print('Snapshot hasError: ${snapshot.hasError}');
                if (snapshot.hasError) {
                  print('Error: ${snapshot.error}');
                  return Center(
                      child: Text(
                          "Error loading drinks: ${snapshot.error.toString()}"));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF1460A2),
                      ));
                }

                final docs = snapshot.data?.docs ?? [];
                print('Docs length: ${docs.length}');
                for (var doc in docs) {
                  print('Drink data: ${doc.data()}');
                }

                if (docs.isEmpty) {
                  return const Center(child: Text("No drinks found"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final drink = docs[index];
                    final data = drink.data() as Map<String, dynamic>;
                    final imageUrl = data['image'] ?? '';

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      elevation: 4,
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: imageUrl.isNotEmpty
                              ? Image.network(
                            imageUrl,
                            width: 70,
                            height: 70,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  width: 70,
                                  height: 70,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.broken_image,
                                      size: 32),
                                ),
                          )
                              : Container(
                            width: 70,
                            height: 70,
                            color: Colors.grey[300],
                            child: const Icon(Icons.image, size: 32),
                          ),
                        ),
                        title: Text(
                          data['title'] ?? '',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text("\$${data['price'] ?? '0'}"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon:
                              const Icon(Icons.edit, color: Colors.green),
                              onPressed: () {
                                editingDocId = drink.id;
                                _titleController.text = data['title'] ?? '';
                                _priceController.text =
                                    (data['price'] ?? '').toString();
                                oldImageUrl = data['image'];
                                selectedImage = null;
                                showForm = true;
                                setState(() {});
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => deleteDrink(drink.id),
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
    );
  }

  Widget buildForm() {
    return Card(
      margin: const EdgeInsets.all(12),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(hintText: "Drink title"),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(hintText: "Price"),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: pickImage,
                  icon: const Icon(Icons.image),
                  label: const Text("Pick Image"),
                ),
                const SizedBox(width: 12),
                if (selectedImage != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(selectedImage!, width: 80, height: 80),
                  )
                else if (oldImageUrl != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(oldImageUrl!, width: 80, height: 80),
                  )
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isSaving ? null : saveDrink,
                child: Text(isSaving
                    ? "Saving..."
                    : (editingDocId == null ? "Add Drink" : "Update Drink")),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
