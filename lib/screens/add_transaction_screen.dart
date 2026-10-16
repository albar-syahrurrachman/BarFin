import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../helpers/data_error_mapper.dart';
import '../helpers/responsive_helper.dart';
import '../helpers/rupiah_input_formatter.dart';
import '../helpers/transaction_category_filter.dart';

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

  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  List<Map<String, dynamic>> _categories = [];
  String? _selectedCategoryId;
  String _type = 'expense';
  DateTime _transactionDate = DateUtils.dateOnly(DateTime.now());
  bool _isSaving = false;
  bool _isLoadingCategories = true;
  String? _categoryLoadError;

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoadingCategories = true;
      _categoryLoadError = null;
      _selectedCategoryId = null;
    });
    try {
      final response = await Supabase.instance.client
          .from('categories')
          .select('id, name, type, icon')
          .order('name');
      if (!mounted) return;
      setState(() {
        _categories = List<Map<String, dynamic>>.from(response);
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _categoryLoadError = DataErrorMapper.messageFor(error);
      });
    } finally {
      if (mounted) setState(() => _isLoadingCategories = false);
    }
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
    if (value == null || value.trim().isEmpty) {
      return 'Nominal wajib diisi.';
    }
    final digits = value.replaceAll('.', '');
    final significantDigits = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (significantDigits.length > RupiahInputFormatter.maxDigits) {
      return 'Nominal maksimal Rp 999.999.999.999.';
    }
    final amount = RupiahInputFormatter.parse(value);
    if (amount == null || amount < 1) return 'Nominal minimal Rp 1.';
    if (amount > 999999999999) {
      return 'Nominal maksimal Rp 999.999.999.999.';
    }
    return null;
  }

  Future<void> _saveTransaction() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sesi berakhir. Silakan masuk lagi.')),
      );
      return;
    }
    final amount = RupiahInputFormatter.parse(_amountController.text);
    final categoryId = _selectedCategoryId;
    final type = _type;
    final note = _descriptionController.text.trim();
    final transactionDate = _transactionDate;
    if (amount == null || categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih kategori dan periksa kembali nominal.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await supabase.from('transactions').insert({
        'user_id': user.id,
        'amount': amount,
        'type': type,
        'note': note,
        'category_id': categoryId,
        'transaction_date':
            '${transactionDate.year.toString().padLeft(4, '0')}-'
                '${transactionDate.month.toString().padLeft(2, '0')}-'
                '${transactionDate.day.toString().padLeft(2, '0')}',
      }).timeout(const Duration(seconds: 20));

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(DataErrorMapper.messageFor(error))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  IconData _categoryIcon(String? name) {
    switch (name) {
      case 'directions_car':
        return Icons.directions_car;
      case 'fastfood':
        return Icons.fastfood;
      case 'attach_money':
        return Icons.attach_money;
      case 'movie':
        return Icons.movie;
      case 'local_hospital':
        return Icons.local_hospital;
      case 'school':
        return Icons.school;
      case 'card_giftcard':
        return Icons.card_giftcard;
      case 'trending_up':
        return Icons.trending_up;
      case 'redeem':
        return Icons.redeem;
      case 'more_horiz':
        return Icons.more_horiz;
      case 'receipt':
        return Icons.receipt;
      case 'shopping_cart':
        return Icons.shopping_cart;
      default:
        return Icons.category_outlined;
    }
  }

  Widget _categoryField(BuildContext context) {
    if (_isLoadingCategories) {
      return InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Kategori',
          prefixIcon: Icon(Icons.category_outlined),
        ),
        child: Row(
          children: [
            SizedBox.square(
              dimension: ResponsiveHelper.sp(context, 20),
              child: const CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: ResponsiveHelper.wp(context, 3)),
            const Text('Memuat kategori...'),
          ],
        ),
      );
    }
    if (_categoryLoadError != null) {
      return InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Kategori',
          prefixIcon: Icon(Icons.category_outlined),
        ),
        child: Row(
          children: [
            Expanded(child: Text(_categoryLoadError!)),
            TextButton(
              onPressed: _loadCategories,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }

    final categories = filterCategoriesByType(_categories, _type);
    if (categories.isEmpty) {
      return const InputDecorator(
        decoration: InputDecoration(
          labelText: 'Kategori',
          prefixIcon: Icon(Icons.category_outlined),
        ),
        child: Text('Belum ada kategori untuk jenis transaksi ini.'),
      );
    }
    return DropdownButtonFormField<String>(
      key: ValueKey(_type),
      initialValue: _selectedCategoryId,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Kategori',
        prefixIcon: Icon(Icons.category_outlined),
      ),
      items: categories
          .map(
            (category) => DropdownMenuItem<String>(
              value: category['id']?.toString(),
              child: Row(
                children: [
                  Icon(
                    _categoryIcon(category['icon']?.toString()),
                    size: ResponsiveHelper.sp(context, 20),
                  ),
                  SizedBox(width: ResponsiveHelper.wp(context, 2.5)),
                  Expanded(child: Text(category['name']?.toString() ?? '')),
                ],
              ),
            ),
          )
          .toList(),
      onChanged: (categoryId) {
        setState(() => _selectedCategoryId = categoryId);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = MaterialLocalizations.of(context).formatMediumDate(
      _transactionDate,
    );
    final canSave = !_isSaving &&
        !_isLoadingCategories &&
        _categoryLoadError == null &&
        _selectedCategoryId != null;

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
          padding: EdgeInsets.all(ResponsiveHelper.wp(context, 4.3)),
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
                    borderRadius:
                        BorderRadius.circular(ResponsiveHelper.sp(context, 12)),
                  ),
                ),
              ),
              onSelectionChanged: (selection) {
                setState(() {
                  _type = selection.first;
                  _selectedCategoryId = null;
                });
              },
            ),
            SizedBox(height: ResponsiveHelper.hp(context, 2.5)),
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              inputFormatters: const [RupiahInputFormatter()],
              validator: _validateAmount,
              decoration: const InputDecoration(
                labelText: 'Nominal',
                prefixIcon: Icon(Icons.payments_outlined),
                prefixText: 'Rp ',
              ),
            ),
            SizedBox(height: ResponsiveHelper.hp(context, 2)),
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
            SizedBox(height: ResponsiveHelper.hp(context, 2)),
            _categoryField(context),
            SizedBox(height: ResponsiveHelper.hp(context, 2)),
            InkWell(
              onTap: _selectDate,
              borderRadius:
                  BorderRadius.circular(ResponsiveHelper.sp(context, 12)),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Tanggal',
                  prefixIcon: Icon(Icons.calendar_today),
                  suffixIcon: Icon(Icons.edit_calendar_outlined),
                ),
                child: Text(dateLabel),
              ),
            ),
            SizedBox(height: ResponsiveHelper.hp(context, 3)),
            Semantics(
              button: true,
              enabled: canSave,
              label: _isSaving ? 'Menyimpan' : 'Simpan',
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [_brightIndigo, _royalBlue],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius:
                      BorderRadius.circular(ResponsiveHelper.sp(context, 12)),
                  boxShadow: [
                    BoxShadow(
                      color: _brightIndigo.withValues(alpha: 0.25),
                      blurRadius: 16,
                      offset: Offset(0, ResponsiveHelper.hp(context, 0.9)),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius:
                        BorderRadius.circular(ResponsiveHelper.sp(context, 12)),
                    onTap: canSave ? _saveTransaction : null,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: ResponsiveHelper.hp(context, 2),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_isSaving)
                            SizedBox.square(
                              dimension: ResponsiveHelper.sp(context, 18),
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          else
                            const Icon(Icons.save_outlined,
                                color: Colors.white),
                          SizedBox(width: ResponsiveHelper.wp(context, 2.4)),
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
