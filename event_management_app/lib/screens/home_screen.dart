import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'vendor_list_screen.dart';
import 'budget_screen.dart';
import 'quotation_list_screen.dart';

/// Root shell after sign-in. Hosts Vendor Management, Budget Tracking, and
/// Quotation PDF generation. Add Guest Management here once it's built.
///
/// Note: VendorProvider, BudgetProvider, and QuotationProvider are provided
/// higher up (see main.dart), above this screen's Navigator, so that forms
/// pushed via Navigator.push can still read them.
class HomeScreen extends StatefulWidget {
  final String uid;
  const HomeScreen({super.key, required this.uid});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tabIndex = 0;

  static const _titles = ['Vendors', 'Budget', 'Quotations'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Event Manager · ${_titles[_tabIndex]}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => AuthService().signOut(),
          ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: const [
          VendorListScreen(),
          BudgetScreen(),
          QuotationListScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.storefront), label: 'Vendors'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet), label: 'Budget'),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Quotes'),
        ],
      ),
    );
  }
}
