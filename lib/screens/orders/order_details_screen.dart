import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_routes.dart';
import '../../models/order.dart';

class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final order = ModalRoute.of(context)?.settings.arguments as Order?;

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order Not Found')),
        body: const Center(child: Text('Order not found')),
      );
    }

    final statusColor = switch (order.status.toUpperCase()) {
      'DELIVERED' => const Color(0xFF27AE60),
      'CANCELLED' => const Color(0xFFE74C3C),
      'IN TRANSIT' => const Color(0xFFFF8C00),
      _ => const Color(0xFFF39C12),
    };

    final dateStr =
        '${order.createdAt.year}-${order.createdAt.month.toString().padLeft(2, '0')}-${order.createdAt.day.toString().padLeft(2, '0')} '
        '${order.createdAt.hour.toString().padLeft(2, '0')}:${order.createdAt.minute.toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1A1A)),
          onPressed: () => Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.orderHistory,
            (route) => route.settings.name == AppRoutes.home,
          ),
        ),
        title: Text(
          'Order Details',
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A)),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 2))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ORDER ID',
                            style: GoogleFonts.inter(fontSize: 10, color: const Color(0xFF888888), letterSpacing: 0.5)),
                        const SizedBox(height: 2),
                        Text('#${order.id.toUpperCase()}',
                            style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(order.status.toUpperCase(),
                          style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: statusColor)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 14, color: Color(0xFFFF6B6B)),
                    const SizedBox(width: 6),
                    Text(dateStr,
                        style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF888888))),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Text('Items',
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
          const SizedBox(height: 8),
          ...order.items.map((item) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 6, offset: const Offset(0, 1))],
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: item.image.startsWith('http')
                          ? Image.network(item.image, width: 56, height: 64, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(width: 56, height: 64, color: const Color(0xFFE0E0E0)))
                          : Image.asset(item.image, width: 56, height: 64, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(width: 56, height: 64, color: const Color(0xFFE0E0E0))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.name,
                              style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
                          if (item.variant != null)
                            Text('Variant: ${item.variant}',
                                style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF888888))),
                          const SizedBox(height: 4),
                          Text('Qty: ${item.quantity}',
                              style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF888888))),
                        ],
                      ),
                    ),
                    Text('Rs. ${item.total.toStringAsFixed(0)}',
                        style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF1A1A1A))),
                  ],
                ),
              )),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 2))],
            ),
            child: Column(
              children: [
                _summaryRow('Subtotal', 'Rs. ${order.subtotal.toStringAsFixed(0)}'),
                const SizedBox(height: 6),
                _summaryRow('Delivery', order.delivery == 0 ? 'Free' : 'Rs. ${order.delivery.toStringAsFixed(0)}',
                    valueColor: order.delivery == 0 ? const Color(0xFF27AE60) : null),
                if (order.discount > 0) ...[
                  const SizedBox(height: 6),
                  _summaryRow('Discount', '-Rs. ${order.discount.toStringAsFixed(0)}',
                      valueColor: const Color(0xFF27AE60)),
                ],
                const SizedBox(height: 8),
                const Divider(color: Color(0xFFE8E8E8)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total',
                        style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.bold, color: const Color(0xFF1A1A1A))),
                    Text('Rs. ${order.total.toStringAsFixed(0)}',
                        style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFFFF6B6B))),
                  ],
                ),
              ],
            ),
          ),

          if (order.addressId != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 2))],
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 20, color: Color(0xFFFF6B6B)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Shipping Address',
                            style: GoogleFonts.inter(fontSize: 10, color: const Color(0xFF888888), letterSpacing: 0.5)),
                        const SizedBox(height: 2),
                        Text('Address ID: ${order.addressId}',
                            style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF1A1A1A))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF888888))),
        Text(value,
            style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600,
                color: valueColor ?? const Color(0xFF1A1A1A))),
      ],
    );
  }
}
