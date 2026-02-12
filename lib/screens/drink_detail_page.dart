import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddDrinkPage extends StatefulWidget {
  final String categoryId;

  const AddDrinkPage({super.key, required this.categoryId});

  @override
  State<AddDrinkPage> createState() => _AddDrinkPageState();
}

class _AddDrinkPageState extends State<AddDrinkPage> {
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  Uint8List? selectedImage;
  bool isSaving = false;

  Future<void> pickImage() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );

    if (result != null && result.files.single.bytes != null) {
      setState(() => selectedImage = result.files.single.bytes);
    }
  }

  Future<void> saveDrink() async {
    if (_titleController.text.isEmpty || _priceController.text.isEmpty) return;
    setState(() => isSaving = true);

    String? base64Image;
    if (selectedImage != null) base64Image = base64Encode(selectedImage!);

    await FirebaseFirestore.instance.collection('drinks').add({
      'title': _titleController.text,
      'price': double.tryParse(_priceController.text) ?? 0,
      'image': base64Image,
      'categoryId': widget.categoryId,
      'createdAt': FieldValue.serverTimestamp(),
    });

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Drink"), backgroundColor: const Color(0xFF1460A2)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _titleController, decoration: const InputDecoration(labelText: "Title")),
            const SizedBox(height: 10),
            TextField(controller: _priceController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Price")),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: pickImage,
              icon: const Icon(Icons.image),
              label: const Text("Pick Image"),
            ),
            const SizedBox(height: 10),
            if (selectedImage != null)
              Image.memory(selectedImage!, height: 100, width: 100, fit: BoxFit.cover),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: isSaving ? null : saveDrink,
              child: isSaving ? const CircularProgressIndicator() : const Text("Save Drink"),
            ),
          ],
        ),
      ),
    );
  }
}
