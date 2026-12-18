import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'base_layout.dart';
import 'product_detail_screen.dart';
import 'api_config.dart';

/// ================= PRODUCT MODEL =================
class Product {
  final int id;
  final String name;
  final String category;
  final double price;
  final String description;
  final String ageRange;
  final String image;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.ageRange,
    required this.image,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['product_id'],
      name: json['product_name'],
      category: json['category'],
      price: double.parse(json['price'].toString()),
      description: json['description'],
      ageRange: json['age_range'],
      image: json['product_image'] ?? '',
    );
  }
}

/// ================= PRODUCTS SCREEN =================
class ProductsScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const ProductsScreen({
    super.key,
    required this.userData,
  });

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late Future<List<Product>> futureProducts;

  List<Product> allProducts = [];
  List<Product> filteredProducts = [];

  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    futureProducts = fetchProducts();
  }

  Future<List<Product>> fetchProducts() async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/api/products/"),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      allProducts = data.map((item) => Product.fromJson(item)).toList();
      filteredProducts = allProducts;
      return allProducts;
    } else {
      throw Exception('Failed to load products');
    }
  }

  void filterProducts(String query) {
    setState(() {
      filteredProducts = allProducts.where((product) {
        return product.name.toLowerCase().contains(query.toLowerCase()) ||
            product.category.toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BaseLayout(
      userData: widget.userData,
      child: Column(
        children: [

          /// SEARCH BAR
          TextField(
            controller: searchController,
            onChanged: filterProducts,
            decoration: InputDecoration(
              hintText: "Search products...",
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
          ),

          const SizedBox(height: 20),

          /// PRODUCT GRID
          Expanded(
            child: FutureBuilder<List<Product>>(
              future: futureProducts,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }

                if (filteredProducts.isEmpty) {
                  return const Center(child: Text("No products found"));
                }

                return GridView.builder(
                  itemCount: filteredProducts.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 20,
                    childAspectRatio: 0.75,
                  ),
                  itemBuilder: (context, index) {
                    final product = filteredProducts[index];

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProductDetailScreen(
                              product: product,
                              userData: widget.userData, // ✅ ADDED
                            ),
                          ),
                        );
                      },
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 4,
                        child: Column(
                          children: [

                            /// PRODUCT IMAGE
                            Expanded(
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(20),
                                ),
                                child: product.image.isNotEmpty
                                    ? Image.network(
                                  product.image.startsWith("http")
                                      ? product.image
                                      : "${ApiConfig.baseUrl}${product.image}",
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  errorBuilder:
                                      (context, error, stackTrace) {
                                    return const Icon(
                                      Icons.image_not_supported,
                                      size: 50,
                                    );
                                  },
                                )
                                    : const Icon(
                                  Icons.image,
                                  size: 50,
                                ),
                              ),
                            ),

                            /// PRODUCT INFO
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                children: [
                                  Text(
                                    product.name,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text("₹ ${product.price}"),
                                ],
                              ),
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