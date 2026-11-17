import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const Color _primary = Color(0xFF015699);
const Color _fabColor = Color(0xFF2F6FB3);
const Color _bg = Color(0xFFF6FAFF);
const Color _field = Color(0xFFF0F4F9);
const Color _tabsBg = Color(0xFFF0F4F9);
const Color _textDark = Color(0xFF171C20);
const Color _textGrey = Color(0xFF414750);
const Color _outline = Color(0xFF727782);
const Color _error = Color(0xFFDC2626);

class _Contact {
  final String id;
  final String name;
  final String phone;
  final String notes;
  const _Contact(this.id, this.name, this.phone, this.notes);

  factory _Contact.fromRow(Map<String, dynamic> r) {
    return _Contact(
      r['id'].toString(),
      (r['name'] ?? '').toString(),
      (r['phone'] ?? '').toString(),
      (r['notes'] ?? '').toString(),
    );
  }
}

class CustomersSuppliersScreen extends StatefulWidget {
  const CustomersSuppliersScreen({super.key});

  @override
  State<CustomersSuppliersScreen> createState() =>
      _CustomersSuppliersScreenState();
}

class _CustomersSuppliersScreenState extends State<CustomersSuppliersScreen> {
  int _tab = 0; // 0 = عملاء، 1 = موردين
  final List<_Contact> _customers = [];
  final List<_Contact> _suppliers = [];
  bool _loading = true;

  SupabaseClient get _client => Supabase.instance.client;

  List<_Contact> get _current => _tab == 0 ? _customers : _suppliers;
  String get _singular => _tab == 0 ? 'Customer' : 'Supplier';
  String get _table => _tab == 0 ? 'customers' : 'suppliers';

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  void _showError() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: _error,
        content: Text('حصلت مشكلة. تأكد من الاتصال بالإنترنت'),
      ),
    );
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    try {
      final c = await _client.from('customers').select().order('created_at');
      final s = await _client.from('suppliers').select().order('created_at');
      if (!mounted) return;
      setState(() {
        _customers
          ..clear()
          ..addAll(
            (c as List).map(
              (r) => _Contact.fromRow(Map<String, dynamic>.from(r)),
            ),
          );
        _suppliers
          ..clear()
          ..addAll(
            (s as List).map(
              (r) => _Contact.fromRow(Map<String, dynamic>.from(r)),
            ),
          );
      });
    } catch (_) {
      _showError();
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _openForm({int? index}) async {
    final table = _table;
    final list = _current;
    final existing = index == null ? null : list[index];
    final result = await showDialog<_Contact>(
      context: context,
      builder: (_) => _ContactDialog(
        title: existing == null ? 'Add $_singular' : 'Edit $_singular',
        existing: existing,
      ),
    );
    if (result == null) return;

    final data = {
      'name': result.name,
      'phone': result.phone,
      'notes': result.notes,
    };

    try {
      if (existing == null) {
        final row = await _client.from(table).insert(data).select().single();
        if (!mounted) return;
        setState(() => list.add(_Contact.fromRow(row)));
      } else {
        await _client.from(table).update(data).eq('id', existing.id);
        if (!mounted) return;
        setState(
          () => list[index!] = _Contact(
            existing.id,
            result.name,
            result.phone,
            result.notes,
          ),
        );
      }
    } catch (_) {
      _showError();
    }
  }

  Future<void> _confirmDelete(int index) async {
    final table = _table;
    final list = _current;
    final item = list[index];
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Delete $_singular',
          style: const TextStyle(color: _primary, fontWeight: FontWeight.w600),
        ),
        content: Text('Are you sure you want to delete ${item.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: _textGrey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: _error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        await _client.from(table).delete().eq('id', item.id);
        if (!mounted) return;
        setState(() => list.removeWhere((c) => c.id == item.id));
      } catch (_) {
        _showError();
      }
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
          'Customers & Suppliers',
          style: TextStyle(
            color: _textDark,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: _tabsBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _tabButton(0, Icons.group_outlined, 'Customers'),
                  _tabButton(1, Icons.inventory_2_outlined, 'Suppliers'),
                ],
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : (_current.isEmpty ? _emptyState() : _buildList()),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: _fabColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(Icons.add),
        label: Text(
          'Add $_singular',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _tabButton(int index, IconData icon, String label) {
    final active = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: active
                ? const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: active ? _primary : _textGrey),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  color: active ? _primary : _textGrey,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    final isCustomers = _tab == 0;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 48,
              backgroundColor: const Color(0xFFD3E4FF),
              child: CircleAvatar(
                radius: 32,
                backgroundColor: Colors.white,
                child: Icon(
                  isCustomers
                      ? Icons.contact_page_outlined
                      : Icons.local_shipping_outlined,
                  color: _primary,
                  size: 36,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isCustomers ? 'No customers yet' : 'No suppliers yet',
              style: const TextStyle(
                color: _textDark,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              isCustomers
                  ? 'Tap the button below to add your first customer and start building your directory.'
                  : 'Tap the button below to add your first supplier and keep your vendor contacts in one place.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _textGrey, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      itemCount: _current.length,
      itemBuilder: (context, i) {
        final c = _current[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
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
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0xFFD3E4FF),
                child: Text(
                  c.name.trim().isEmpty ? '?' : c.name.trim()[0].toUpperCase(),
                  style: const TextStyle(
                    color: _primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.name,
                      style: const TextStyle(
                        color: _textDark,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.phone_outlined,
                          size: 14,
                          color: _outline,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          c.phone,
                          style: const TextStyle(
                            color: _textGrey,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    if (c.notes.trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        c.notes,
                        style: const TextStyle(color: _outline, fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: _primary,
                ),
                onPressed: () => _openForm(index: i),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 20, color: _error),
                onPressed: () => _confirmDelete(i),
              ),
            ],
          ),
        );
      },
    );
  }
}

// نافذة الإضافة والتعديل
class _ContactDialog extends StatefulWidget {
  final String title;
  final _Contact? existing;
  const _ContactDialog({required this.title, this.existing});

  @override
  State<_ContactDialog> createState() => _ContactDialogState();
}

class _ContactDialogState extends State<_ContactDialog> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _notes;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.existing?.name ?? '');
    _phone = TextEditingController(text: widget.existing?.phone ?? '');
    _notes = TextEditingController(text: widget.existing?.notes ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    if (_name.text.trim().isEmpty) {
      setState(() => _errorText = 'Enter the name.');
      return;
    }
    if (_phone.text.trim().isEmpty) {
      setState(() => _errorText = 'Enter the phone number.');
      return;
    }
    Navigator.pop(
      context,
      _Contact(
        widget.existing?.id ?? '',
        _name.text.trim(),
        _phone.text.trim(),
        _notes.text.trim(),
      ),
    );
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: _field,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        widget.title,
        style: const TextStyle(color: _primary, fontWeight: FontWeight.w600),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => setState(() => _errorText = null),
              decoration: _decoration('Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')),
              ],
              onChanged: (_) => setState(() => _errorText = null),
              decoration: _decoration('Phone'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notes,
              maxLines: 2,
              decoration: _decoration('Notes (optional)'),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _errorText!,
                  style: const TextStyle(color: _error, fontSize: 13),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: _textGrey)),
        ),
        ElevatedButton(
          onPressed: _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: _primary,
            foregroundColor: Colors.white,
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
