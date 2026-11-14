import 'package:flutter/material.dart';

class Product {
  final String name;
  final String category;
  final int price;
  final int stock;
  final int alertAt;

  const Product(this.name, this.category, this.price, this.stock, this.alertAt);
}

const sampleProducts = [
  Product('Classic Denim Jacket', 'Jackets', 1850, 14, 5),
  Product('Cotton Crewneck Tee', 'T-Shirts', 450, 42, 5),
  Product('Leather Bomber Jacket', 'Jackets', 3200, 3, 5),
  Product('Graphic Streetwear Tee', 'T-Shirts', 520, 28, 5),
  Product('Urban Runner Sneakers', 'Shoes', 2400, 19, 5),
  Product('Classic Canvas Low', 'Shoes', 1150, 11, 5),
];

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  static const Color _primary = Color(0xFF2F6FB3);
  static const Color _dark = Color(0xFF1E4E8C);
  static const Color _bg = Color(0xFFF3F7FC);

  String _fmt(int n) => n.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => '${m[1]},',
  );

  IconData _iconFor(String category) {
    if (category == 'Shoes') return Icons.directions_walk;
    return Icons.checkroom;
  }

  Widget _productCard(Product p) {
    final low = p.stock <= p.alertAt;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: low ? const Color(0xFFFEF3E2) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFD3E4FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_iconFor(p.category), color: _primary, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      p.category,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    if (low) ...[
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.warning_amber,
                        size: 14,
                        color: Color(0xFFF59E0B),
                      ),
                      const Text(
                        ' Low stock',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFFF59E0B),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'EGP ${_fmt(p.price)}   Stock: ${p.stock}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _dark,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: _primary),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Color(0xFFDC2626)),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _primary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Products',
          style: TextStyle(color: _primary, fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const Text(
                'CATALOG INVENTORY',
                style: TextStyle(
                  color: Color(0xFF6B7280),
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFD3E4FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${sampleProducts.length} Items',
                  style: const TextStyle(color: _dark, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final p in sampleProducts) _productCard(p),
          const SizedBox(height: 80),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
      ),
    );
  }
}
