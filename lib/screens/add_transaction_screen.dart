import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  static const _brightIndigo = Color(0xFF4F46E5);
  static const _royalBlue = Color(0xFF3B82F6);
  static const _expenseColor = Color(0xFFEF4444);
  static const _incomeColor = Color(0xFF10B981);

  static const _categories = [
    'Makanan & Minuman',
    'Transportasi',
    'Belanja',
    'Tagihan',
    'Hiburan',
    'Lainnya',
  ];

  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedCategory = _categories.first;
  String _type = 'expense';
  DateTime _transactionDate = DateUtils.dateOnly(DateTime.now());
  bool _isSaving = false;

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _transactionDate,
      firstDate: DateTime(1900),
      lastDate: DateUtils.dateOnly(DateTime.now()),
    );

    if (selectedDate != null && mounted) {
      setState(() => _transactionDate = DateUtils.dateOnly(selectedDate));
    }
  }

  String? _validateAmount(String? value) {
    final amount = double.tryParse(value?.trim().replaceAll(',', '.') ?? '');
    if (amount == null || amount <= 0) {
      return 'Masukkan nominal lebih besar dari 0';
    }
    return null;
  }

  Future<void> _saveTransaction() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    try {
      final supabase = Supabase.instance.client;
      final category = await supabase
          .from('categories')
          .select('id')
          .eq('name', _selectedCategory)
          .maybeSingle();

      if (category == null) {
        throw StateError('Kategori "$_selectedCategory" belum tersedia.');
      }

      final amount = double.parse(
        _amountController.text.trim().replaceAll(',', '.'),
      );
      await supabase.from('transactions').insert({
        'user_id': supabase.auth.currentUser?.id ??
            '00000000-0000-0000-0000-000000000000',
        'amount': amount,
        'type': _type,
        'note': _descriptionController.text.trim(),
        'category_id': category['id'],
        'transaction_date': _transactionDate.toIso8601String().split('T').first,
      });

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = MaterialLocalizations.of(context).formatMediumDate(
      _transactionDate,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Input Transaksi Manual'),
        backgroundColor: const Color(0xFFF8FAFC),
        foregroundColor: const Color(0xFF202A3B),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'expense',
                  label: Text('Pengeluaran'),
                  icon: Icon(Icons.arrow_downward),
                ),
                ButtonSegment(
                  value: 'income',
                  label: Text('Pemasukan'),
                  icon: Icon(Icons.arrow_upward),
                ),
              ],
              selected: {_type},
              showSelectedIcon: false,
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith((states) {
                  if (!states.contains(WidgetState.selected)) {
                    return Colors.white;
                  }
                  return _type == 'expense'
                      ? const Color(0xFFFEE2E2)
                      : const Color(0xFFD1FAE5);
                }),
                foregroundColor: WidgetStateProperty.resolveWith((states) {
                  if (!states.contains(WidgetState.selected)) {
                    return const Color(0xFF647084);
                  }
                  return _type == 'expense' ? _expenseColor : _incomeColor;
                }),
                side: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return BorderSide(
                      color: _type == 'expense' ? _expenseColor : _incomeColor,
                    );
                  }
                  return const BorderSide(color: Color(0xFFDCE2EC));
                }),
                shape: WidgetStateProperty.all(
                  RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              onSelectionChanged: (selection) {
                setState(() => _type = selection.first);
              },
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              validator: _validateAmount,
              decoration: const InputDecoration(
                labelText: 'Nominal',
                prefixIcon: Icon(Icons.payments_outlined),
                prefixText: 'Rp ',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 3,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Keterangan tidak boleh kosong'
                  : null,
              decoration: const InputDecoration(
                labelText: 'Keterangan / Catatan',
                prefixIcon: Icon(Icons.notes),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: _categories
                  .map((category) => DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      ))
                  .toList(),
              onChanged: (category) {
                if (category != null) {
                  setState(() => _selectedCategory = category);
                }
              },
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _selectDate,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Tanggal',
                  prefixIcon: Icon(Icons.calendar_today),
                  suffixIcon: Icon(Icons.edit_calendar_outlined),
                ),
                child: Text(dateLabel),
              ),
            ),
            const SizedBox(height: 24),
            Semantics(
              button: true,
              enabled: !_isSaving,
              label: _isSaving ? 'Menyimpan' : 'Simpan',
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [_brightIndigo, _royalBlue],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: _brightIndigo.withValues(alpha: 0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 7),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _isSaving ? null : _saveTransaction,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_isSaving)
                            const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          else
                            const Icon(Icons.save_outlined,
                                color: Colors.white),
                          const SizedBox(width: 9),
                          Text(
                            _isSaving ? 'Menyimpan...' : 'Simpan',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
