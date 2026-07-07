import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/budget_item.dart';
import '../providers/budget_provider.dart';
import 'budget_item_form_screen.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BudgetProvider>();
    final currency = NumberFormat.currency(symbol: '\$');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Budget'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_note),
            tooltip: 'Set budget cap',
            onPressed: () => _showSetCapDialog(context, provider),
          ),
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SummaryCard(provider: provider, currency: currency),
                const SizedBox(height: 16),
                if (provider.byCategory.isNotEmpty) ...[
                  Text('By Category', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  ...provider.byCategory.entries.map(
                    (e) => _CategoryRow(
                      category: e.key,
                      amount: e.value,
                      total: provider.totalCommitted,
                      currency: currency,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Text('Line Items', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                if (provider.items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: Text('No budget items yet. Tap + to add one.')),
                  )
                else
                  ...provider.items.map((item) => _BudgetItemTile(
                        item: item,
                        currency: currency,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => BudgetItemFormScreen(item: item)),
                        ),
                        onDelete: () => provider.deleteItem(item.id),
                      )),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const BudgetItemFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showSetCapDialog(BuildContext context, BudgetProvider provider) {
    final controller = TextEditingController(
      text: provider.budgetCap > 0 ? provider.budgetCap.toStringAsFixed(0) : '',
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Total Budget'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Budget Cap (\$)'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final value = double.tryParse(controller.text.trim()) ?? 0;
              provider.setBudgetCap(value);
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final BudgetProvider provider;
  final NumberFormat currency;
  const _SummaryCard({required this.provider, required this.currency});

  @override
  Widget build(BuildContext context) {
    final hasCap = provider.budgetCap > 0;
    final pct = provider.percentUsed.clamp(0.0, 1.0);
    final overBudget = provider.isOverBudget;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Budget',
                    style: Theme.of(context).textTheme.labelLarge),
                Text(
                  hasCap ? currency.format(provider.budgetCap) : 'Not set',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (hasCap) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: pct,
                  minHeight: 10,
                  backgroundColor: Colors.grey.shade300,
                  color: overBudget ? Colors.red : Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _stat('Committed', currency.format(provider.totalCommitted), context),
                _stat('Paid', currency.format(provider.totalPaid), context),
                _stat(
                  overBudget ? 'Over by' : 'Remaining',
                  currency.format(overBudget
                      ? (provider.totalCommitted - provider.budgetCap)
                      : provider.remaining),
                  context,
                  color: overBudget ? Colors.red : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value, BuildContext context, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(value,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(color: color, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  final String category;
  final double amount;
  final double total;
  final NumberFormat currency;

  const _CategoryRow({
    required this.category,
    required this.amount,
    required this.total,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final fraction = total <= 0 ? 0.0 : (amount / total).clamp(0.0, 1.0);
    final label = category.isEmpty ? 'Other' : category[0].toUpperCase() + category.substring(1);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label),
              Text(currency.format(amount)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 6,
              backgroundColor: Colors.grey.shade200,
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetItemTile extends StatelessWidget {
  final BudgetItem item;
  final NumberFormat currency;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _BudgetItemTile({
    required this.item,
    required this.currency,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          item.paid ? Icons.check_circle : Icons.pending_outlined,
          color: item.paid ? Colors.green : Colors.orange,
        ),
        title: Text(item.title),
        subtitle: Text(
          '${item.category[0].toUpperCase()}${item.category.substring(1)}'
          ' • Est. ${currency.format(item.estimatedCost)}'
          '${item.actualCost > 0 ? ' • Actual ${currency.format(item.actualCost)}' : ''}',
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
