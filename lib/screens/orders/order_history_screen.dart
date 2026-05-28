import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_routes.dart';
import '../../core/widgets/bottom_nav_bar.dart';
import '../../models/order.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().user?.id;
      if (uid != null) {
        context.read<OrderProvider>().listenToOrders(uid);
      }
    });
  }

  Future<void> _refreshOrders() async {
    final uid = context.read<AuthProvider>().user?.id;
    if (uid != null) {
      await context.read<OrderProvider>().loadOrders(uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final orders = orderProvider.orders;
    final error = orderProvider.error;

    final allOrders = orders;
    final processingOrders = orders.where((o) => o.status == 'pending' || o.status == 'processing').toList();
    final deliveredOrders = orders.where((o) => o.status == 'delivered' || o.status == 'DELIVERED').toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFF9F9F9),
        bottomNavigationBar: const TrendNestBottomNavBar(currentIndex: 4),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1A1A)),
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.profile,
              (route) => false,
            ),
          ),
          title: Text("My Orders",
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
          bottom: TabBar(
            tabs: const [
              Tab(text: "All"),
              Tab(text: "Processing"),
              Tab(text: "Delivered"),
            ],
            labelColor: const Color(0xFFFF6B6B),
            unselectedLabelColor: const Color(0xFF888888),
            labelStyle: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
            unselectedLabelStyle: GoogleFonts.poppins(fontSize: 13),
            indicatorColor: const Color(0xFFFF6B6B),
            indicatorWeight: 2.5,
            indicator: const UnderlineTabIndicator(
              borderSide: BorderSide(color: Color(0xFFFF6B6B), width: 2.5),
            ),
          ),
        ),
        body: error != null
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: Color(0xFF888888)),
                    const SizedBox(height: 12),
                    Text(error.message,
                        style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF888888)),
                        textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    TextButton.icon(
                      onPressed: _refreshOrders,
                      icon: const Icon(Icons.refresh, color: Color(0xFFFF6B6B)),
                      label: Text("Try Again",
                          style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFFFF6B6B))),
                    ),
                  ],
                ),
              )
            : orderProvider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _refreshOrders,
                child: TabBarView(
                children: [
                  _buildOrderList(context, allOrders),
                  _buildOrderList(context, processingOrders),
                  _buildOrderList(context, deliveredOrders),
                ],
              ),
            ),
      ),
    );
  }

  Widget _buildOrderList(BuildContext context, List<Order> orders) {
    if (orders.isEmpty) {
      return Center(
        child: Text("No orders here",
            style: GoogleFonts.poppins(fontSize: 15, color: const Color(0xFF888888))),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 10),
      itemCount: orders.length,
      itemBuilder: (_, i) => _buildOrderCard(context, orders[i]),
    );
  }

  Widget _buildOrderCard(BuildContext context, Order order) {
    final status = order.status.toUpperCase();
    final statusColor = switch (status) {
      'DELIVERED' => const Color(0xFF27AE60),
      'CANCELLED' => const Color(0xFFE74C3C),
      'IN TRANSIT' => const Color(0xFFFF8C00),
      _ => const Color(0xFFF39C12),
    };

    final isCancelled = status == 'CANCELLED';
    final isDelivered = status == 'DELIVERED';

    final dateStr =
        '${order.createdAt.month}/${order.createdAt.day}/${order.createdAt.year}';

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppRoutes.orderDetails, arguments: order),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 3))],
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
                    Text("ORDER ID",
                        style: GoogleFonts.inter(fontSize: 10, color: const Color(0xFF888888), letterSpacing: 0.5)),
                    Text('#${order.id.toUpperCase().substring(0, order.id.length > 8 ? 8 : order.id.length)}',
                        style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(status,
                      style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: statusColor)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text('${isDelivered ? "Delivered" : "Placed"} on $dateStr',
                style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF888888))),
            const SizedBox(height: 12),

            Row(
              children: [
                ...order.items.take(2).map((item) => Padding(
                      padding: const EdgeInsets.only(right: 6),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: item.image.startsWith('http')
                              ? Image.network(item.image, width: 44, height: 50, fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(width: 44, height: 50, color: const Color(0xFFE0E0E0)))
                              : Image.asset(item.image, width: 44, height: 50, fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(width: 44, height: 50, color: const Color(0xFFE0E0E0))),
                      ),
                    )),
                if (order.items.length > 2)
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F0F5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text('+${order.items.length - 2}',
                          style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF888888))),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(color: Color(0xFFF0F0F0), height: 1),
            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Total Amount",
                        style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF888888))),
                    Text('Rs. ${order.total.toStringAsFixed(0)}',
                        style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFFFF6B6B))),
                  ],
                ),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, AppRoutes.orderDetails, arguments: order),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFF888888)),
                        ),
                        child: Text('Details',
                            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF888888))),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (!isCancelled && !isDelivered)
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(context, AppRoutes.trackOrder),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2C2C54),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text('Track Order',
                              style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
