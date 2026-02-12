import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/guest_controller.dart';
import 'CartPage.dart';

class ProductDetailPage extends StatefulWidget {
  final String drinkId;
  final String title;
  final String price;
  final String image;

  const ProductDetailPage({
    super.key,
    required this.drinkId,
    required this.title,
    required this.price,
    required this.image,
  });

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final GuestController guestCtrl = Get.find<GuestController>();

  int quantity = 1;
  int selectedSize = 1;
  int selectedSugar = 2;
  int selectedPreparation = 0;

  final List<double> sizePrices = [0, 0.65, 1.25];
  final List<String> sizeLabels = ['S', 'M', 'L'];
  final List<String> sugarOptions = ['0%', '20%', '50%', '70%', '100%'];
  final List<String> preparationOptions = ['Ice Inside', 'Ice Outside'];

  double get basePrice => double.tryParse(widget.price) ?? 0;
  double get totalPrice => (basePrice + sizePrices[selectedSize]) * quantity;

  // 🎨 THEME
  static const primary = Color(0xFF1460A2);
  static const primarySoft = Color(0xFFE6F0FA);
  static const bgLight = Color(0xFFF7F9FC);
  static const cardWhite = Colors.white;
  static const textDark = Color(0xFF1F2933);
  static const textGrey = Color(0xFF6B7280);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgLight,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildImage(),
            Expanded(child: _buildDetailCard()),
          ],
        ),
      ),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: primary),
            onPressed: () => Navigator.pop(context),
          ),
          Row(
            children: [
              Obx(() {
                final isFav =
                    guestCtrl.favoriteDrinks.contains(widget.drinkId);
                return IconButton(
                  icon: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    color: Colors.redAccent,
                  ),
                  onPressed: () =>
                      guestCtrl.toggleFavorite(widget.drinkId),
                );
              }),
              IconButton(
                icon: const Icon(Icons.shopping_bag_outlined,
                    color: primary),
                onPressed: () => Get.to(() => CartPage()),
              ),
            ],
          )
        ],
      ),
    );
  }

  // IMAGE
  Widget _buildImage() {
    return SizedBox(
      height: 220,
      child: Center(
        child: Image.network(widget.image, fit: BoxFit.contain),
      ),
    );
  }

  // DETAIL CARD
  Widget _buildDetailCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: const BoxDecoration(
        color: cardWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 12,
            offset: Offset(0, -4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: textDark,
                  ),
                ),
              ),
              _buildQuantity(),
            ],
          ),

          const SizedBox(height: 6),
          const Text(
            "Customize your drink just the way you like it.",
            style: TextStyle(color: textGrey),
          ),

          const SizedBox(height: 24),
          _buildSize(),
          const SizedBox(height: 20),
          _buildOptions("Sugar", sugarOptions, selectedSugar,
              (i) => setState(() => selectedSugar = i)),
          const SizedBox(height: 20),
          _buildOptions("Preparation", preparationOptions,
              selectedPreparation,
              (i) => setState(() => selectedPreparation = i)),

          const Spacer(),
          _buildBottomBar(),
        ],
      ),
    );
  }

  // QUANTITY
  Widget _buildQuantity() {
    return Container(
      decoration: BoxDecoration(
        color: primarySoft,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.remove, color: primary),
            onPressed: () {
              if (quantity > 1) setState(() => quantity--);
            },
          ),
          Text(quantity.toString(),
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: textDark)),
          IconButton(
            icon: const Icon(Icons.add, color: primary),
            onPressed: () => setState(() => quantity++),
          ),
        ],
      ),
    );
  }

  // SIZE
  Widget _buildSize() {
    return Row(
      children: [
        const Text(
          "Size",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: textDark,
          ),
        ),
        const Spacer(),
        Row(
          children: List.generate(sizeLabels.length, (i) {
            final selected = selectedSize == i;
            return GestureDetector(
              onTap: () => setState(() => selectedSize = i),
              child: Container(
                margin: const EdgeInsets.only(left: 10),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? primary : cardWhite,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: primary),
                ),
                child: Text(
                  sizeLabels[i],
                  style: TextStyle(
                    color: selected ? Colors.white : textDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }),
        )
      ],
    );
  }

  // OPTIONS
  Widget _buildOptions(
      String label, List<String> list, int selected, Function(int) onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: textDark,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          children: List.generate(list.length, (i) {
            final isSel = selected == i;
            return GestureDetector(
              onTap: () => onTap(i),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSel ? primarySoft : cardWhite,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: isSel ? primary : Colors.grey.shade300),
                ),
                child: Text(
                  list[i],
                  style: const TextStyle(
                    color: textDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  // BOTTOM BAR
  Widget _buildBottomBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Total", style: TextStyle(color: textGrey)),
            Text(
              "\$${totalPrice.toStringAsFixed(2)}",
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: textDark,
              ),
            ),
          ],
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            padding:
                const EdgeInsets.symmetric(horizontal: 30, vertical: 16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          ),
          onPressed: () {
            guestCtrl.addToCart(
              widget.title,
              totalPrice,
              widget.image,
              quantity: quantity,
              sugar: sugarOptions[selectedSugar],
              preparation: preparationOptions[selectedPreparation],
            );
            Get.to(() => CartPage());
          },
          child: const Text(
            "Add to Cart",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        )
      ],
    );
  }
}
