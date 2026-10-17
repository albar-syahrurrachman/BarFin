import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../helpers/date_formatter.dart';
import '../helpers/data_error_mapper.dart';
import '../helpers/responsive_helper.dart';
import '../helpers/rupiah_input_formatter.dart';
import '../helpers/transaction_category_filter.dart';

class TransactionDeleteResult {
  const TransactionDeleteResult(this.transaction);

  final Map<String, dynamic> transaction;
}

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key, this.existing});

  final Map<String, dynamic>? existing;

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
  bool _isDeleting = false;
  bool _showingDiscardDialog = false;
  bool _discardConfirmed = false;

  bool get _isDirty {
    final existing = widget.existing;
    if (existing == null) {
      return _amountController.text.isNotEmpty ||
          _descriptionController.text.trim().isNotEmpty ||
          _selectedCategoryId != null;
    }
    final originalAmount = _formatAmount(existing['amount']);
    final originalDate = DateFormatter.parseDate(
      existing['transaction_date']?.toString(),
    );
    return _type != existing['type'] ||
        _amountController.text != originalAmount ||
        _descriptionController.text != (existing['note']?.toString() ?? '') ||
        _selectedCategoryId != existing['category_id']?.toString() ||
        originalDate == null ||
        !_sameDate(_transactionDate, originalDate);
  }

  static bool _sameDate(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  static String _formatAmount(dynamic value) {
    final amount = value is num ? value.toInt() : int.tryParse('$value');
    if (amount == null) return '';
    final digits = amount.toString();
    return digits.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _amountController.addListener(_onFormValueChanged);
    _descriptionController.addListener(_onFormValueChanged);
    final existing = widget.existing;
    if (existing != null) {
      _type = existing['type']?.toString() ?? 'expense';
      _amountController.text = _formatAmount(existing['amount']);
      _descriptionController.text = existing['note']?.toString() ?? '';
      _selectedCategoryId = existing['category_id']?.toString();
      _transactionDate = DateFormatter.parseDate(
            existing['transaction_date']?.toString(),
          ) ??
          DateUtils.dateOnly(DateTime.now());
    }
    _loadCategories();
  }

  void _onFormValueChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoadingCategories = true;
      _categoryLoadError = null;
    });
    try {
      final response = await Supabase.instance.client
          .from('categories')
          .select('id, name, type, icon')
          .order('name');
      if (!mounted) return;
      setState(() {
        _categories = List<Map<String, dynamic>>.from(response);
        if (_selectedCategoryId != null &&
            !_categories.any(
              (category) =>
                  category['id']?.toString() == _selectedCategoryId &&
                  category['type'] == _type,
            )) {
          _selectedCategoryId = null;
        }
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
    if (_isSaving || _isDeleting) return;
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
      final payload = {
        'user_id': user.id,
        'amount': amount,
        'type': type,
        'note': note,
        'category_id': categoryId,
        'transaction_date':
            '${transactionDate.year.toString().padLeft(4, '0')}-'
                '${transactionDate.month.toString().padLeft(2, '0')}-'
                '${transactionDate.day.toString().padLeft(2, '0')}',
      };

      if (widget.existing == null) {
        await supabase
            .from('transactions')
            .insert(payload)
            .timeout(const Duration(seconds: 20));
      } else {
        final transactionId = widget.existing!['id']?.toString();
        if (transactionId == null || transactionId.isEmpty) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Transaksi tidak ditemukan. Muat ulang daftar.',
                ),
              ),
            );
          }
          return;
        }
        final updatedRows = await supabase
            .from('transactions')
            .update({
              'amount': amount,
              'type': type,
              'note': note,
              'category_id': categoryId,
              'transaction_date': payload['transaction_date'],
            })
            .eq('id', transactionId)
            .eq('user_id', user.id)
            .select()
            .timeout(const Duration(seconds: 20));
        if (updatedRows.isEmpty) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Transaksi tidak ditemukan. Muat ulang daftar.',
                ),
              ),
            );
          }
          return;
        }
      }

      if (mounted) {
        _discardConfirmed = true;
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

  Future<bool> _confirmDiscard() async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                ResponsiveHelper.sp(dialogContext, 18),
              ),
            ),
            title: Text(
              'Buang perubahan?',
              style: TextStyle(
                color: const Color(0xFF202A3B),
                fontSize: ResponsiveHelper.sp(dialogContext, 18),
                fontWeight: FontWeight.w700,
              ),
            ),
            actionsPadding: EdgeInsets.fromLTRB(
              ResponsiveHelper.wp(dialogContext, 4),
              0,
              ResponsiveHelper.wp(dialogContext, 4),
              ResponsiveHelper.hp(dialogContext, 1.5),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(
                  'Lanjut mengedit',
                  style: TextStyle(
                    fontSize: ResponsiveHelper.sp(dialogContext, 14),
                  ),
                ),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFDC4654),
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveHelper.wp(dialogContext, 4),
                    vertical: ResponsiveHelper.hp(dialogContext, 1.2),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      ResponsiveHelper.sp(dialogContext, 10),
                    ),
                  ),
                ),
                child: Text(
                  'Buang',
                  style: TextStyle(
                    fontSize: ResponsiveHelper.sp(dialogContext, 14),
                  ),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _onPopInvoked(bool didPop, Object? result) async {
    if (didPop ||
        !_isDirty ||
        _isSaving ||
        _isDeleting ||
        _showingDiscardDialog) {
      return;
    }
    _showingDiscardDialog = true;
    final shouldDiscard = await _confirmDiscard();
    if (!mounted) return;
    _showingDiscardDialog = false;
    if (shouldDiscard) {
      setState(() => _discardConfirmed = true);
      Navigator.pop(context);
    }
  }

  Future<void> _deleteTransaction() async {
    if (widget.existing == null || _isDeleting || _isSaving) return;

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            ResponsiveHelper.sp(dialogContext, 18),
          ),
        ),
        title: Text(
          'Hapus transaksi?',
          style: TextStyle(
            color: const Color(0xFF202A3B),
            fontSize: ResponsiveHelper.sp(dialogContext, 18),
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Tindakan ini tidak dapat dibatalkan.',
          style: TextStyle(
            color: const Color(0xFF788397),
            fontSize: ResponsiveHelper.sp(dialogContext, 14),
            height: 1.5,
          ),
        ),
        actionsPadding: EdgeInsets.fromLTRB(
          ResponsiveHelper.wp(dialogContext, 4),
          0,
          ResponsiveHelper.wp(dialogContext, 4),
          ResponsiveHelper.hp(dialogContext, 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              'Batal',
              style: TextStyle(
                fontSize: ResponsiveHelper.sp(dialogContext, 14),
              ),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC4654),
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveHelper.wp(dialogContext, 4),
                vertical: ResponsiveHelper.hp(dialogContext, 1.2),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  ResponsiveHelper.sp(dialogContext, 10),
                ),
              ),
            ),
            child: Text(
              'Hapus',
              style: TextStyle(
                fontSize: ResponsiveHelper.sp(dialogContext, 14),
              ),
            ),
          ),
        ],
      ),
    );
    if (!mounted || shouldDelete != true) return;

    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sesi berakhir. Silakan masuk lagi.')),
      );
      return;
    }
    final transactionId = widget.existing!['id']?.toString();
    if (transactionId == null || transactionId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transaksi tidak ditemukan. Muat ulang daftar.'),
        ),
      );
      return;
    }

    final originalTransaction = Map<String, dynamic>.from(widget.existing!)
      ..remove('categories');
    setState(() => _isDeleting = true);
    try {
      final deletedRows = await supabase
          .from('transactions')
          .delete()
          .eq('id', transactionId)
          .eq('user_id', user.id)
          .select('id')
          .timeout(const Duration(seconds: 20));

      if (deletedRows.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Transaksi tidak ditemukan. Muat ulang daftar.'),
            ),
          );
        }
        return;
      }
      if (mounted) {
        _discardConfirmed = true;
        Navigator.pop(context, TransactionDeleteResult(originalTransaction));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(DataErrorMapper.messageFor(error))),
        );
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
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
    final dateLabel = DateFormatter.formatLong(_transactionDate);
    final canSave = !_isSaving &&
        !_isDeleting &&
        !_isLoadingCategories &&
        _categoryLoadError == null &&
        _selectedCategoryId != null;

    return PopScope(
      canPop: (!_isDirty || _discardConfirmed) && !_isSaving && !_isDeleting,
      onPopInvokedWithResult: _onPopInvoked,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          title: Text(
            widget.existing == null ? 'Tambah Transaksi' : 'Ubah Transaksi',
            style: TextStyle(
              fontSize: ResponsiveHelper.sp(context, 18),
              fontWeight: FontWeight.w700,
              color: const Color(0xFF202A3B),
            ),
          ),
          centerTitle: false,
          titleSpacing: ResponsiveHelper.wp(context, 1),
          elevation: 0,
          scrolledUnderElevation: 0,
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
                        color:
                            _type == 'expense' ? _expenseColor : _incomeColor,
                      );
                    }
                    return const BorderSide(color: Color(0xFFDCE2EC));
                  }),
                  shape: WidgetStateProperty.all(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                          ResponsiveHelper.sp(context, 12)),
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
                      borderRadius: BorderRadius.circular(
                          ResponsiveHelper.sp(context, 12)),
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
              if (widget.existing != null) ...[
                SizedBox(height: ResponsiveHelper.hp(context, 2)),
                OutlinedButton(
                  onPressed:
                      _isSaving || _isDeleting ? null : _deleteTransaction,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _expenseColor,
                    side: BorderSide(
                      color: _expenseColor,
                      width: ResponsiveHelper.sp(context, 1),
                    ),
                    padding: EdgeInsets.symmetric(
                      vertical: ResponsiveHelper.hp(context, 1.8),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        ResponsiveHelper.sp(context, 12),
                      ),
                    ),
                  ),
                  child: Text(
                    _isDeleting ? 'Menghapus...' : 'Hapus transaksi',
                    style: TextStyle(
                      fontSize: ResponsiveHelper.sp(context, 14),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
