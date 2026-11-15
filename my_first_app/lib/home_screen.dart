import 'package:flutter/material.dart';

import 'customers_suppliers_screen.dart';
import 'products_screen.dart';
import 'purchases_screen.dart';
import 'sales_screen.dart';
import 'todays_report_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const Color _primary = Color(0xFF2F6FB3);
  static const Color _bg = Color(0xFFF3F7FC);

  Widget _tile(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: Color(0xFFD3E4FF),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: _primary),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        leading: const Icon(Icons.point_of_sale, color: _primary),
        title: const Text(
          'Home',
          style: TextStyle(color: _primary, fontWeight: FontWeight.w600),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: [
            _tile(Icons.sell, 'Products', () {
              _open(context, const ProductsScreen());
            }),
            _tile(Icons.shopping_cart, 'Sales', () {
              _open(context, const SalesScreen());
            }),
            _tile(Icons.shopping_bag, 'Purchases', () {
              _open(context, const PurchasesScreen());
            }),
            _tile(Icons.analytics, "Today's Report", () {
              _open(context, const TodaysReportScreen());
            }),
            _tile(Icons.group, 'Customers & Suppliers', () {
              _open(context, const CustomersSuppliersScreen());
            }),
          ],
        ),
      ),
    );
  }
}
