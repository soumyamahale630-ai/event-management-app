import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/vendor.dart';
import '../providers/vendor_provider.dart';
import '../widgets/vendor_card.dart';
import 'vendor_form_screen.dart';

class VendorListScreen extends StatelessWidget {
  const VendorListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VendorProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vendors'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search vendors...',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: provider.setSearchQuery,
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              children: [
                _FilterChip(
                  label: 'All',
                  selected: provider.filterCategory == null,
                  onTap: () => provider.setFilterCategory(null),
                ),
                ...VendorCategory.values.map((c) => _FilterChip(
                      label: c.name[0].toUpperCase() + c.name.substring(1),
                      selected: provider.filterCategory == c,
                      onTap: () => provider.setFilterCategory(c),
                    )),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : provider.vendors.isEmpty
                    ? const Center(child: Text('No vendors yet. Tap + to add one.'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: provider.vendors.length,
                        itemBuilder: (context, i) {
                          final vendor = provider.vendors[i];
                          return VendorCard(
                            vendor: vendor,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => VendorFormScreen(vendor: vendor),
                              ),
                            ),
                            onDelete: () => _confirmDelete(context, provider, vendor),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const VendorFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _confirmDelete(BuildContext context, VendorProvider provider, Vendor vendor) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Vendor'),
        content: Text('Remove "${vendor.name}" from your vendor list?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              provider.deleteVendor(vendor.id);
              Navigator.pop(ctx);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}
