import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_routes.dart';
import '../../core/widgets/bottom_nav_bar.dart';
import '../../core/widgets/product_image.dart';
import '../../providers/cart_provider.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    final cartProvider = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      bottomNavigationBar: const TrendNestBottomNavBar(currentIndex: 2),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1A1A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("MY CART",
            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A), letterSpacing: 1)),
        actions: [
          if (!cartProvider.isEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Color(0xFF888888)),
              onPressed: () {
                cartProvider.clear();
              },
            ),
        ],
      ),
      body: cartProvider.isEmpty
          ? _buildEmptyState()
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    children: [
                      const SizedBox(height: 10),
                      ...cartProvider.items.map((item) => _buildCartItem(item, cartProvider)),
                      _buildOrderSummary(cartProvider),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
                _buildCheckoutButton(),
              ],
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.shopping_bag_outlined, size: 64, color: Color(0xFFE0E0E0)),
          const SizedBox(height: 16),
          Text("Your cart is empty",
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF888888))),
          const SizedBox(height: 8),
          Text("Add items you love to your cart",
              style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFFBBBBBB))),
        ],
      ),
    );
  }

  Widget _buildCartItem(CartItem item, CartProvider cartProvider) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.07), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: ProductImage(
              imagePath: item.product.image,
              width: 80, height: 90,
              fit: BoxFit.cover,
              fallbackColor: Color(item.product.color),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.product.name, maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
                  if (item.variant != null) ...[
                    const SizedBox(height: 4),
                    Text(item.variant!, style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF888888))),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(item.product.formattedPrice,
                          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFFFF6B6B))),
                      if (item.product.formattedOldPrice != null) ...[
                        const SizedBox(width: 8),
                        Text(item.product.formattedOldPrice!,
                            style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFFBBBBBB), decoration: TextDecoration.lineThrough)),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => cartProvider.decrementItem(item.product.id),
                        child: Container(
                          width: 32, height: 32,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE8E8E8)),
                          ),
                          alignment: Alignment.center,
                          child: Text("−",
                              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold,
                                  color: item.quantity == 1 ? const Color(0xFFBBBBBB) : const Color(0xFF1A1A1A))),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text("${item.quantity}",
                          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF1A1A1A))),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () => cartProvider.incrementItem(item.product.id),
                        child: Container(
                          width: 32, height: 32,
                          decoration: BoxDecoration(
                            color: const Color(0xFF2C2C54),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: const Text("+",
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18, color: Color(0xFFBBBBBB)),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => cartProvider.removeItem(item.product.id),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummary(CartProvider cartProvider) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Order Summary",
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
          const SizedBox(height: 14),
          _buildSummaryRow("Subtotal", "Rs. ${cartProvider.subtotal.toStringAsFixed(0)}"),
          _buildSummaryRow("Delivery", "Rs. ${CartProvider.delivery.toStringAsFixed(0)}"),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFFE8E8E8)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("TOTAL", style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
              Text("Rs. ${cartProvider.total.toStringAsFixed(0)}",
                  style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFF1A1A1A))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isDiscount = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF888888))),
          Text(value,
              style: GoogleFonts.inter(
                  fontSize: 14, fontWeight: FontWeight.w600,
                  color: isDiscount ? const Color(0xFF27AE60) : const Color(0xFF1A1A1A))),
        ],
      ),
    );
  }

  Widget _buildCheckoutButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -4))],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFF6B6B), Color(0xFFFF4757)]),
            borderRadius: BorderRadius.circular(27),
          ),
          child: ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.checkout),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: const StadiumBorder(),
            ),
            child: Text("PROCEED TO CHECKOUT >",
                style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white, letterSpacing: 1)),
          ),
        ),
      ),
    );
  }
}
