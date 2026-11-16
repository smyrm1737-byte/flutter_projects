import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Product {
  final String id;
  final String name;
  final String category;
  final int price;
  final int stock;
  final int alertAt;
  final int buyPrice;

  const Product(
    this.name,
    this.category,
    this.price,
    this.stock,
    this.alertAt, {
    this.id = '',
    this.buyPrice = 0,
  });
}

const sampleProducts = [
  Product('Classic Denim Jacket', 'Jackets', 1850, 14, 5),
  Product('Cotton Crewneck Tee', 'T-Shirts', 450, 42, 5),
  Product('Leather Bomber Jacket', 'Jackets', 3200, 3, 5),
  Product('Graphic Streetwear Tee', 'T-Shirts', 520, 28, 5),
  Product('Urban Runner Sneakers', 'Shoes', 2400, 19, 5),
  Product('Classic Canvas Low', 'Shoes', 1150, 11, 5),
];

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  static const Color _primary = Color(0xFF2F6FB3);
  static const Color _dark = Color(0xFF1E4E8C);
  static const Color _bg = Color(0xFFF3F7FC);

  final _client = Supabase.instance.client;
  List<Product> _products = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  void _showError() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('حصلت مشكلة. تأكد من الاتصال بالإنترنت'),
        backgroundColor: Color(0xFFDC2626),
      ),
    );
  }

  Future<void> _loadProducts() async {
    setState(() => _loading = true);
    try {
      final rows = await _client
          .from('products')
          .select()
          .eq('is_deleted', false)
          .order('created_at');
      final list = <Product>[];
      for (final r in rows) {
        list.add(
          Product(
            r['name'] as String,
            r['category'] as String,
            (r['sell_price'] as num).toInt(),
            (r['stock'] as num).toInt(),
            (r['low_stock_limit'] as num).toInt(),
            id: r['id'] as String,
            buyPrice: (r['buy_price'] as num).toInt(),
          ),
        );
      }
      if (mounted) setState(() => _products = list);
    } catch (e) {
      _showError();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _fmt(int n) => n.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => '${m[1]},',
  );

  IconData _iconFor(String category) {
    if (category == 'Shoes') return Icons.directions_walk;
    return Icons.checkroom;
  }

  Future<void> _addProduct() async {
    final result = await showDialog<Product>(
      context: context,
      builder: (_) => const _ProductFormDialog(),
    );
    if (result == null || !mounted) return;
    try {
      await _client.from('products').insert({
        'name': result.name,
        'category': result.category,
        'sell_price': result.price,
        'buy_price': result.buyPrice,
        'stock': result.stock,
        'low_stock_limit': result.alertAt,
      });
      await _loadProducts();
    } catch (e) {
      _showError();
    }
  }

  Future<void> _editProduct(int index) async {
    final old = _products[index];
    final result = await showDialog<Product>(
      context: context,
      builder: (_) => _ProductFormDialog(existing: old),
    );
    if (result == null || !mounted) return;
    try {
      await _client
          .from('products')
          .update({
            'name': result.name,
            'category': result.category,
            'sell_price': result.price,
            'buy_price': result.buyPrice,
            'stock': result.stock,
            'low_stock_limit': result.alertAt,
          })
          .eq('id', old.id);
      await _loadProducts();
    } catch (e) {
      _showError();
    }
  }

  Future<void> _confirmDelete(int index) async {
    final product = _products[index];
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Are you sure you want to delete "${product.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Color(0xFFDC2626)),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await _client
          .from('products')
          .update({'is_deleted': true})
          .eq('id', product.id);
      await _loadProducts();
    } catch (e) {
      _showError();
    }
  }

  Widget _productCard(int index) {
    final p = _products[index];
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
            onPressed: () => _editProduct(index),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Color(0xFFDC2626)),
            onPressed: () => _confirmDelete(index),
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
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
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
                        '${_products.length} Items',
                        style: const TextStyle(color: _dark, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_products.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(
                      child: Text(
                        'No products yet. Tap Add Product to start.',
                        style: TextStyle(color: Color(0xFF6B7280)),
                      ),
                    ),
                  ),
                for (int i = 0; i < _products.length; i++) _productCard(i),
                const SizedBox(height: 80),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addProduct,
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
      ),
    );
  }
}

class _ProductFormDialog extends StatefulWidget {
  final Product? existing;

  const _ProductFormDialog({this.existing});

  @override
  State<_ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<_ProductFormDialog> {
  static const Color _primary = Color(0xFF2F6FB3);
  static const List<String> _categories = ['Jackets', 'T-Shirts', 'Shoes'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _buyPrice;
  late final TextEditingController _stock;
  late final TextEditingController _alert;
  late String _category;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _name = TextEditingController(text: p?.name ?? '');
    _price = TextEditingController(text: p?.price.toString() ?? '');
    _buyPrice = TextEditingController(text: p?.buyPrice.toString() ?? '');
    _stock = TextEditingController(text: p?.stock.toString() ?? '');
    _alert = TextEditingController(text: (p?.alertAt ?? 5).toString());
    _category = p?.category ?? _categories.first;
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _buyPrice.dispose();
    _stock.dispose();
    _alert.dispose();
    super.dispose();
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  String? _numberValidator(String? value, {bool allowZero = true}) {
    final t = value?.trim() ?? '';
    if (t.isEmpty) return 'Required';
    final n = int.tryParse(t);
    if (n == null || n < 0) return 'Enter a whole number';
    if (!allowZero && n == 0) return 'Must be more than 0';
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Product(
        _name.text.trim(),
        _category,
        int.parse(_price.text.trim()),
        int.parse(_stock.text.trim()),
        int.parse(_alert.text.trim()),
        id: widget.existing?.id ?? '',
        buyPrice: int.parse(_buyPrice.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.existing != null;
    return AlertDialog(
      title: Text(editing ? 'Edit Product' : 'Add Product'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _name,
                decoration: _decoration('Product name'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              const Text(
                'Category',
                style: TextStyle(color: Color(0xFF6B7280), fontSize: 13),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final c in _categories)
                    ChoiceChip(
                      label: Text(c),
                      selected: _category == c,
                      selectedColor: const Color(0xFFD3E4FF),
                      onSelected: (_) => setState(() => _category = c),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _price,
                keyboardType: TextInputType.number,
                decoration: _decoration('Price (EGP)'),
                validator: (v) => _numberValidator(v, allowZero: false),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _buyPrice,
                keyboardType: TextInputType.number,
                decoration: _decoration('Buy price (EGP)'),
                validator: _numberValidator,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _stock,
                keyboardType: TextInputType.number,
                decoration: _decoration('Stock'),
                validator: _numberValidator,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _alert,
                keyboardType: TextInputType.number,
                decoration: _decoration('Low stock alert at'),
                validator: _numberValidator,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: _primary,
            foregroundColor: Colors.white,
          ),
          child: Text(editing ? 'Save Changes' : 'Add'),
        ),
      ],
    );
  }
}
