import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/quotation.dart';
import '../providers/quotation_provider.dart';
import 'quotation_form_screen.dart';
import 'quotation_preview_screen.dart';

class QuotationListScreen extends StatelessWidget {
  const QuotationListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QuotationProvider>();
    final currency = NumberFormat.currency(symbol: '\$');
    final dateFmt = DateFormat.yMMMd();

    return Scaffold(
      appBar: AppBar(title: const Text('Quotations')),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.quotations.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No quotations yet.\nTap + to build one and generate a PDF.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: provider.quotations.length,
                  itemBuilder: (context, i) {
                    final q = provider.quotations[i];
                    return _QuotationTile(
                      quotation: q,
                      currency: currency,
                      dateFmt: dateFmt,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => QuotationPreviewScreen(quotation: q)),
                      ),
                      onDelete: () => provider.deleteQuotation(q.id),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const QuotationFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('New Quote'),
      ),
    );
  }
}

class _QuotationTile extends StatelessWidget {
  final Quotation quotation;
  final NumberFormat currency;
  final DateFormat dateFmt;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _QuotationTile({
    required this.quotation,
    required this.currency,
    required this.dateFmt,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: const CircleAvatar(child: Icon(Icons.receipt_long)),
        title: Text(quotation.clientName),
        subtitle: Text(
          '${quotation.eventType} • ${dateFmt.format(quotation.eventDate)}\n'
          '${quotation.items.length} item(s) • ${currency.format(quotation.total)}',
        ),
        isThreeLine: true,
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: () => _confirmDelete(context),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Quotation'),
        content: Text('Remove the quotation for "${quotation.clientName}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              onDelete();
              Navigator.pop(ctx);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
