import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'admin_add_product_to_promotion.dart';

class AdminViewProductsPage extends StatefulWidget {
  const AdminViewProductsPage({super.key});

  @override
  State<AdminViewProductsPage> createState() => _AdminViewProductsPageState();
}

class _AdminViewProductsPageState extends State<AdminViewProductsPage> {
  String filterType = "All";
  final List<String> types = ["All", "Special Drink", "Other Drink", "Promotion"];

  String getCollectionName(String type) {
    switch (type) {
      case "Special Drink":
        return "special_drinks";
      case "Other Drink":
        return "other_drinks";
      case "Promotion":
        return "promotions";
      default:
        return "";
    }
  }

  Future<void> deleteProduct(String collection, String docId) async {
    await FirebaseFirestore.instance.collection(collection).doc(docId).delete();
  }

  Future<void> updateProduct(String collection, String docId, Map<String, dynamic> data) async {
    await FirebaseFirestore.instance.collection(collection).doc(docId).update(data);
  }

  Widget buildProductImage(dynamic image) {
    if (image == null || image.toString().isEmpty) {
      return const Icon(Icons.image, size: 50);
    }

    try {
      String img = image.toString();
      if (img.startsWith('http')) {
        return Image.network(img, width: 50, height: 50, fit: BoxFit.cover);
      }
      if (img.contains(',')) img = img.split(',').last;
      return Image.memory(base64Decode(img), width: 50, height: 50, fit: BoxFit.cover);
    } catch (_) {
      return const Icon(Icons.broken_image, color: Colors.red, size: 50);
    }
  }

  Stream<List<QueryDocumentSnapshot>> getAllProductsStream() {
    return FirebaseFirestore.instance
        .collection("special_drinks")
        .snapshots()
        .asyncMap((specialSnap) async {
      final otherSnap = await FirebaseFirestore.instance.collection("other_drinks").get();
      final promoSnap = await FirebaseFirestore.instance.collection("promotions").get();
      return [...specialSnap.docs, ...otherSnap.docs, ...promoSnap.docs];
    });
  }

  Future<bool?> showDeleteConfirmation(BuildContext context, String title) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirm Delete"),
        content: Text("Are you sure you want to delete '$title'?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Delete")),
        ],
      ),
    );
  }

  Future<void> showEditDialog(String collection, String docId, Map<String, dynamic> data) async {
    final titleController = TextEditingController(text: data['title'] ?? '');
    final priceController = TextEditingController(text: data['price']?.toString() ?? '');
    final discountController = TextEditingController(text: data['discount']?.toString() ?? '');

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Edit Product"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(labelText: "Title")),
            TextField(controller: priceController, decoration: const InputDecoration(labelText: "Price"), keyboardType: TextInputType.number),
            TextField(controller: discountController, decoration: const InputDecoration(labelText: "Discount (%)"), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              try {
                await updateProduct(collection, docId, {
                  'title': titleController.text,
                  'price': double.tryParse(priceController.text) ?? 0,
                  'discount': int.tryParse(discountController.text) ?? 0,
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Product updated successfully")),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Failed to update product: $e")),
                );
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("View Products", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1460A2),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: DropdownButton<String>(
              value: filterType,
              items: types.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
              onChanged: (value) => setState(() => filterType = value!),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<QueryDocumentSnapshot>>(
              stream: filterType == "All"
                  ? getAllProductsStream()
                  : FirebaseFirestore.instance
                  .collection(getCollectionName(filterType))
                  .snapshots()
                  .map((snap) => snap.docs),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("No products found"));
                }

                final docs = snapshot.data!;

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final docId = docs[index].id;
                    final collection = docs[index].reference.parent.id;
                    final isPromotion = collection == "promotions";

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: buildProductImage(data['image']),
                        title: Text(data['title'] ?? ''),
                        subtitle: Text(
                            'Price: \$${data['price'] ?? 0} | Discount: ${data['discount'] ?? 0}%'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isPromotion)
                              IconButton(
                                icon: const Icon(Icons.arrow_forward_ios, size: 20, color: Colors.grey),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AdminAddProductToPromotionPage(
                                        promotionId: docId,
                                        promotionTitle: data['title'] ?? '',
                                      ),
                                    ),
                                  );
                                },
                              ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.orange),
                              onPressed: () => showEditDialog(collection, docId, data),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                final confirm = await showDeleteConfirmation(context, data['title'] ?? '');
                                if (confirm == true) {
                                  try {
                                    await deleteProduct(collection, docId);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text("Product deleted")),
                                    );
                                  } catch (e) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text("Error deleting product: $e")),
                                    );
                                  }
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
    );
  }
}
