import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/quotation.dart';
import '../models/vendor.dart';
import '../providers/quotation_provider.dart';
import '../providers/vendor_provider.dart';
import 'quotation_preview_screen.dart';

class QuotationFormScreen extends StatefulWidget {
  const QuotationFormScreen({super.key});

  @override
  State<QuotationFormScreen> createState() => _QuotationFormScreenState();
}

class _LineItemDraft {
  final titleCtrl = TextEditingController();
  String category = VendorCategory.other.name;
  final qtyCtrl = TextEditingController(text: '1');
  final priceCtrl = TextEditingController();

  void dispose() {
    titleCtrl.dispose();
    qtyCtrl.dispose();
    priceCtrl.dispose();
  }
}

class _QuotationFormScreenState extends State<QuotationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _clientName = TextEditingController();
  final _clientContact = TextEditingController();
  final _eventType = TextEditingController();
  final _taxCtrl = TextEditingController(text: '0');
  final _discountCtrl = TextEditingController(text: '0');
  final _notes = TextEditingController();
  DateTime _eventDate = DateTime.now().add(const Duration(days: 30));

  final List<_LineItemDraft> _items = [_LineItemDraft()];
  bool _saving = false;

  @override
  void dispose() {
    _clientName.dispose();
    _clientContact.dispose();
    _eventType.dispose();
    _taxCtrl.dispose();
    _discountCtrl.dispose();
    _notes.dispose();
    for (final i in _items) {
      i.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _eventDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );
    if (picked != null) setState(() => _eventDate = picked);
  }

  void _addBlankItem() => setState(() => _items.add(_LineItemDraft()));

  void _removeItem(int index) {
    setState(() {
      _items[index].dispose();
      _items.removeAt(index);
    });
  }

  Future<void> _quickAddFromVendors() async {
    final vendors = context.read<VendorProvider>().vendors;
    if (vendors.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No saved vendors yet — add some in the Vendors tab.')),
      );
      return;
    }
    final selected = await showModalBottomSheet<Vendor>(
      context: context,
      builder: (ctx) => ListView(
        children: vendors
            .map((v) => ListTile(
                  title: Text(v.name),
                  subtitle: Text(v.category.name),
                  trailing: Text(NumberFormat.currency(symbol: '\$').format(v.price)),
                  onTap: () => Navigator.pop(ctx, v),
                ))
            .toList(),
      ),
    );
    if (selected != null) {
      setState(() {
        final draft = _LineItemDraft();
        draft.titleCtrl.text = selected.name;
        draft.category = selected.category.name;
        draft.priceCtrl.text = selected.price.toString();
        // Replace a single blank first row instead of piling up empties.
        if (_items.length == 1 && _items.first.titleCtrl.text.isEmpty) {
          _items.first.dispose();
          _items[0] = draft;
        } else {
          _items.add(draft);
        }
      });
    }
  }

  Future<void> _generate() async {
    if (!_formKey.currentState!.validate()) return;
    final lineItems = <QuotationLineItem>[];
    for (final d in _items) {
      if (d.titleCtrl.text.trim().isEmpty) continue;
      lineItems.add(QuotationLineItem(
        title: d.titleCtrl.text.trim(),
        category: d.category,
        quantity: double.tryParse(d.qtyCtrl.text.trim()) ?? 1,
        unitPrice: double.tryParse(d.priceCtrl.text.trim()) ?? 0,
      ));
    }
    if (lineItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one line item.')),
      );
      return;
    }

    setState(() => _saving = true);
    final quotation = Quotation(
      id: const Uuid().v4(),
      clientName: _clientName.text.trim(),
      clientContact: _clientContact.text.trim(),
      eventType: _eventType.text.trim(),
      eventDate: _eventDate,
      items: lineItems,
      taxPercent: double.tryParse(_taxCtrl.text.trim()) ?? 0,
      discountPercent: double.tryParse(_discountCtrl.text.trim()) ?? 0,
      notes: _notes.text.trim(),
      createdAt: DateTime.now(),
    );

    try {
      await context.read<QuotationProvider>().saveQuotation(quotation);
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => QuotationPreviewScreen(quotation: quotation)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat.yMMMd();
    return Scaffold(
      appBar: AppBar(title: const Text('New Quotation')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Client & Event', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            TextFormField(
              controller: _clientName,
              decoration: const InputDecoration(labelText: 'Client Name'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _clientContact,
              decoration: const InputDecoration(labelText: 'Client Phone / Email'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _eventType,
              decoration: const InputDecoration(labelText: 'Event Type (e.g. Wedding)'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Event Date'),
              subtitle: Text(dateFmt.format(_eventDate)),
              trailing: const Icon(Icons.calendar_month),
              onTap: _pickDate,
            ),
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Line Items', style: Theme.of(context).textTheme.titleMedium),
                TextButton.icon(
                  onPressed: _quickAddFromVendors,
                  icon: const Icon(Icons.storefront, size: 18),
                  label: const Text('From Vendors'),
                ),
              ],
            ),
            ..._items.asMap().entries.map((entry) => _ItemRow(
                  draft: entry.value,
                  onRemove: _items.length > 1 ? () => _removeItem(entry.key) : null,
                )),
            TextButton.icon(
              onPressed: _addBlankItem,
              icon: const Icon(Icons.add),
              label: const Text('Add Line Item'),
            ),
            const Divider(height: 32),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _discountCtrl,
                    decoration: const InputDecoration(labelText: 'Discount (%)'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _taxCtrl,
                    decoration: const InputDecoration(labelText: 'Tax (%)'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              decoration: const InputDecoration(labelText: 'Notes (terms, payment schedule, etc.)'),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _generate,
              icon: _saving
                  ? const SizedBox(
                      height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.picture_as_pdf),
              label: Text(_saving ? 'Generating...' : 'Generate PDF Quotation'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  final _LineItemDraft draft;
  final VoidCallback? onRemove;

  const _ItemRow({required this.draft, this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: draft.titleCtrl,
                      decoration: const InputDecoration(labelText: 'Item', isDense: true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      initialValue: draft.category,
                      decoration: const InputDecoration(labelText: 'Category', isDense: true),
                      items: VendorCategory.values
                          .map((c) => DropdownMenuItem(value: c.name, child: Text(c.name)))
                          .toList(),
                      onChanged: (v) => draft.category = v ?? VendorCategory.other.name,
                    ),
                  ),
                  if (onRemove != null)
                    IconButton(icon: const Icon(Icons.close), onPressed: onRemove),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: draft.qtyCtrl,
                      decoration: const InputDecoration(labelText: 'Qty', isDense: true),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: draft.priceCtrl,
                      decoration: const InputDecoration(labelText: 'Unit Price (\$)', isDense: true),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
