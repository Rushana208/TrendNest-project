import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/address.dart';
import '../../providers/address_provider.dart';
import '../../providers/auth_provider.dart';

class AddAddressScreen extends StatefulWidget {
  const AddAddressScreen({super.key});

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  final _labelController = TextEditingController();
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _zipController = TextEditingController();
  bool _isDefault = false;
  bool _isSaving = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final existing = ModalRoute.of(context)?.settings.arguments as Address?;
      if (existing != null) {
        _labelController.text = existing.label;
        _streetController.text = existing.street;
        _cityController.text = existing.city;
        _stateController.text = existing.state;
        _zipController.text = existing.zip;
        _isDefault = existing.isDefault;
      }
    }
  }

  @override
  void dispose() {
    _labelController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final uid = context.read<AuthProvider>().user?.id;
    if (uid == null) return;

    final provider = context.read<AddressProvider>();
    final address = Address(
      id: '', userId: uid,
      label: _labelController.text.trim(),
      street: _streetController.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      zip: _zipController.text.trim(),
      isDefault: _isDefault,
    );

    final existing = ModalRoute.of(context)?.settings.arguments as Address?;
    if (existing != null) {
      await provider.updateAddress(address.copyWith(id: existing.id));
    } else {
      await provider.addAddress(address);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1A1A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          ModalRoute.of(context)?.settings.arguments != null ? 'Edit Address' : 'Add Address',
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildField('Label', _labelController, 'Home / Work / Other', Icons.label_outline,
                  validator: (v) => v == null || v.trim().isEmpty ? 'Enter a label' : null),
              const SizedBox(height: 14),
              _buildField('Street Address', _streetController, '123 Main St', Icons.home_outlined,
                  validator: (v) => v == null || v.trim().isEmpty ? 'Enter street address' : null),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: _buildField('City', _cityController, 'New York', Icons.location_city,
                      validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildField('State', _stateController, 'NY', Icons.map,
                      validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null)),
                ],
              ),
              const SizedBox(height: 14),
              _buildField('ZIP Code', _zipController, '10001', Icons.pin,
                  keyboardType: TextInputType.number, validator: (v) => v == null || v.trim().isEmpty ? 'Enter ZIP' : null),
              const SizedBox(height: 16),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Set as default address',
                    style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: const Color(0xFF1A1A1A))),
                value: _isDefault,
                activeColor: const Color(0xFFFF6B6B),
                onChanged: (v) => setState(() => _isDefault = v ?? false),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6B6B),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _isSaving
                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text('Save Address',
                          style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, String hint, IconData icon,
      {TextInputType? keyboardType, String? Function(String?)? validator}) {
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
            hintText: hint,
            hintStyle: GoogleFonts.inter(fontSize: 14, color: const Color(0xFFBBBBBB)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE8E8E8))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE8E8E8))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFFF6B6B), width: 1.5)),
          ),
          textCapitalization: TextCapitalization.words,
        ),
      ],
    );
  }
}
