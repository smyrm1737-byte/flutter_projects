import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const Color _primary = Color(0xFF015699);
const Color _bg = Color(0xFFF6FAFF);
const Color _field = Color(0xFFF0F4F9);
const Color _lockedField = Color(0xFFEAEEF3);
const Color _textDark = Color(0xFF171C20);
const Color _textGrey = Color(0xFF414750);
const Color _outline = Color(0xFF727782);
const Color _error = Color(0xFFDC2626);

class _Product {
  final String id;
  final String name;
  final int price;
  final int stock;
  const _Product(this.id, this.name, this.price, this.stock);
}

class _InvoiceLine {
  final _Product product;
  int qty;
  _InvoiceLine(this.product, this.qty);
}

String _money(int v) {
  final s = v.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return 'EGP $b';
}

String _todayText() {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final d = DateTime.now();
  return '${months[d.month - 1]} ${d.day}, ${d.year}';
}

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  List<_Product> _products = [];
  bool _loading = true;
  bool _loadError = false;
  bool _saving = false;

  _Product? _selected;
  final TextEditingController _qtyController = TextEditingController(text: '1');
  final List<_InvoiceLine> _lines = [];
  String? _errorText;

  int get _qty => int.tryParse(_qtyController.text) ?? 0;
  int get _total => _lines.fold(0, (sum, l) => sum + l.product.price * l.qty);

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts({bool showSpinner = true}) async {
    if (showSpinner) {
      setState(() {
        _loading = true;
        _loadError = false;
      });
    }
    try {
      final rows = await Supabase.instance.client
          .from('products')
          .select()
          .eq('is_deleted', false)
          .order('created_at');
      final list = rows
          .map<_Product>(
            (r) => _Product(
              r['id'] as String,
              r['name'] as String,
              (r['sell_price'] as num).round(),
              (r['stock'] as num).toInt(),
            ),
          )
          .toList();
      if (!mounted) return;
      setState(() {
        _products = list;
        _selected = null;
        _loading = false;
        _loadError = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = true;
      });
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _changeQty(int delta) {
    final next = (_qty + delta).clamp(1, 9999);
    setState(() => _qtyController.text = next.toString());
  }

  void _addToInvoice() {
    final p = _selected;
    if (p == null) {
      setState(() => _errorText = 'Select a product first.');
      return;
    }
    final qty = _qty;
    if (qty <= 0) {
      setState(() => _errorText = 'Quantity must be greater than zero.');
      return;
    }
    if (p.stock <= 0) {
      setState(() => _errorText = '${p.name} is out of stock.');
      return;
    }
    final index = _lines.indexWhere((l) => l.product.id == p.id);
    final already = index == -1 ? 0 : _lines[index].qty;
    final left = p.stock - already;
    if (qty > left) {
      setState(
        () => _errorText = left <= 0
            ? 'All available stock of ${p.name} is already on this invoice.'
            : 'Only $left available in stock.',
      );
      return;
    }
    setState(() {
      if (index == -1) {
        _lines.add(_InvoiceLine(p, qty));
      } else {
        _lines[index].qty += qty;
      }
      _selected = null;
      _qtyController.text = '1';
      _errorText = null;
    });
  }

  Future<void> _saveInvoice() async {
    if (_saving) return;
    if (_lines.isEmpty) {
      _showMessage('Add at least one item first.');
      return;
    }
    setState(() => _saving = true);
    try {
      final items = _lines
          .map((l) => {'product_id': l.product.id, 'quantity': l.qty})
          .toList();
      await Supabase.instance.client.rpc(
        'save_invoice',
        params: {'items': items},
      );
      if (!mounted) return;
      setState(() {
        _lines.clear();
        _saving = false;
      });
      _showMessage('Invoice saved.');
      await _loadProducts(showSpinner: false);
    } on PostgrestException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showMessage('Could not save: ${e.message}');
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showMessage('حصلت مشكلة. تأكد من الاتصال بالإنترنت');
    }
  }

  Future<void> _openReturn() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _ReturnDialog(products: _products),
    );
    if (result == null || !mounted) return;
    final product = result['product'] as _Product;
    final qty = result['qty'] as int;
    try {
      await Supabase.instance.client.rpc(
        'save_return',
        params: {'p_product_id': product.id, 'p_quantity': qty},
      );
      if (!mounted) return;
      _showMessage('Return recorded.');
      await _loadProducts(showSpinner: false);
    } on PostgrestException catch (e) {
      if (!mounted) return;
      _showMessage('Could not save: ${e.message}');
    } catch (_) {
      if (!mounted) return;
      _showMessage('حصلت مشكلة. تأكد من الاتصال بالإنترنت');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _primary),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'Sales',
          style: TextStyle(
            color: _primary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: (_loading || _loadError) ? null : _openReturn,
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFEAEEF3),
                foregroundColor: _primary,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
              ),
              icon: const Icon(Icons.keyboard_return, size: 20),
              label: const Text(
                'Return',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _primary))
          : _loadError
          ? _buildLoadError()
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(
                children: [
                  _buildAddItemCard(),
                  const SizedBox(height: 16),
                  _buildInvoiceCard(),
                ],
              ),
            ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildLoadError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'حصلت مشكلة. تأكد من الاتصال بالإنترنت',
              textAlign: TextAlign.center,
              style: TextStyle(color: _error, fontSize: 14),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadProducts,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _cardTitle(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: _primary, size: 22),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            color: _primary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildAddItemCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle(Icons.add_shopping_cart, 'Add Item'),
          const SizedBox(height: 16),
          const Text(
            'Select product',
            style: TextStyle(
              color: _textGrey,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: _field,
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<_Product>(
                isExpanded: true,
                value: _selected,
                hint: Text(
                  _products.isEmpty ? 'No products yet' : 'Select a product...',
                ),
                icon: const Icon(Icons.expand_more, color: _textGrey),
                borderRadius: BorderRadius.circular(12),
                items: _products
                    .map(
                      (p) => DropdownMenuItem<_Product>(
                        value: p,
                        enabled: p.stock > 0,
                        child: Text(
                          p.stock > 0
                              ? '${p.name}  (${p.stock} in stock)'
                              : '${p.name}  (Out of stock)',
                          style: TextStyle(
                            color: p.stock > 0 ? _textDark : _outline,
                          ),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (p) => setState(() {
                  _selected = p;
                  _errorText = null;
                }),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildQtyField()),
              const SizedBox(width: 12),
              Expanded(child: _buildPriceField()),
            ],
          ),
          if (_errorText != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.error_outline, color: _error, size: 18),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _errorText!,
                    style: const TextStyle(color: _error, fontSize: 13),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _addToInvoice,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.add_circle_outline, size: 20),
              label: const Text(
                'Add to Invoice',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQtyField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quantity',
          style: TextStyle(
            color: _textGrey,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 48,
          child: TextField(
            controller: _qtyController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => setState(() => _errorText = null),
            style: const TextStyle(fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              filled: true,
              fillColor: _field,
              contentPadding: const EdgeInsets.only(left: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _qtyButton(Icons.remove, () => _changeQty(-1)),
                  _qtyButton(Icons.add, () => _changeQty(1)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _qtyButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 32,
        height: 32,
        child: Icon(icon, color: _primary, size: 18),
      ),
    );
  }

  Widget _buildPriceField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            Text(
              'Price',
              style: TextStyle(
                color: _textGrey,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            Row(
              children: [
                Icon(Icons.lock_outline, size: 14, color: _outline),
                SizedBox(width: 2),
                Text('Fixed', style: TextStyle(color: _outline, fontSize: 11)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          height: 48,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
            color: _lockedField,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            _money(_selected?.price ?? 0),
            style: const TextStyle(
              color: _textGrey,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInvoiceCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _cardTitle(Icons.receipt_long, 'Invoice Items'),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFE4E9ED),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_lines.length} lines',
                  style: const TextStyle(color: _textGrey, fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_lines.isEmpty) _emptyState() else ..._lines.map(_lineRow),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Column(
          children: const [
            CircleAvatar(
              radius: 32,
              backgroundColor: Color(0xFFEAEEF3),
              child: Icon(
                Icons.shopping_bag_outlined,
                size: 32,
                color: _outline,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'No items added yet',
              style: TextStyle(
                color: _textGrey,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Choose an item above to start this cash sale.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _outline, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _lineRow(_InvoiceLine l) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.only(left: 12),
      decoration: BoxDecoration(
        color: _field,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.product.name,
                    style: const TextStyle(
                      color: _textDark,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${l.qty} × ${_money(l.product.price)}',
                    style: const TextStyle(color: _textGrey, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          Text(
            _money(l.product.price * l.qty),
            style: const TextStyle(
              color: _primary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 20, color: _outline),
            onPressed: () => setState(() => _lines.remove(l)),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x141E4E8C),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 16, color: _outline),
                    const SizedBox(width: 4),
                    Text(
                      'Date: ${_todayText()}',
                      style: const TextStyle(color: _textGrey, fontSize: 12),
                    ),
                  ],
                ),
                Row(
                  children: const [
                    Icon(
                      Icons.payments_outlined,
                      size: 16,
                      color: Color(0xFF7B4900),
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Cash',
                      style: TextStyle(
                        color: Color(0xFF7B4900),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(
                    color: _textGrey,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  _money(_total),
                  style: const TextStyle(
                    color: _primary,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : _saveInvoice,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_circle_outline, size: 20),
                label: const Text(
                  'Save Invoice',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// نافذة المرتجع (داخل شاشة البيع)
class _ReturnDialog extends StatefulWidget {
  final List<_Product> products;
  const _ReturnDialog({required this.products});

  @override
  State<_ReturnDialog> createState() => _ReturnDialogState();
}

class _ReturnDialogState extends State<_ReturnDialog> {
  _Product? _product;
  final TextEditingController _qtyController = TextEditingController(text: '1');
  String? _errorText;

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  void _confirm() {
    final qty = int.tryParse(_qtyController.text) ?? 0;
    if (_product == null) {
      setState(() => _errorText = 'Select a product first.');
      return;
    }
    if (qty <= 0) {
      setState(() => _errorText = 'Quantity must be greater than zero.');
      return;
    }
    Navigator.pop(context, {'product': _product, 'qty': qty});
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text(
        'Return',
        style: TextStyle(color: _primary, fontWeight: FontWeight.w600),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: _field,
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<_Product>(
                isExpanded: true,
                value: _product,
                hint: const Text('Select a product...'),
                borderRadius: BorderRadius.circular(12),
                items: widget.products
                    .map(
                      (p) => DropdownMenuItem<_Product>(
                        value: p,
                        child: Text(p.name),
                      ),
                    )
                    .toList(),
                onChanged: (p) => setState(() {
                  _product = p;
                  _errorText = null;
                }),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _qtyController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => setState(() => _errorText = null),
            decoration: InputDecoration(
              labelText: 'Returned quantity',
              filled: true,
              fillColor: _field,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          if (_errorText != null) ...[
            const SizedBox(height: 12),
            Text(
              _errorText!,
              style: const TextStyle(color: _error, fontSize: 13),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: _textGrey)),
        ),
        ElevatedButton(
          onPressed: _confirm,
          style: ElevatedButton.styleFrom(
            backgroundColor: _primary,
            foregroundColor: Colors.white,
          ),
          child: const Text('Confirm Return'),
        ),
      ],
    );
  }
}
