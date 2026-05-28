import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const List<Map<String, String>> _faqs = [
    {"q": "How do I track my order?", "a": "Go to My Orders in your profile to view real-time tracking for all your orders."},
    {"q": "What is your return policy?", "a": "We offer a 30-day return policy on all unworn items with original tags. Initiate a return from your order details page."},
    {"q": "How long does shipping take?", "a": "Standard shipping takes 5–7 business days. Express shipping takes 2–3 business days."},
    {"q": "Can I change my delivery address?", "a": "Yes, you can update your shipping address before the order is shipped. Go to the order details to make changes."},
    {"q": "How do I contact customer support?", "a": "You can reach us via email at support@trendnest.com or call us at +1 (800) 123-4567."},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text("Help & Support",
            style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("How can we help you?",
                    style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 12),
                Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search, size: 20, color: Colors.white60),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: "Search FAQs...",
                            hintStyle: GoogleFonts.inter(fontSize: 14, color: Colors.white60),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text("Frequently Asked Questions",
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
          const SizedBox(height: 8),
          ..._faqs.map((faq) => _buildFaqTile(faq["q"]!, faq["a"]!)),
          const SizedBox(height: 24),
          Text("Still need help?",
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
          const SizedBox(height: 12),
          _buildContactRow(Icons.email_outlined, "support@trendnest.com"),
          const SizedBox(height: 8),
          _buildContactRow(Icons.phone_outlined, "+1 (800) 123-4567"),
          const SizedBox(height: 8),
          _buildContactRow(Icons.chat_outlined, "Live Chat (Available 24/7)"),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildFaqTile(String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        title: Text(question,
            style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: const Color(0xFF1A1A1A))),
        children: [
          Text(answer,
              style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF888888))),
        ],
      ),
    );
  }

  Widget _buildContactRow(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: AppColors.accent),
          const SizedBox(width: 12),
          Text(text,
              style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF1A1A1A))),
        ],
      ),
    );
  }
}
