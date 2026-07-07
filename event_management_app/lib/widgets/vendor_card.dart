import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/vendor.dart';

class VendorCard extends StatelessWidget {
  final Vendor vendor;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const VendorCard({
    super.key,
    required this.vendor,
    required this.onTap,
    required this.onDelete,
  });

  IconData _categoryIcon(VendorCategory c) {
    switch (c) {
      case VendorCategory.catering:
        return Icons.restaurant;
      case VendorCategory.photography:
        return Icons.camera_alt;
      case VendorCategory.decoration:
        return Icons.local_florist;
      case VendorCategory.venue:
        return Icons.location_city;
      case VendorCategory.music:
        return Icons.music_note;
      case VendorCategory.makeup:
        return Icons.brush;
      case VendorCategory.transport:
        return Icons.directions_car;
      case VendorCategory.other:
        return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: '\$');
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(child: Icon(_categoryIcon(vendor.category))),
        title: Text(vendor.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          '${vendor.category.name[0].toUpperCase()}${vendor.category.name.substring(1)}'
          ' • ${vendor.contactPerson}\n${currency.format(vendor.price)}',
        ),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (vendor.rating > 0) ...[
              const Icon(Icons.star, size: 16, color: Colors.amber),
              const SizedBox(width: 2),
              Text(vendor.rating.toStringAsFixed(1)),
            ],
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
