import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/budget_item.dart';
import '../models/vendor.dart';
import '../providers/budget_provider.dart';

class BudgetItemFormScreen extends StatefulWidget {
  final BudgetItem? item;
  const BudgetItemFormScreen({super.key, this.item});

  @override
  State<BudgetItemFormScreen> createState() => _BudgetItemFormScreenState();
}

class _BudgetItemFormScreenState extends State<BudgetItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _title;
  late TextEditingController _estimated;
  late TextEditingController _actual;
  late TextEditingController _notes;
  late String _category;
  late bool _paid;
  bool _saving = false;

  bool get _isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    final i = widget.item;
    _title = TextEditingController(text: i?.title ?? '');
    _estimated = TextEditingController(text: i != null ? i.estimatedCost.toString() : '');
    _actual = TextEditingController(text: i != null && i.actualCost > 0 ? i.actualCost.toString() : '');
    _notes = TextEditingController(text: i?.notes ?? '');
    _category = i?.category ?? VendorCategory.other.name;
    _paid = i?.paid ?? false;
  }

  @override
  void dispose() {
    _title.dispose();
    _estimated.dispose();
    _actual.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final provider = context.read<BudgetProvider>();
    final estimated = double.tryParse(_estimated.text.trim()) ?? 0;
    final actual = double.tryParse(_actual.text.trim()) ?? 0;

    try {
      if (_isEditing) {
        final updated = widget.item!.copyWith(
          title: _title.text.trim(),
          category: _category,
          estimatedCost: estimated,
          actualCost: actual,
          paid: _paid,
          notes: _notes.text.trim(),
        );
        await provider.updateItem(updated);
      } else {
        await provider.addItem(
          title: _title.text.trim(),
          category: _category,
          estimatedCost: estimated,
          actualCost: actual,
          paid: _paid,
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
      appBar: AppBar(title: Text(_isEditing ? 'Edit Budget Item' : 'Add Budget Item')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Item Title'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: VendorCategory.values
                  .map((c) => DropdownMenuItem(
                        value: c.name,
                        child: Text(c.name[0].toUpperCase() + c.name.substring(1)),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _category = v ?? VendorCategory.other.name),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _estimated,
                    decoration: const InputDecoration(labelText: 'Estimated Cost (\$)'),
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
                    controller: _actual,
                    decoration: const InputDecoration(labelText: 'Actual Cost (\$)'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Paid'),
              value: _paid,
              onChanged: (v) => setState(() => _paid = v),
            ),
            const SizedBox(height: 8),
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
                  : Text(_isEditing ? 'Save Changes' : 'Add Item'),
            ),
          ],
        ),
      ),
    );
  }
}
