import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_routes.dart';
import '../../core/widgets/bottom_nav_bar.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      bottomNavigationBar: const TrendNestBottomNavBar(currentIndex: 4),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const Icon(Icons.menu, color: Color(0xFF1A1A1A), size: 24),
        title: Text("TrendNest",
            style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Color(0xFF1A1A1A), size: 24),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.notifications),
          ),
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined, color: Color(0xFF1A1A1A), size: 24),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.cart),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildUserCard(user),
            const SizedBox(height: 12),
            _buildMenuCard(context),
            _buildLogoutCard(context),
            _buildAppVersion(),
          ],
        ),
      ),
    );
  }

  String _initials(String name) {
    if (name.isEmpty) return '?';
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }

  Widget _buildUserCard(UserModel? user) {
    final username = user?.username ?? "alexrivera";
    final email = user?.email ?? "alexrivera@trendnest.com";
    final initials = _initials(username);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 3))],
      ),
      child: Row(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: const Color(0xFF2C2C54),
                child: Text(initials,
                    style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              Positioned(
                bottom: 0, right: 0,
                child: GestureDetector(
                  onTap: () => _showEditProfilePicDialog(),
                  child: Container(
                    width: 20, height: 20,
                    decoration: const BoxDecoration(color: Color(0xFFFF6B6B), shape: BoxShape.circle),
                    child: const Icon(Icons.camera_alt, size: 10, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(username,
                    style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1A1A1A))),
                Text(email, style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF888888))),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEDD5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text("LUXE MEMBER",
                      style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: const Color(0xFFD4A017), letterSpacing: 0.5)),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _showEditProfileSheet(user),
            icon: const Icon(Icons.edit_outlined, size: 20, color: Color(0xFFFF6B6B)),
          ),
        ],
      ),
    );
  }

  void _showEditProfilePicDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profile Picture'),
        content: const Text('this option not available'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showEditProfileSheet(UserModel? user) {
    final nameController = TextEditingController(text: user?.username ?? "alexrivera");
    final emailController = TextEditingController(text: user?.email ?? "alexrivera@trendnest.com");
    final phoneController = TextEditingController(text: user?.phone ?? "+1 (888) 012-3456");
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40, height: 4,
                      decoration: BoxDecoration(color: const Color(0xFFE0E0E0), borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text("Edit Profile",
                      style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1A1A1A))),
                  const SizedBox(height: 4),
                  Text("Update your personal information",
                      style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF888888))),
                  const SizedBox(height: 24),

                  _buildFormField(controller: nameController, label: "Username", icon: Icons.person_outline,
                      validator: (v) => v == null || v.isEmpty ? "Username is required" : null),
                  const SizedBox(height: 16),
                  _buildFormField(controller: emailController, label: "Email Address", icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) => v == null || !v.contains('@') ? "Enter a valid email" : null),
                  const SizedBox(height: 16),
                  _buildFormField(controller: phoneController, label: "Phone Number", icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone),
                  const SizedBox(height: 28),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (formKey.currentState!.validate()) {
                          if (user != null) {
                            final updatedUser = user.copyWith(
                              username: nameController.text.trim(),
                              email: emailController.text.trim(),
                              phone: phoneController.text.trim(),
                            );
                            final userProvider = context.read<UserProvider>();
                            final success = await userProvider.updateUser(updatedUser, context: context);
                            if (success && context.mounted) {
                              Navigator.pop(context);
                            }
                          } else {
                            Navigator.pop(context);
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF6B6B),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text("Save Changes",
                          style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text("Cancel",
                          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: const Color(0xFF888888))),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF888888))),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF1A1A1A)),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 20, color: const Color(0xFF888888)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE8E8E8))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE8E8E8))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFFF6B6B), width: 1.5)),
            errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE74C3C))),
            focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE74C3C))),
            filled: true,
            fillColor: const Color(0xFFFAFAFA),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuCard(BuildContext context) {
    final List<Map<String, dynamic>> menuItems = [
      {"icon": Icons.person_outline, "label": "Personal Details", "route": AppRoutes.personalDetails},
      {"icon": Icons.shopping_bag_outlined, "label": "My Orders", "route": AppRoutes.orderHistory},
      {"icon": Icons.location_on_outlined, "label": "Saved Addresses", "route": AppRoutes.addresses},
      {"icon": Icons.credit_card_outlined, "label": "Payment Methods", "route": AppRoutes.paymentDetails},
      {"icon": Icons.favorite_border, "label": "Wishlist", "route": AppRoutes.wishlist},
      {"icon": Icons.feedback_outlined, "label": "Feedback", "route": AppRoutes.feedback},
      {"icon": Icons.notifications_outlined, "label": "Notifications", "route": AppRoutes.notifications},
      {"icon": Icons.help_outline, "label": "Help & Support", "route": AppRoutes.helpSupport},
      {"icon": Icons.settings_outlined, "label": "Settings", "route": AppRoutes.settings},
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        children: menuItems.asMap().entries.map((entry) {
          final int index = entry.key;
          final item = entry.value;
          final bool isLast = index == menuItems.length - 1;

          return Column(
            children: [
              ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                leading: Container(
                  width: 38, height: 38,
                  decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(10)),
                  child: Icon(item["icon"], size: 20, color: const Color(0xFF2C2C54)),
                ),
                title: Text(item["label"],
                    style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
                trailing: const Icon(Icons.chevron_right, color: Color(0xFFBBBBBB)),
                onTap: () {
                  if (item["route"] != null) {
                    Navigator.pushNamed(context, item["route"]);
                  }
                },
              ),
              if (!isLast) const Divider(height: 1, indent: 56, endIndent: 16, color: Color(0xFFF5F5F5)),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLogoutCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      clipBehavior: Clip.hardEdge,
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        leading: Container(
          width: 38, height: 38,
          decoration: BoxDecoration(color: const Color(0xFFFFEEEE), borderRadius: BorderRadius.circular(10)),
          child: const Icon(Icons.logout, size: 20, color: Color(0xFFE74C3C)),
        ),
        title: Text("Sign Out",
            style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFFE74C3C))),
        onTap: () async {
          await context.read<AuthProvider>().signOut();
          if (context.mounted) {
            Navigator.pushReplacementNamed(context, AppRoutes.login);
          }
        },
      ),
    );
  }

  Widget _buildAppVersion() {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            Text("TRENDNEST",
                style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFFDDDDDD), letterSpacing: 2)),
            const SizedBox(height: 4),
            Text("Version 2.4.1 (Build 320)", style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFFDDDDDD))),
            const SizedBox(height: 4),
            Text("Privacy Policy  •  Terms of Service", style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFFBBBBBB))),
          ],
        ),
    );
  }
}
