import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';

class AdminAddProductToPromotionPage extends StatefulWidget {
  final String promotionId;
  final String promotionTitle;

  const AdminAddProductToPromotionPage({
    super.key,
    required this.promotionId,
    required this.promotionTitle,
  });

  @override
  State<AdminAddProductToPromotionPage> createState() =>
      _AdminAddProductToPromotionPageState();
}

class _AdminAddProductToPromotionPageState
    extends State<AdminAddProductToPromotionPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  Uint8List? selectedImage;
  bool isSaving = false;

  String selectedCategory = "Popular";
  final List<String> categories = ["Popular", "New", "Menu"];

  final String cloudName = "dre1hcks8";
  final String uploadPreset = "flutter_upload";
  final Dio dio = Dio();

  Future<void> pickImage() async {
    FilePickerResult? result =
    await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.single.bytes != null) {
      setState(() => selectedImage = result.files.single.bytes);
    }
  }

  Future<String?> uploadToCloudinary(Uint8List imageBytes) async {
    try {
      FormData formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(imageBytes, filename: 'upload.jpg'),
        'upload_preset': uploadPreset,
      });

      final response = await dio.post(
        "https://api.cloudinary.com/v1_1/$cloudName/image/upload",
        data: formData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data['secure_url'];
      }
      return null;
    } catch (e) {
      print("Cloudinary exception: $e");
      return null;
    }
  }

  Future<void> addProduct() async {
    if (_titleController.text.isEmpty ||
        _priceController.text.isEmpty ||
        selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Please fill all fields and pick an image")),
      );
      return;
    }

    setState(() => isSaving = true);

    String? imageUrl = await uploadToCloudinary(selectedImage!);
    if (imageUrl == null) {
      setState(() => isSaving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Image upload failed")));
      return;
    }

    await FirebaseFirestore.instance
        .collection('promotions')
        .doc(widget.promotionId)
        .collection('products')
        .add({
      'title': _titleController.text,
      'price': _priceController.text,
      'category': selectedCategory,
      'image': imageUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });

    _titleController.clear();
    _priceController.clear();
    selectedImage = null;
    selectedCategory = "Popular";

    setState(() => isSaving = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("Product added!")));
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    bool isNumber = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        contentPadding:
        const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Future<void> editProductDialog(Map<String, dynamic> product) async {
    final TextEditingController titleController =
    TextEditingController(text: product['title']);
    final TextEditingController priceController =
    TextEditingController(text: product['price']);
    String category = product['category'];
    Uint8List? imageBytes;

    await showDialog(
        context: context,
        builder: (_) => StatefulBuilder(builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text("Edit Product"),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  _buildTextField(controller: titleController, hint: "Title"),
                  const SizedBox(height: 10),
                  _buildTextField(
                      controller: priceController, hint: "Price", isNumber: true),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: category,
                    items: categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (val) => setStateDialog(() => category = val!),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () async {
                          FilePickerResult? result =
                          await FilePicker.platform
                              .pickFiles(type: FileType.image);
                          if (result != null &&
                              result.files.single.bytes != null) {
                            setStateDialog(
                                    () => imageBytes = result.files.single.bytes);
                          }
                        },
                        icon: const Icon(Icons.image),
                        label: const Text("Change Image"),
                      ),
                      const SizedBox(width: 12),
                      if (imageBytes != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(imageBytes!,
                              width: 50, height: 50, fit: BoxFit.cover),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel")),
              ElevatedButton(
                  onPressed: () async {
                    String? imageUrl = product['image'];
                    if (imageBytes != null) {
                      imageUrl = await uploadToCloudinary(imageBytes!);
                    }
                    await FirebaseFirestore.instance
                        .collection('promotions')
                        .doc(widget.promotionId)
                        .collection('products')
                        .doc(product['id'])
                        .update({
                      'title': titleController.text,
                      'price': priceController.text,
                      'category': category,
                      'image': imageUrl,
                    });
                    Navigator.pop(context);
                  },
                  child: const Text("Save")),
            ],
          );
        }));
  }

  @override
  Widget build(BuildContext context) {
    final productsStream = FirebaseFirestore.instance
        .collection('promotions')
        .doc(widget.promotionId)
        .collection('products')
        .orderBy('createdAt', descending: true)
        .snapshots();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        backgroundColor: Color(0xFF1460A2),
        centerTitle: true,
        title: Text(
          "Promotion: ${widget.promotionTitle}",
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // Form to add product
            Card(
              shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 6,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildTextField(
                        controller: _titleController, hint: "Product Title"),
                    const SizedBox(height: 10),
                    _buildTextField(
                        controller: _priceController, hint: "Price", isNumber: true),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      decoration:
                      const InputDecoration(labelText: "Select Category"),
                      items: categories
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (val) => setState(() => selectedCategory = val!),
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
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.memory(
                              selectedImage!,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: isSaving
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Icon(
                          Icons.add,
                          color: Colors.white,
                        ),
                        label: const Text(
                          "Add Product",
                          style: TextStyle(color: Colors.white),
                        ),
                        onPressed: isSaving ? null : addProduct,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          backgroundColor: Color(0xFF1460A2),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Product List with Edit/Delete
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: productsStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text("No products added yet"));
                  }

                  final docs = snapshot.data!.docs;

                  return ListView.separated(
                    itemCount: docs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final data = doc.data() as Map<String, dynamic>;
                      data['id'] = doc.id;
                      final title = data['title'] ?? '';
                      final price = data['price'] ?? '';
                      final category = data['category'] ?? '';
                      final imageUrl = data['image'];

                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.2),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          leading: imageUrl != null
                              ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              imageUrl,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                            ),
                          )
                              : const Icon(Icons.image, size: 50),
                          title: Text(title,
                              style:
                              const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text("Category: $category\nPrice: \$${price}"),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => editProductDialog(data),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: const Text("Delete Product"),
                                      content: const Text(
                                          "Are you sure you want to delete this product?"),
                                      actions: [
                                        TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, false),
                                            child: const Text("Cancel")),
                                        ElevatedButton(
                                            onPressed: () =>
                                                Navigator.pop(context, true),
                                            child: const Text("Delete")),
                                      ],
                                    ),
                                  );
                                  if (confirm == true) {
                                    await FirebaseFirestore.instance
                                        .collection('promotions')
                                        .doc(widget.promotionId)
                                        .collection('products')
                                        .doc(data['id'])
                                        .delete();
                                  }
                                },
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
