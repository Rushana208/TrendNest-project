import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_routes.dart';
import '../../core/widgets/product_image.dart';
import '../../models/address.dart';
import '../../models/order.dart';
import '../../providers/address_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  Address? _selectedAddress;
  bool _initialLoadDone = false;
  bool _redirected = false;

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    final uid = context.read<AuthProvider>().user?.id;
    if (uid != null) {
      await context.read<AddressProvider>().loadAddresses(uid);
      if (mounted) setState(() => _initialLoadDone = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final addressProvider = context.watch<AddressProvider>();
    final cartProvider = context.watch<CartProvider>();
    final user = context.watch<AuthProvider>().user;

    if (_selectedAddress == null && addressProvider.addresses.isNotEmpty) {
      _selectedAddress = addressProvider.defaultAddress ?? addressProvider.addresses.first;
    }

    if (_initialLoadDone && addressProvider.addresses.isEmpty && !_redirected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _redirected = true);
          Navigator.pushNamed(context, AppRoutes.addresses, arguments: true).then((_) {
            if (mounted) setState(() => _redirected = false);
          });
        }
      });
    }

    final cartItems = cartProvider.items;
    final subtotal = cartItems.fold<double>(0, (sum, item) => sum + item.product.price * item.quantity);
    final delivery = subtotal > 100 ? 0.0 : 15.0;
    final total = subtotal + delivery;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFFF6B6B)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Checkout",
            style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE8E8E8), height: 1),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProgressStepper(),
                const SizedBox(height: 24),

                _buildSectionHeader("Delivery Address",
                    onEdit: () async {
                      final result = await Navigator.pushNamed(context, AppRoutes.addresses, arguments: true);
                      if (result is Address) {
                        setState(() => _selectedAddress = result);
                      }
                    }),
                const SizedBox(height: 12),
                _selectedAddress != null
                    ? _buildAddressCard(_selectedAddress!)
                    : Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9F9F9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.location_off_outlined, color: Color(0xFF888888)),
                            const SizedBox(width: 12),
                            Text('No address selected',
                                style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF888888))),
                          ],
                        ),
                      ),

                const SizedBox(height: 24),

                _buildSectionHeader("Payment Method"),
                const SizedBox(height: 12),
                _buildCardPreview(user?.username ?? 'Card Holder'),

                const SizedBox(height: 24),

                _buildSectionHeader("Order Summary"),
                const SizedBox(height: 12),
                _buildOrderSummaryCard(cartItems, subtotal, delivery, total),
              ],
            ),
          ),
          _buildBottomBar(delivery, total),
        ],
      ),
    );
  }

  Widget _buildAddressCard(Address address) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFF6B6B).withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on_outlined, color: Color(0xFFFF6B6B), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(address.label.toUpperCase(),
                        style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: const Color(0xFFFF6B6B))),
                    if (address.isDefault) ...[
                      const SizedBox(width: 8),
                      Text('DEFAULT',
                          style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.bold, color: const Color(0xFF27AE60))),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(address.street,
                    style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
                Text('${address.city}, ${address.state} ${address.zip}',
                    style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF888888))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardPreview(String cardHolder) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A1A2E), Color(0xFF16213E), Color(0xFF0F3460), Color(0xFF533483)],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 28,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.credit_card, color: Colors.white54, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('CREDIT CARD',
                    style: GoogleFonts.inter(fontSize: 9, color: Colors.white54, letterSpacing: 1)),
                const SizedBox(height: 2),
                Text('• • • •  4242',
                    style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
                const SizedBox(height: 2),
                Text(cardHolder.toUpperCase(),
                    style: GoogleFonts.inter(fontSize: 11, color: Colors.white70)),
              ],
            ),
          ),
          const Icon(Icons.check_circle, color: Color(0xFF27AE60), size: 20),
        ],
      ),
    );
  }

  Widget _buildProgressStepper() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          _buildStep(1, "Address", isDone: true),
          _buildConnector(isDone: true),
          _buildStep(2, "Payment", isActive: true),
          _buildConnector(isDone: false),
          _buildStep(3, "Confirm", isPending: true),
        ],
      ),
    );
  }

  Widget _buildStep(int step, String label, {bool isDone = false, bool isActive = false, bool isPending = false}) {
    return Column(
      children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isPending ? Colors.white : const Color(0xFFFF6B6B),
            border: isPending ? Border.all(color: const Color(0xFFE8E8E8), width: 2) : null,
          ),
          child: Center(
            child: isDone
                ? const Icon(Icons.check, size: 18, color: Colors.white)
                : isActive
                    ? Container(width: 10, height: 10, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle))
                    : Text("$step",
                        style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF888888))),
          ),
        ),
        const SizedBox(height: 4),
        Text(label,
            style: GoogleFonts.inter(fontSize: 11,
                color: isPending ? const Color(0xFF888888) : const Color(0xFFFF6B6B),
                fontWeight: isPending ? FontWeight.normal : FontWeight.w600)),
      ],
    );
  }

  Widget _buildConnector({required bool isDone}) {
    return Expanded(
      child: Container(
        height: 3,
        margin: const EdgeInsets.only(bottom: 16, left: 4, right: 4),
        color: isDone ? const Color(0xFFFF6B6B) : const Color(0xFFE8E8E8),
      ),
    );
  }

  Widget _buildSectionHeader(String title, {VoidCallback? onEdit}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
        if (onEdit != null)
          TextButton(
            onPressed: onEdit,
            style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
            child: Text("Edit",
                style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFFFF6B6B))),
          ),
      ],
    );
  }

  Widget _buildOrderSummaryCard(List items, double subtotal, double delivery, double total) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          ...items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: ProductImage(imagePath: item.product.image, width: 40, height: 48, fit: BoxFit.cover),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(item.product.name,
                          style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF1A1A1A)),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    Text('x${item.quantity}',
                        style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF888888))),
                    const SizedBox(width: 8),
                    Text('Rs. ${(item.product.price * item.quantity).toStringAsFixed(0)}',
                        style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
                  ],
                ),
              )),
          const Divider(color: Color(0xFFE8E8E8)),
          _summaryRow("Subtotal", 'Rs. ${subtotal.toStringAsFixed(0)}'),
          _summaryRow("Shipping", delivery == 0 ? 'Free' : 'Rs. ${delivery.toStringAsFixed(0)}',
              valueColor: delivery == 0 ? const Color(0xFF27AE60) : null),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Total",
                  style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.bold, color: const Color(0xFF1A1A1A))),
                Text('Rs. ${total.toStringAsFixed(0)}',
                  style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFFFF6B6B))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF888888))),
          Text(value,
              style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600,
                  color: valueColor ?? const Color(0xFF1A1A1A))),
        ],
      ),
    );
  }

  Widget _buildBottomBar(double delivery, double total) {
    return Positioned(
      bottom: 0, left: 0, right: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -4))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Total Payable",
                    style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF888888))),
              Text('Rs. ${total.toStringAsFixed(0)}',
                    style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF1A1A1A))),
              ],
            ),
            SizedBox(
              width: 180, height: 52,
              child: ElevatedButton(
                onPressed: () async {
                  if (_selectedAddress == null) {
                    final result = await Navigator.pushNamed(context, AppRoutes.addAddress);
                    if (result is Address) {
                      setState(() => _selectedAddress = result);
                    }
                    return;
                  }
                  final cart = context.read<CartProvider>();
                  final orderProvider = context.read<OrderProvider>();
                  final order = Order(
                    id: '',
                    userId: context.read<AuthProvider>().user?.id ?? '',
                    items: cart.items.map((item) => item.toOrderItem()).map((data) => OrderItem(
                      productId: data['productId'],
                      name: data['name'],
                      image: data['image'],
                      price: (data['price'] as num).toDouble(),
                      quantity: data['quantity'],
                      variant: data['variant'],
                    )).toList(),
                    subtotal: cart.subtotal,
                    delivery: delivery,
                    discount: 0,
                    total: total,
                    status: 'Processing',
                    createdAt: DateTime.now(),
                    addressId: _selectedAddress?.id,
                  );
                  final savedId = await orderProvider.placeOrder(order);
                  if (savedId != null && context.mounted) {
                    final savedOrder = Order(
                      id: savedId,
                      userId: order.userId,
                      items: order.items,
                      subtotal: order.subtotal,
                      delivery: order.delivery,
                      discount: order.discount,
                      total: order.total,
                      status: order.status,
                      createdAt: order.createdAt,
                      addressId: order.addressId,
                    );
                    cart.clear();
                    Navigator.pushReplacementNamed(context, AppRoutes.orderConfirmed, arguments: savedOrder);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B6B),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text("Place Order",
                    style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
