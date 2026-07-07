import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/vendor.dart';
import '../providers/vendor_provider.dart';

/// Pass an existing [vendor] to edit it, or leave null to create a new one.
class VendorFormScreen extends StatefulWidget {
  final Vendor? vendor;
  const VendorFormScreen({super.key, this.vendor});

  @override
  State<VendorFormScreen> createState() => _VendorFormScreenState();
}

class _VendorFormScreenState extends State<VendorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _name;
  late TextEditingController _contact;
  late TextEditingController _phone;
  late TextEditingController _email;
  late TextEditingController _address;
  late TextEditingController _price;
  late TextEditingController _rating;
  late TextEditingController _notes;
  VendorCategory _category = VendorCategory.other;
  bool _saving = false;

  bool get _isEditing => widget.vendor != null;

  @override
  void initState() {
    super.initState();
    final v = widget.vendor;
    _name = TextEditingController(text: v?.name ?? '');
    _contact = TextEditingController(text: v?.contactPerson ?? '');
    _phone = TextEditingController(text: v?.phone ?? '');
    _email = TextEditingController(text: v?.email ?? '');
    _address = TextEditingController(text: v?.address ?? '');
    _price = TextEditingController(text: v != null ? v.price.toString() : '');
    _rating = TextEditingController(text: v != null ? v.rating.toString() : '');
    _notes = TextEditingController(text: v?.notes ?? '');
    _category = v?.category ?? VendorCategory.other;
  }

  @override
  void dispose() {
    for (final c in [_name, _contact, _phone, _email, _address, _price, _rating, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final provider = context.read<VendorProvider>();
    final price = double.tryParse(_price.text.trim()) ?? 0;
    final rating = double.tryParse(_rating.text.trim()) ?? 0;

    try {
      if (_isEditing) {
        final updated = widget.vendor!.copyWith(
          name: _name.text.trim(),
          category: _category,
          contactPerson: _contact.text.trim(),
          phone: _phone.text.trim(),
          email: _email.text.trim(),
          address: _address.text.trim(),
          price: price,
          rating: rating,
          notes: _notes.text.trim(),
        );
        await provider.updateVendor(updated);
      } else {
        await provider.addVendor(
          name: _name.text.trim(),
          category: _category,
          contactPerson: _contact.text.trim(),
          phone: _phone.text.trim(),
          email: _email.text.trim(),
          address: _address.text.trim(),
          price: price,
          rating: rating,
          notes: _notes.text.trim(),
        );
      }
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Vendor' : 'Add Vendor')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Vendor / Business Name'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<VendorCategory>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: VendorCategory.values
                  .map((c) => DropdownMenuItem(
                        value: c,
                        child: Text(c.name[0].toUpperCase() + c.name.substring(1)),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _category = v ?? VendorCategory.other),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _contact,
              decoration: const InputDecoration(labelText: 'Contact Person'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              decoration: const InputDecoration(labelText: 'Phone'),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _address,
              decoration: const InputDecoration(labelText: 'Address'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _price,
                    decoration: const InputDecoration(labelText: 'Quoted Price (\$)'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Required';
                      if (double.tryParse(v.trim()) == null) return 'Enter a number';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _rating,
                    decoration: const InputDecoration(labelText: 'Rating (0-5)'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              decoration: const InputDecoration(labelText: 'Notes'),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(_isEditing ? 'Save Changes' : 'Add Vendor'),
            ),
          ],
        ),
      ),
    );
  }
}
