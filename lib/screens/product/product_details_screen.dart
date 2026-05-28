import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/product_image.dart';
import '../../models/product.dart';
import '../../providers/product_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../providers/auth_provider.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _quantity = 1;
  int _selectedColorIndex = 0;
  int _selectedSizeIndex = 2;
  Product? _product;
  bool _isLoading = true;

  final List<Color> _colors = const [
    Color(0xFF1A1A1A),
    Color(0xFF4A90D9),
    Color(0xFF2E7D32),
    Color(0xFFD4A017),
  ];

  final List<String> _sizes = const ["XS", "S", "M", "L", "XL"];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_product == null) {
      _loadProduct();
    }
  }

  Future<void> _loadProduct() async {
    final productId = ModalRoute.of(context)?.settings.arguments as String?;
    if (productId == null) {
      setState(() => _isLoading = false);
      return;
    }
    try {
      final product = await context.read<ProductProvider>().getProductById(productId);
      if (mounted) setState(() { _product = product; _isLoading = false; });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(backgroundColor: Colors.white, elevation: 0),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final product = _product;

    if (product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Product Not Found")),
        body: const Center(child: Text("Product not found")),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned(
            top: 0, left: 0, right: 0,
            height: MediaQuery.of(context).size.height * 0.45,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ProductImage(imagePath: product.image, fit: BoxFit.cover),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.white.withValues(alpha: 0.1),
                          Colors.white,
                        ],
                        stops: const [0.7, 0.85, 1.0],
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildCircleButton(icon: Icons.arrow_back, onTap: () => Navigator.pop(context)),
                        Row(
                          children: [
                            _buildCircleButton(icon: Icons.share_outlined),
                            const SizedBox(width: 10),
                            Consumer<WishlistProvider>(
                              builder: (context, wishlist, _) {
                                final isWishlisted = wishlist.isWishlisted(product.id);
                                return _buildCircleButton(
                                  icon: isWishlisted ? Icons.favorite : Icons.favorite_border,
                                  color: isWishlisted ? const Color(0xFFFF6B6B) : const Color(0xFF888888),
                                  onTap: () {
                                    final auth = context.read<AuthProvider>();
                                    final uid = auth.user?.id;
                                    if (uid != null) {
                                      wishlist.toggleWishlist(userId: uid, productId: product.id);
                                    }
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 40, left: 0, right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (index) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        height: 4,
                        width: index == 0 ? 16 : 8,
                        decoration: BoxDecoration(
                          color: index == 0 ? const Color(0xFF2C2C54) : const Color(0xFFE8E8E8),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),

          Positioned.fill(
            top: MediaQuery.of(context).size.height * 0.42,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(product.brand.toUpperCase(),
                            style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF888888), letterSpacing: 1)),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Color(0xFFFFD93D), size: 16),
                            const SizedBox(width: 4),
                            Text("${product.rating} (${product.reviewCount}k Reviews)",
                                style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF888888))),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(product.name,
                        style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFF1A1A1A))),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(product.formattedPrice,
                            style: GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.bold, color: const Color(0xFFFF6B6B))),
                        if (product.formattedOldPrice != null) ...[
                          const SizedBox(width: 8),
                          Text(product.formattedOldPrice!,
                              style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFFBBBBBB), decoration: TextDecoration.lineThrough)),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(color: Color(0xFFF0F0F0), thickness: 1),
                    const SizedBox(height: 16),

                    Text("Color",
                        style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
                    const SizedBox(height: 10),
                    Row(
                      children: List.generate(_colors.length, (index) {
                        bool isSelected = _selectedColorIndex == index;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedColorIndex = index),
                          child: Container(
                            margin: const EdgeInsets.only(right: 12),
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: isSelected ? const Color(0xFF1A1A1A) : Colors.transparent, width: 1.5),
                            ),
                            child: Container(
                              width: 24, height: 24,
                              decoration: BoxDecoration(color: _colors[index], shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Size",
                            style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
                        Text("Size Guide",
                            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: const Color(0xFFFF6B6B))),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: List.generate(_sizes.length, (index) {
                        bool isSelected = _selectedSizeIndex == index;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedSizeIndex = index),
                          child: Container(
                            width: 44, height: 38,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xFF2C2C54) : Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: isSelected ? Colors.transparent : const Color(0xFFE8E8E8)),
                            ),
                            child: Center(
                              child: Text(_sizes[index],
                                  style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600,
                                      color: isSelected ? Colors.white : const Color(0xFF1A1A1A))),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 20),
                    const Divider(color: Color(0xFFF0F0F0), thickness: 1),
                    const SizedBox(height: 16),

                    Text("Description",
                        style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
                    const SizedBox(height: 8),
                    Text(product.description.isEmpty
                        ? "A timeless silhouette crafted from our signature mulberry silk blend. Designed for effortless transitions from day to evening with a soft drape and subtle sheen."
                        : product.description,
                        style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF555555), height: 1.6)),
                    const SizedBox(height: 24),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildInfoIcon(Icons.eco_outlined, "ECO-FABRIC"),
                        _buildInfoIcon(Icons.local_shipping_outlined, "FAST DELIVERY"),
                        _buildInfoIcon(Icons.verified_outlined, "AUTHENTIC"),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 30),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -5))],
              ),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE8E8E8)),
                    ),
                    child: Row(
                      children: [
                        _buildQtyButton("−", () {
                          if (_quantity > 1) setState(() => _quantity--);
                        }),
                        Container(
                          width: 40, height: 36,
                          alignment: Alignment.center,
                          child: Text("$_quantity",
                              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF1A1A1A))),
                        ),
                        _buildQtyButton("+", () => setState(() => _quantity++), isPrimary: true),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          context.read<CartProvider>().addItem(product);
                          context.read<CartProvider>().showAddedToCartSnackBar(context, product.name);
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF6B6B),
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 18),
                            const SizedBox(width: 8),
                            Text("Add to Cart",
                                style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircleButton({required IconData icon, VoidCallback? onTap, Color? color}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Icon(icon, size: 20, color: color ?? const Color(0xFF1A1A1A)),
      ),
    );
  }

  Widget _buildInfoIcon(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF2C2C54)),
        const SizedBox(height: 6),
        Text(label, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: const Color(0xFF888888))),
      ],
    );
  }

  Widget _buildQtyButton(String label, VoidCallback onTap, {bool isPrimary = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36, height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isPrimary ? const Color(0xFF2C2C54) : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(label,
            style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold,
                color: isPrimary ? Colors.white : const Color(0xFF1A1A1A))),
      ),
    );
  }
}
