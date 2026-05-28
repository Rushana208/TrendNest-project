import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_routes.dart';
import '../../core/widgets/bottom_nav_bar.dart';
import '../../core/widgets/product_image.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../utils/error_handler.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.user != null) {
        context.read<WishlistProvider>().loadWishlist(auth.user!.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final wishlistProvider = context.watch<WishlistProvider>();
    final cartProvider = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      bottomNavigationBar: const TrendNestBottomNavBar(currentIndex: 3),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1A1A)),
          onPressed: () => Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.home,
            (route) => false,
          ),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("My Wishlist",
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F0F5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text("${wishlistProvider.itemCount} ITEMS",
                  style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF888888))),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, size: 24, color: Color(0xFF1A1A1A)),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.notifications),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: wishlistProvider.isEmpty
                ? _buildEmptyState()
                : wishlistProvider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        itemCount: wishlistProvider.wishlistProducts.length,
                        itemBuilder: (context, index) {
                          return _buildWishlistItem(context, wishlistProvider, cartProvider, index);
                        },
                      ),
          ),
          if (!wishlistProvider.isEmpty) _buildBottomBar(context, wishlistProvider, cartProvider),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.favorite_border, size: 64, color: Color(0xFFE0E0E0)),
          const SizedBox(height: 16),
          Text("Your wishlist is empty",
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF888888))),
          const SizedBox(height: 8),
          Text("Add items you love to your wishlist",
              style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFFBBBBBB))),
        ],
      ),
    );
  }

  Widget _buildWishlistItem(BuildContext context, WishlistProvider wishlistProvider, CartProvider cartProvider, int index) {
    final product = wishlistProvider.wishlistProducts[index];
    final hasSale = product.oldPrice != null;

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppRoutes.productDetails, arguments: product),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 3))],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: ProductImage(
                    imagePath: product.image,
                    width: 75, height: 90,
                    fit: BoxFit.cover,
                    fallbackColor: Color(product.color),
                  ),
                ),
                if (hasSale)
                  Positioned(
                    top: 6, left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF6B6B),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text("SALE",
                          style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
              ],
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.brand,
                        style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: const Color(0xFFFF6B6B), letterSpacing: 0.5)),
                    const SizedBox(height: 4),
                    Text(product.name,
                        style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(product.formattedPrice,
                            style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.bold, color: const Color(0xFFFF6B6B))),
                        if (hasSale) ...[
                          const SizedBox(width: 8),
                          Text(product.formattedOldPrice!,
                              style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFFBBBBBB), decoration: TextDecoration.lineThrough)),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),

            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    final auth = context.read<AuthProvider>();
                    if (auth.user != null) {
                      wishlistProvider.removeFromWishlist(auth.user!.id, product.id);
                    }
                  },
                  child: const Icon(Icons.favorite, size: 22, color: Color(0xFFFF6B6B)),
                ),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: () {
                    cartProvider.addItem(product);
                    ErrorHandler.showToast(context, "${product.name} added to cart!");
                  },
                  child: const Icon(Icons.shopping_bag_outlined, size: 20, color: Color(0xFF888888)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, WishlistProvider wishlistProvider, CartProvider cartProvider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -4))],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: () {
            for (final product in wishlistProvider.wishlistProducts) {
              cartProvider.addItem(product);
            }
            ErrorHandler.showToast(context, "All items added to cart!");
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF6B6B),
            elevation: 0,
            shape: const StadiumBorder(),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text("Add All to Cart",
                  style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}
