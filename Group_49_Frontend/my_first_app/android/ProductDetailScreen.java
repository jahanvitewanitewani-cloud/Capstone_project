import 'package:flutter/material.dart';
import 'base_layout.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    return BaseLayout(   // 👈 using your base layout
      selectedIndex: 0,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// BACK BUTTON
            IconButton(
              icon: const Icon(
                Icons.arrow_back,
                color: Color(0xFF4E342E),
              ),
              onPressed: () {
                Navigator.pop(context);
              },
            ),

            const SizedBox(height: 10),

            /// HERO IMAGE
            Hero(
              tag: product.id,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(
                  product.image,
                  height: 250,
                  width: double.infinity,
                  fit: BoxFit.cover,  // change to contain if needed
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// PRODUCT NAME
            Text(
              product.name,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            /// PRODUCT PRICE
            Text(
              product.price,
              style: const TextStyle(
                fontSize: 20,
                color: Color(0xFF5D4037),
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "Premium quality product for your pet. Durable, safe and stylish. Perfect for everyday use.",
              style: TextStyle(fontSize: 15),
            ),

            const SizedBox(height: 40),

            /// ADD TO CART BUTTON
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5D4037),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: () {},
                child: const Text(
                  "Add to Cart",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}