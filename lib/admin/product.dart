import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:project2/admin/viewproduct.dart';

class AdminAddProductPage extends StatefulWidget {
  const AdminAddProductPage({super.key});

  @override
  State<AdminAddProductPage> createState() => _AdminAddProductPageState();
}

class _AdminAddProductPageState extends State<AdminAddProductPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _distanceController = TextEditingController();
  final TextEditingController _deliveryPriceController = TextEditingController();

  Uint8List? selectedImage;      // main image
  Uint8List? selectedOtherImage; // shop image
  bool isSaving = false;

  String selectedType = "Special Drink";
  List<String> types = ["Special Drink", "Other Drink", "Promotion"];
  int selectedDiscount = 0;

  final String cloudName = "dre1hcks8";
  final String uploadPreset = "flutter_upload";
  final Dio dio = Dio();

  // Pick main image
  Future<void> pickImage() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.single.bytes != null) {
      setState(() => selectedImage = result.files.single.bytes);
    }
  }

  // Pick shop image
  Future<void> pickOtherImage() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.single.bytes != null) {
      setState(() => selectedOtherImage = result.files.single.bytes);
    }
  }

  // Upload image to Cloudinary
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
    if (_titleController.text.isEmpty || selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill title and pick main image")),
      );
      return;
    }

    setState(() => isSaving = true);

    String? mainUrl = await uploadToCloudinary(selectedImage!);
    if (mainUrl == null) {
      setState(() => isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Main image upload failed")),
      );
      return;
    }

    String? shopUrl = mainUrl; // fallback
    if (selectedOtherImage != null) {
      final uploaded = await uploadToCloudinary(selectedOtherImage!);
      if (uploaded != null) shopUrl = uploaded;
    }

    String? priceValue =
    (selectedType == "Promotion" && _priceController.text.isEmpty)
        ? null
        : _priceController.text;

    String collectionName = selectedType == "Special Drink"
        ? "special_drinks"
        : selectedType == "Other Drink"
        ? "other_drinks"
        : "promotions";

    await FirebaseFirestore.instance.collection(collectionName).add({
      'title': _titleController.text,
      'price': priceValue,
      'discount': selectedType == "Promotion" ? selectedDiscount : 0,
      'distance': _distanceController.text,
      'deliveryprice': _deliveryPriceController.text,
      'image': mainUrl,
      'otherImage': shopUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });

    _titleController.clear();
    _priceController.clear();
    _distanceController.clear();
    _deliveryPriceController.clear();
    selectedImage = null;
    selectedOtherImage = null;
    selectedDiscount = 0;

    setState(() => isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Product added successfully!")),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    bool optional = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: hint.toLowerCase().contains("price") ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        hintText: optional ? "$hint (Optional)" : hint,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        backgroundColor: Colors.white,
        centerTitle: true,
        title: const Text("Add Product", style: TextStyle(color: Colors.black)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      value: selectedType,
                      decoration: const InputDecoration(labelText: "Select Type"),
                      items: types.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedType = value!;
                          selectedDiscount = 0;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(controller: _titleController, hint: "Title"),
                    const SizedBox(height: 12),
                    _buildTextField(
                        controller: _priceController,
                        hint: "Price",
                        optional: selectedType == "Promotion"),
                    const SizedBox(height: 12),
                    _buildTextField(controller: _distanceController, hint: "Distance / Time", optional: true),
                    const SizedBox(height: 12),
                    _buildTextField(controller: _deliveryPriceController, hint: "Delivery Price", optional: true),
                    if (selectedType == "Promotion") ...[
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        value: selectedDiscount,
                        decoration: const InputDecoration(labelText: "Discount"),
                        items: const [
                          DropdownMenuItem(value: 0, child: Text("No Discount")),
                          DropdownMenuItem(value: 10, child: Text("10% OFF")),
                          DropdownMenuItem(value: 20, child: Text("20% OFF")),
                          DropdownMenuItem(value: 50, child: Text("50% OFF")),
                        ],
                        onChanged: (value) {
                          setState(() => selectedDiscount = value!);
                        },
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: pickImage,
                          icon: const Icon(Icons.image),
                          label: const Text("Pick Main Image"),
                        ),
                        const SizedBox(width: 12),
                        if (selectedImage != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.memory(selectedImage!, width: 90, height: 90, fit: BoxFit.cover),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: pickOtherImage,
                          icon: const Icon(Icons.image),
                          label: const Text("Pick Shop Image"),
                        ),
                        const SizedBox(width: 12),
                        if (selectedOtherImage != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.memory(selectedOtherImage!, width: 90, height: 90, fit: BoxFit.cover),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isSaving ? null : addProduct,
                        child: isSaving
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text("Save Product"),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.visibility),
                        label: const Text("View Products"),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const AdminViewProductsPage()),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
