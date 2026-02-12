import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class AdminBanksPage extends StatefulWidget {
  const AdminBanksPage({Key? key}) : super(key: key);

  @override
  State<AdminBanksPage> createState() => _AdminBanksPageState();
}

class _AdminBanksPageState extends State<AdminBanksPage> {
  final TextEditingController _nameController = TextEditingController();
  Uint8List? _logoBytes;
  bool isSaving = false;

  final cloudName = 'dre1hcks8';
  final uploadPreset = 'flutter_upload';
  final ImagePicker _picker = ImagePicker();

  Future<Uint8List?> pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) return await pickedFile.readAsBytes();
    return null;
  }

  Future<String?> uploadToCloudinary(Uint8List bytes) async {
    try {
      final uri = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
      final request = http.MultipartRequest('POST', uri);
      request.fields['upload_preset'] = uploadPreset;
      request.files.add(http.MultipartFile.fromBytes('file', bytes, filename: 'upload.jpg'));

      final response = await request.send();
      if (response.statusCode == 200) {
        final respStr = await response.stream.bytesToString();
        final data = jsonDecode(respStr);
        return data['secure_url'];
      }
      return null;
    } catch (e) {
      print('Cloudinary upload error: $e');
      return null;
    }
  }

  Future<void> addBank() async {
    if (_nameController.text.isEmpty || _logoBytes == null) return;

    setState(() => isSaving = true);

    final logoUrl = await uploadToCloudinary(_logoBytes!);
    if (logoUrl == null) {
      setState(() => isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Logo upload failed')));
      return;
    }

    await FirebaseFirestore.instance.collection('banks').add({
      'name': _nameController.text,
      'logoUrl': logoUrl,
      'qrImages': {}, // empty initially
      'createdAt': FieldValue.serverTimestamp(),
    });

    _nameController.clear();
    _logoBytes = null;
    setState(() => isSaving = false);
  }

  Future<void> addCurrency(String bankId) async {
    Uint8List? qrKHR;
    Uint8List? qrUSD;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialog) => AlertDialog(
          title: const Text('Add QR Codes'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: () async {
                        qrKHR = await pickImage();
                        setDialog(() {});
                      },
                      child: const Text('Pick KHR QR'),
                    ),
                    const SizedBox(width: 8),
                    if (qrKHR != null)
                      SizedBox(width: 50, height: 50, child: Image.memory(qrKHR!, fit: BoxFit.cover)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: () async {
                        qrUSD = await pickImage();
                        setDialog(() {});
                      },
                      child: const Text('Pick USD QR'),
                    ),
                    const SizedBox(width: 8),
                    if (qrUSD != null)
                      SizedBox(width: 50, height: 50, child: Image.memory(qrUSD!, fit: BoxFit.cover)),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () async {
                if (qrKHR == null || qrUSD == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Pick both KHR and USD QR')));
                  return;
                }

                final urlKHR = await uploadToCloudinary(qrKHR!);
                final urlUSD = await uploadToCloudinary(qrUSD!);
                if (urlKHR == null || urlUSD == null) return;

                final docRef = FirebaseFirestore.instance.collection('banks').doc(bankId);
                await docRef.update({
                  'qrImages.KHR': {'typeA': urlKHR},
                  'qrImages.USD': {'typeA': urlUSD},
                });

                Navigator.pop(context);
              },
              child: const Text('Add QR Codes'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('banks').orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final banks = snapshot.data!.docs;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ...banks.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final qrImages = (data['qrImages'] ?? {}) as Map<String, dynamic>;

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Image.network(data['logoUrl'], width: 50, height: 50),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(data['name'],
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add, color: Colors.green),
                              tooltip: 'Add Currency QR',
                              onPressed: () => addCurrency(doc.id),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              tooltip: 'Delete Bank',
                              onPressed: () => doc.reference.delete(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: ['KHR', 'USD'].map((c) {
                            final qr = qrImages[c] ?? {};
                            return Chip(
                              label: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(c),
                                  if (qr['typeA'] != null)
                                    Image.network(qr['typeA'], width: 40, height: 40),
                                ],
                              ),
                              backgroundColor: Colors.blue[100],
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const Divider(),
              TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Bank Name')),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () async {
                  final bytes = await pickImage();
                  if (bytes != null) setState(() => _logoBytes = bytes);
                },
                child: const Text('Pick Bank Logo'),
              ),
              if (_logoBytes != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Image.memory(_logoBytes!, width: 70, height: 70, fit: BoxFit.cover),
                ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: isSaving ? null : addBank,
                child: isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Add Bank'),
              ),
            ],
          );
        },
      ),
    );
  }
}
