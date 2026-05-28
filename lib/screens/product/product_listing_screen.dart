import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_routes.dart';
import '../../core/widgets/bottom_nav_bar.dart';
import '../../core/widgets/product_image.dart';
import '../../models/product.dart';
import '../../providers/product_provider.dart';

class ProductListingScreen extends StatefulWidget {
  const ProductListingScreen({super.key});

  @override
  State<ProductListingScreen> createState() => _ProductListingScreenState();
}

class _ProductListingScreenState extends State<ProductListingScreen> {
  final List<String> _filters = ["All", "Dresses", "Tops", "Skirts", "Coats", "Sale"];
  int _activeFilterIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ProductProvider>();
      if (provider.activeCategory != null) {
        provider.loadProducts(category: provider.activeCategory);
      } else {
        provider.loadProducts();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final products = productProvider.products;

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      bottomNavigationBar: const TrendNestBottomNavBar(currentIndex: 1),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1A1A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Women's Fashion",
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A)),
        ),
        actions: const [
          Icon(Icons.tune_outlined, size: 24, color: Color(0xFF1A1A1A)),
          SizedBox(width: 12),
          Icon(Icons.grid_view_outlined, size: 24, color: Color(0xFF1A1A1A)),
          SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          Container(
            height: 90,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFF6B6B), Color(0xFFFF4757)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("SPRING / SUMMER 2025",
                        style: GoogleFonts.inter(fontSize: 10, color: Colors.white60, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
                    Text("New Season", style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                    Text("Up to 40% Off", style: GoogleFonts.inter(fontSize: 12, color: Colors.white.withValues(alpha: 0.8))),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.white)),
                  child: Text("Shop Now →", style: GoogleFonts.inter(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: _filters.asMap().entries.map((entry) {
                  return GestureDetector(
                    onTap: () {
                      setState(() => _activeFilterIndex = entry.key);
                      final cat = entry.value == 'All' ? null : entry.value;
                      context.read<ProductProvider>().setCategory(cat);
                    },
                    child: Container(
                      height: 34,
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: _activeFilterIndex == entry.key ? const Color(0xFF2C2C54) : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _activeFilterIndex == entry.key ? Colors.transparent : const Color(0xFFE8E8E8),
                        ),
                      ),
                      child: Center(
                        child: Text(entry.value,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _activeFilterIndex == entry.key ? Colors.white : const Color(0xFF888888),
                            )),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          Expanded(
            child: productProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : products.isEmpty
                    ? Center(
                        child: Text('No products found',
                            style: GoogleFonts.poppins(fontSize: 16, color: const Color(0xFF888888))),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: products.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.54,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 12,
                        ),
                        itemBuilder: (context, index) {
                          return _buildProductCard(context, products[index]);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Product product) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppRoutes.productDetails, arguments: product.id),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.07), blurRadius: 12, offset: const Offset(0, 3))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: ProductImage(
                    imagePath: product.image,
                    height: 195,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    fallbackColor: Color(product.color),
                  ),
                ),
                if (product.badge != null)
                  Positioned(
                    top: 8, left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: product.isSoldOut ? const Color(0xFF9E9E9E) : const Color(0xFFFF6B6B),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(product.badge!,
                          style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                Positioned(
                  top: 8, right: 8,
                  child: Container(
                    width: 30, height: 30,
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.26), shape: BoxShape.circle),
                    child: Icon(
                      product.isWishlisted ? Icons.favorite : Icons.favorite_border,
                      size: 18,
                      color: product.isWishlisted ? const Color(0xFFFF6B6B) : Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.brand,
                      style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: const Color(0xFF888888))),
                  const SizedBox(height: 2),
                  Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(product.formattedPrice,
                              style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.bold, color: const Color(0xFFFF6B6B))),
                          if (product.formattedOldPrice != null)
                            Text(product.formattedOldPrice!,
                                style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF888888), decoration: TextDecoration.lineThrough)),
                        ],
                      ),
                      Container(
                        width: 32, height: 32,
                        decoration: BoxDecoration(
                          color: product.isSoldOut ? const Color(0xFFE0E0E0) : const Color(0xFF2C2C54),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.add, size: 18,
                            color: product.isSoldOut ? const Color(0xFF888888) : Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
