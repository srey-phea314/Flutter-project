import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class PromotionCard extends StatelessWidget {
  final String title;
  final String distance;
  final String price;
  final String discount;
  final String image;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;
  final VoidCallback? onCardTap;

  const PromotionCard({
    super.key,
    required this.title,
    required this.distance,
    required this.price,
    required this.discount,
    required this.image,
    this.isFavorite = false,
    this.onFavoriteToggle,
    this.onCardTap,
  });

  /// 🔥 SMART IMAGE HANDLER
  Widget _buildImage() {
    // Network image (Cloudinary)
    if (image.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: image,
        width: 120,
        height: 120,
        fit: BoxFit.cover,
        placeholder: (context, url) =>
            Container(color: Colors.grey[300]),
        errorWidget: (context, url, error) =>
        const Icon(Icons.broken_image),
      );
    }

    // Asset image
    return Image.asset(
      image,
      width: 120,
      height: 120,
      fit: BoxFit.cover,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onCardTap,
      child: Stack(
        children: [
          Container(
            width: 320,
            height: 160,
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$distance Mins-Coffee',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.delivery_dining,
                              size: 18, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                          '$price\$0.5',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.red),
                          borderRadius: BorderRadius.circular(14),
                          color: Colors.red.withOpacity(0.1),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.local_offer,
                                size: 14, color: Colors.red),
                            const SizedBox(width: 4),
                            Text(
                              '$discount% OFF',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: _buildImage(), // ✅ FIX HERE
                ),
              ],
            ),
          ),
          Positioned(
            top: 16,
            right: 18,
            child: GestureDetector(
              onTap: onFavoriteToggle,
              child: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: Colors.redAccent,
                size: 26,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
