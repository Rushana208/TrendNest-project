import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_routes.dart';
import '../../models/address.dart';
import '../../providers/address_provider.dart';
import '../../providers/auth_provider.dart';

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  bool get _selectMode => ModalRoute.of(context)?.settings.arguments == true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().user?.id;
      if (uid != null) {
        context.read<AddressProvider>().loadAddresses(uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final addressProvider = context.watch<AddressProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1A1A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _selectMode ? 'Select Address' : 'Saved Addresses',
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A)),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFFF6B6B),
        onPressed: () => Navigator.pushNamed(context, AppRoutes.addAddress),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: addressProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : addressProvider.addresses.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                  itemCount: addressProvider.addresses.length,
                  itemBuilder: (_, i) => _buildAddressCard(addressProvider.addresses[i], addressProvider),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.location_off_outlined, size: 64, color: Color(0xFFE0E0E0)),
          const SizedBox(height: 16),
          Text('No saved addresses',
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF888888))),
          const SizedBox(height: 8),
          Text('Add an address for shipping',
              style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFFBBBBBB))),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.addAddress),
            icon: const Icon(Icons.add),
            label: const Text('Add Address'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B6B),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressCard(Address address, AddressProvider provider) {
    final isSelected = _selectMode && address.isDefault;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: isSelected ? Border.all(color: const Color(0xFFFF6B6B), width: 2) : null,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B6B).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(address.label.toUpperCase(),
                    style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: const Color(0xFFFF6B6B))),
              ),
              const Spacer(),
              if (_selectMode)
                Radio<String>(
                  value: address.id,
                  groupValue: provider.defaultAddress?.id ?? '',
                  activeColor: const Color(0xFFFF6B6B),
                  onChanged: (_) => _setDefault(address, provider),
                )
              else ...[
                GestureDetector(
                  onTap: () => _confirmDelete(address, provider),
                  child: const Icon(Icons.delete_outline, size: 20, color: Color(0xFFE74C3C)),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, AppRoutes.addAddress, arguments: address),
                  child: const Icon(Icons.edit_outlined, size: 20, color: Color(0xFF888888)),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(address.street,
              style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A))),
          const SizedBox(height: 2),
          Text('${address.city}, ${address.state} ${address.zip}',
              style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF888888))),
          if (address.country != 'US')
            Text(address.country, style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF888888))),
          if (address.isDefault) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF27AE60).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text('DEFAULT',
                  style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.bold, color: const Color(0xFF27AE60))),
            ),
          ],
          if (!_selectMode) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                if (!address.isDefault)
                  GestureDetector(
                    onTap: () => _setDefault(address, provider),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE8E8E8)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('Set as Default',
                          style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF888888))),
                    ),
                  ),
              ],
            ),
          ],
          if (_selectMode)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, address),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6B6B),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text('Deliver to this address',
                      style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _setDefault(Address address, AddressProvider provider) async {
    final uid = context.read<AuthProvider>().user?.id;
    if (uid == null) return;
    final updated = address.copyWith(isDefault: true, userId: uid);
    await provider.updateAddress(updated);
  }

  void _confirmDelete(Address address, AddressProvider provider) {
    final uid = context.read<AuthProvider>().user?.id;
    if (uid == null) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Address'),
        content: const Text('Are you sure you want to delete this address?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              provider.deleteAddress(address.id, uid);
              Navigator.pop(ctx);
            },
            child: const Text('Delete', style: TextStyle(color: Color(0xFFE74C3C))),
          ),
        ],
      ),
    );
  }
}
