import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const Color _primary = Color(0xFF015699);
const Color _primaryContainer = Color(0xFF2F6FB3);
const Color _bg = Color(0xFFF6FAFF);
const Color _field = Color(0xFFF0F4F9);
const Color _lockedField = Color(0xFFE4E9ED);
const Color _textDark = Color(0xFF171C20);
const Color _textGrey = Color(0xFF414750);
const Color _outline = Color(0xFF727782);
const Color _error = Color(0xFFDC2626);

// بيانات تجريبية (TODO: تُستبدل ببيانات Supabase)
class _Product {
  final String name;
  final int stock;
  const _Product(this.name, this.stock);
}

const List<_Product> _demoProducts = [
  _Product('Denim Jacket', 5),
  _Product('Leather Jacket', 3),
  _Product('Cotton T-Shirt', 12),
  _Product('Polo T-Shirt', 0),
  _Product('Running Shoes', 4),
];

String _fmt(double v) {
  final whole = v == v.roundToDouble();
  final parts = v.toStringAsFixed(whole ? 0 : 2).split('.');
  final s = parts[0];
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return parts.length > 1 ? '$b.${parts[1]}' : b.toString();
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

class PurchasesScreen extends StatefulWidget {
  const PurchasesScreen({super.key});

  @override
  State<PurchasesScreen> createState() => _PurchasesScreenState();
}

class _PurchasesScreenState extends State<PurchasesScreen> {
  _Product? _selected;
  final TextEditingController _qtyController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  String? _errorText;

  int get _qty => int.tryParse(_qtyController.text) ?? 0;
  double get _price => double.tryParse(_priceController.text) ?? 0;
  double get _total => _qty * _price;

  @override
  void dispose() {
    _qtyController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _save() {
    if (_selected == null) {
      setState(() => _errorText = 'Select a product first.');
      return;
    }
    if (_qty <= 0) {
      setState(() => _errorText = 'Quantity must be greater than zero.');
      return;
    }
    if (_price <= 0) {
      setState(() => _errorText = 'Purchase price must be greater than zero.');
      return;
    }
    // TODO: حفظ التوريد في Supabase، وزيادة المخزون، وتحديث سعر الشراء للصنف
    setState(() {
      _selected = null;
      _qtyController.clear();
      _priceController.clear();
      _errorText = null;
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Purchase saved.')));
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
          'Purchases',
          style: TextStyle(
            color: _primary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          children: [
            _buildStatusRow(),
            const SizedBox(height: 8),
            _buildFormCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: const [
            CircleAvatar(radius: 4, backgroundColor: _primaryContainer),
            SizedBox(width: 8),
            Text(
              'STOCK INFLOW • SINGLE ITEM',
              style: TextStyle(
                color: _textGrey,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFFEAEEF3),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: const [
              Icon(Icons.payments, size: 14, color: _primary),
              SizedBox(width: 4),
              Text(
                'Cash',
                style: TextStyle(
                  color: _primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _label(String title, String hint) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: _textDark,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(hint, style: const TextStyle(color: _outline, fontSize: 11)),
      ],
    );
  }

  InputDecoration _decoration({
    String hint = '',
    Widget? prefix,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: _outline),
      filled: true,
      fillColor: _field,
      prefixIcon: prefix,
      suffixIcon: suffix,
      prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('Select Product', 'Required'),
          const SizedBox(height: 6),
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: _field,
              borderRadius: BorderRadius.circular(8),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<_Product>(
                isExpanded: true,
                value: _selected,
                hint: const Text('Select a product...'),
                icon: const Icon(Icons.expand_more, color: _outline),
                borderRadius: BorderRadius.circular(12),
                items: _demoProducts
                    .map(
                      (p) => DropdownMenuItem<_Product>(
                        value: p,
                        child: Text(p.name),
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
          _buildPreview(),
          const SizedBox(height: 16),
          _label('Quantity', 'Units received'),
          const SizedBox(height: 6),
          SizedBox(
            height: 48,
            child: TextField(
              controller: _qtyController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() => _errorText = null),
              decoration: _decoration(
                hint: '1',
                suffix: const Padding(
                  padding: EdgeInsets.only(right: 16),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      'PCS',
                      style: TextStyle(
                        color: _outline,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _label('Purchase Price', 'Unit cost'),
          const SizedBox(height: 6),
          SizedBox(
            height: 48,
            child: TextField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              onChanged: (_) => setState(() => _errorText = null),
              decoration: _decoration(
                hint: '0.00',
                prefix: const Padding(
                  padding: EdgeInsets.only(left: 16, right: 8),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      'EGP',
                      style: TextStyle(
                        color: _primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  color: _textDark,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Row(
                children: const [
                  Icon(Icons.lock_outline, size: 13, color: _outline),
                  SizedBox(width: 2),
                  Text(
                    'Auto-calculated',
                    style: TextStyle(color: _outline, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: _lockedField,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Text(
                  'EGP ',
                  style: TextStyle(
                    color: _primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  _fmt(_total),
                  style: const TextStyle(
                    color: _primary,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Date',
            style: TextStyle(
              color: _textDark,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: _field,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _todayText(),
                  style: const TextStyle(color: _textDark, fontSize: 14),
                ),
                const Icon(Icons.calendar_today, size: 20, color: _primary),
              ],
            ),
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
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryContainer,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.check_circle_outline, size: 20),
              label: const Text(
                'Save Purchase',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    final p = _selected;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xB3F0F4F9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFEAEEF3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.checkroom, color: _outline, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p?.name ?? 'No product chosen',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _textDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  p == null
                      ? 'Select a product to continue'
                      : 'Current stock: ${p.stock} pcs',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _outline, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
