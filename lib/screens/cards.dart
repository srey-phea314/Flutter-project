import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'category_detail_page.dart';

class CategoryCard extends StatelessWidget {
  final String title;
  final String categoryId;
  final String? image;
  final Uint8List? imageBytes;

  const CategoryCard({
    super.key,
    required this.title,
    required this.categoryId,
    this.image,
    this.imageBytes,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CategoryDetailPage(
              categoryId: categoryId,
              categoryTitle: title,
            ),
          ),
        );
      },
      child: Container(
        width: 100,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.blueGrey[100],
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: buildImage(),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget buildImage() {
    if (imageBytes != null) {
      return Image.memory(imageBytes!,
          height: 50, width: 50, fit: BoxFit.cover);
    }

    if (image != null) {
      if (image!.startsWith("http")) {
        return CachedNetworkImage(
          imageUrl: image!,
          height: 50,
          width: 50,
          fit: BoxFit.cover,
        );
      } else {
        try {
          return Image.memory(
            base64Decode(image!),
            height: 50,
            width: 50,
            fit: BoxFit.cover,
          );
        } catch (_) {
          return Image.asset(
            image!,
            height: 50,
            width: 50,
            fit: BoxFit.cover,
          );
        }
      }
    }

    return Container(
      height: 50,
      width: 50,
      color: Colors.grey[300],
      child: const Icon(Icons.image),
    );
  }
}
