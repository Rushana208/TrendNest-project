import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static const List<Map<String, dynamic>> _notifications = [
    {
      "icon": Icons.local_shipping_outlined,
      "title": "Order Shipped",
      "subtitle": "Your order #TN-2847 has been shipped and is on its way.",
      "time": "2 hours ago",
      "color": AppColors.primary,
    },
    {
      "icon": Icons.discount_outlined,
      "title": "Flash Sale Alert",
      "subtitle": "Up to 60% off on selected items. Sale ends in 6 hours!",
      "time": "5 hours ago",
      "color": AppColors.accent,
    },
    {
      "icon": Icons.check_circle_outlined,
      "title": "Order Confirmed",
      "subtitle": "Your order #TN-2839 has been confirmed. Estimated delivery: May 30.",
      "time": "1 day ago",
      "color": AppColors.success,
    },
    {
      "icon": Icons.star_outlined,
      "title": "Rate Your Purchase",
      "subtitle": "How was your recent purchase? Share your feedback and earn rewards.",
      "time": "2 days ago",
      "color": AppColors.starGold,
    },
    {
      "icon": Icons.replay_outlined,
      "title": "Item Back in Stock",
      "subtitle": "Silk Slip Midi Dress is back in stock. Grab yours before it sells out!",
      "time": "3 days ago",
      "color": AppColors.secondary,
    },
    {
      "icon": Icons.card_giftcard_outlined,
      "title": "Birthday Reward",
      "subtitle": "Happy Birthday! Enjoy a special 20% off on your next order.",
      "time": "1 week ago",
      "color": AppColors.accent,
    },
    {
      "icon": Icons.info_outlined,
      "title": "App Update Available",
      "subtitle": "Version 2.5.0 is here with new features and bug fixes.",
      "time": "2 weeks ago",
      "color": AppColors.textSecondary,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text("Notifications",
            style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
        actions: [
          TextButton(
            onPressed: () {},
            child: Text("Mark All Read",
                style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.accent)),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _notifications.length,
        separatorBuilder: (_, _) => const Divider(height: 1, indent: 72, color: Color(0xFFF0F0F0)),
        itemBuilder: (context, index) {
          final n = _notifications[index];
          return _buildNotificationItem(n);
        },
      ),
    );
  }

  Widget _buildNotificationItem(Map<String, dynamic> n) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: (n["color"] as Color).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(n["icon"], size: 20, color: n["color"]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(n["title"],
                        style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
                    Text(n["time"],
                        style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFFBBBBBB))),
                  ],
                ),
                const SizedBox(height: 4),
                Text(n["subtitle"],
                    style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF888888))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
