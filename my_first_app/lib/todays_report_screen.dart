import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const Color _primary = Color(0xFF015699);
const Color _bg = Color(0xFFF6FAFF);
const Color _iconBox = Color(0xFFF0F4F9);
const Color _textDark = Color(0xFF171C20);
const Color _textGrey = Color(0xFF414750);
const Color _profit = Color(0xFF16A34A);
const Color _warning = Color(0xFFF59E0B);
const Color _error = Color(0xFFDC2626);

class _LowStockItem {
  final String name;
  final int qty;
  const _LowStockItem(this.name, this.qty);
}

String _money(int v) {
  final neg = v < 0;
  final s = v.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return neg ? '-EGP $b' : 'EGP $b';
}

String _todayText() {
  const days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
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
  return '${days[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}, ${d.year}';
}

class TodaysReportScreen extends StatefulWidget {
  const TodaysReportScreen({super.key});

  @override
  State<TodaysReportScreen> createState() => _TodaysReportScreenState();
}

class _TodaysReportScreenState extends State<TodaysReportScreen> {
  bool _loading = true;
  bool _loadError = false;

  int _totalSales = 0;
  int _totalPurchases = 0;
  int _profitValue = 0;
  List<_LowStockItem> _lowStock = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  double _num(dynamic v) => (v as num).toDouble();

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = false;
    });
    try {
      final client = Supabase.instance.client;

      // «اليوم» بتوقيت موبايلك (القاهرة)، ويتحوّل لـ UTC عشان يطابق قاعدة البيانات
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day).toUtc();
      final end = DateTime(now.year, now.month, now.day + 1).toUtc();
      final s = start.toIso8601String();
      final e = end.toIso8601String();

      final invoices = await client
          .from('invoices')
          .select('id,total')
          .gte('created_at', s)
          .lt('created_at', e);

      double salesTotal = 0;
      final ids = <dynamic>[];
      for (final r in invoices) {
        salesTotal += _num(r['total']);
        ids.add(r['id']);
      }

      double itemsProfit = 0;
      if (ids.isNotEmpty) {
        final items = await client
            .from('invoice_items')
            .select('quantity,sell_price,buy_price')
            .inFilter('invoice_id', ids);
        for (final r in items) {
          itemsProfit +=
              _num(r['quantity']) *
              (_num(r['sell_price']) - _num(r['buy_price']));
        }
      }

      final returns = await client
          .from('returns')
          .select('quantity,sell_price,buy_price')
          .gte('created_at', s)
          .lt('created_at', e);

      double returnsTotal = 0;
      double returnsProfit = 0;
      for (final r in returns) {
        final q = _num(r['quantity']);
        returnsTotal += q * _num(r['sell_price']);
        returnsProfit += q * (_num(r['sell_price']) - _num(r['buy_price']));
      }

      final purchases = await client
          .from('purchases')
          .select('total')
          .gte('created_at', s)
          .lt('created_at', e);

      double purchasesTotal = 0;
      for (final r in purchases) {
        purchasesTotal += _num(r['total']);
      }

      final products = await client
          .from('products')
          .select('name,stock,low_stock_limit')
          .eq('is_deleted', false)
          .order('stock');

      final low = <_LowStockItem>[];
      for (final r in products) {
        final stock = (r['stock'] as num).toInt();
        final limit = (r['low_stock_limit'] as num).toInt();
        if (stock <= limit) {
          low.add(_LowStockItem(r['name'] as String, stock));
        }
      }

      if (!mounted) return;
      setState(() {
        _totalSales = (salesTotal - returnsTotal).round();
        _totalPurchases = purchasesTotal.round();
        _profitValue = (itemsProfit - returnsProfit).round();
        _lowStock = low;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = true;
      });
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
          icon: const Icon(Icons.arrow_back, color: _textDark),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          "Today's Report",
          style: TextStyle(
            color: _primary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _primary))
          : _loadError
          ? _buildLoadError()
          : _buildContent(),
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
              onPressed: _load,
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

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 15, color: _textGrey),
              const SizedBox(width: 6),
              Text(
                _todayText(),
                style: const TextStyle(
                  color: _textGrey,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _summaryCard(
            'Total Sales',
            _money(_totalSales),
            Icons.point_of_sale,
            _primary,
            _textDark,
          ),
          const SizedBox(height: 12),
          _summaryCard(
            'Total Purchases',
            _money(_totalPurchases),
            Icons.shopping_bag_outlined,
            _primary,
            _textDark,
          ),
          const SizedBox(height: 12),
          _summaryCard(
            'Profit',
            _money(_profitValue),
            Icons.trending_up,
            _profit,
            _profit,
          ),
          const SizedBox(height: 24),
          const Text(
            'Low Stock Items',
            style: TextStyle(
              color: _primary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          if (_lowStock.isEmpty) _emptyState() else ..._lowStock.map(_lowRow),
        ],
      ),
    );
  }

  BoxDecoration get _cardDecoration => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    boxShadow: const [
      BoxShadow(color: Color(0x0F000000), blurRadius: 6, offset: Offset(0, 2)),
    ],
  );

  Widget _summaryCard(
    String title,
    String value,
    IconData icon,
    Color iconColor,
    Color valueColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: _textGrey,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  color: valueColor,
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _iconBox,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      decoration: _cardDecoration,
      child: Column(
        children: const [
          CircleAvatar(
            radius: 28,
            backgroundColor: _iconBox,
            child: Icon(Icons.inventory_2_outlined, color: _warning, size: 28),
          ),
          SizedBox(height: 12),
          Text(
            'No items running low',
            style: TextStyle(
              color: _textGrey,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'All store inventory levels are currently healthy',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xB3414750), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _lowRow(_LowStockItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: _cardDecoration,
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: _warning, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              item.name,
              style: const TextStyle(
                color: _textDark,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            '${item.qty} left',
            style: const TextStyle(
              color: _warning,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
