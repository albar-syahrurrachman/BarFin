import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../helpers/date_formatter.dart';
import '../helpers/app_notification.dart';
import '../helpers/data_error_mapper.dart';
import '../helpers/responsive_helper.dart';
import '../helpers/rupiah_input_formatter.dart';
import '../helpers/transaction_category_filter.dart';
import '../widgets/category_icon.dart';
import 'premium_screen.dart';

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
  String? _deletingCategoryId;
  bool _isDeleting = false;
  bool _showingDiscardDialog = false;
  bool _discardConfirmed = false;
  String? _receiptUrl;
  XFile? _receiptFile;
  final _picker = ImagePicker();

  bool get _isDirty {
    final existing = widget.existing;
    if (existing == null) {
      return _amountController.text.isNotEmpty ||
          _descriptionController.text.trim().isNotEmpty ||
          _selectedCategoryId != null ||
          _receiptFile != null;
    }
    final originalAmount = _formatAmount(existing['amount']);
    final originalDate = DateFormatter.parseDate(
      existing['transaction_date']?.toString(),
    );
    final originalReceiptUrl = existing['receipt_url']?.toString();
    return _type != existing['type'] ||
        _amountController.text != originalAmount ||
        _descriptionController.text != (existing['note']?.toString() ?? '') ||
        _selectedCategoryId != existing['category_id']?.toString() ||
        originalDate == null ||
        !_sameDate(_transactionDate, originalDate) ||
        _receiptFile != null ||
        _receiptUrl != originalReceiptUrl;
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
      _receiptUrl = existing['receipt_url']?.toString();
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
      String? currentUserId;
      try {
        currentUserId = Supabase.instance.client.auth.currentUser?.id;
      } catch (_) {
        currentUserId = null;
      }

      dynamic response;
      try {
        if (currentUserId != null) {
          response = await Supabase.instance.client
              .from('categories')
              .select('id, name, type, icon, user_id')
              .or('user_id.is.null,user_id.eq.$currentUserId')
              .order('name');
        } else {
          response = await Supabase.instance.client
              .from('categories')
              .select('id, name, type, icon, user_id')
              .filter('user_id', 'is', null)
              .order('name');
        }
      } catch (_) {
        response = await Supabase.instance.client
            .from('categories')
            .select('id, name, type, icon')
            .order('name');
      }
      if (!mounted) return;
      final rawList = List<Map<String, dynamic>>.from(response);
      final filteredList = rawList.where((category) {
        final categoryUserId = category['user_id']?.toString();
        return categoryUserId == null ||
            (currentUserId != null && categoryUserId == currentUserId);
      }).toList();

      setState(() {
        _categories = filteredList;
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

    final categoryId = _selectedCategoryId;
    if (categoryId == null) {
      AppNotification.showError(
        context,
        'Pilih kategori transaksi terlebih dahulu.',
      );
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) return;

    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    if (user == null) {
      AppNotification.showError(context, 'Sesi berakhir. Silakan masuk lagi.');
      return;
    }
    final amount = RupiahInputFormatter.parse(_amountController.text);
    final type = _type;
    final note = _descriptionController.text.trim();
    final transactionDate = _transactionDate;
    if (amount == null) {
      AppNotification.showError(
        context,
        'Nominal transaksi tidak boleh kosong.',
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      String? uploadedReceiptUrl = _receiptUrl;
      if (_receiptFile != null) {
        try {
          final bytes = await _receiptFile!.readAsBytes();
          final fileName = 'receipt_${DateTime.now().millisecondsSinceEpoch}.jpg';
          final path = '${user.id}/$fileName';
          final storage = supabase.storage.from('avatars');
          await storage.uploadBinary(
            path,
            bytes,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/jpeg',
            ),
          ).timeout(const Duration(seconds: 15));
          uploadedReceiptUrl = storage.getPublicUrl(path);

          // Update kuota receipt jika bukan pengguna premium (non-blocking)
          try {
            final isPremium = user.userMetadata?['is_premium'] == true;
            if (!isPremium) {
              final now = DateTime.now();
              final currentMonthKey =
                  '${now.year}-${now.month.toString().padLeft(2, '0')}';
              final lastMonthKey =
                  user.userMetadata?['receipt_month']?.toString();
              final currentCount = lastMonthKey == currentMonthKey
                  ? (user.userMetadata?['receipt_count'] as num?)?.toInt() ?? 0
                  : 0;
              await supabase.auth.updateUser(
                UserAttributes(
                  data: {
                    ...?user.userMetadata,
                    'receipt_month': currentMonthKey,
                    'receipt_count': currentCount + 1,
                  },
                ),
              );
            }
          } catch (metaError) {
            debugPrint('[ReceiptQuota] Update quota error: $metaError');
          }
        } catch (uploadError) {
          debugPrint('[ReceiptUpload] Upload error: $uploadError');
          if (mounted) {
            AppNotification.showError(
              context,
              'Gagal mengunggah foto struk. Periksa koneksi internet Anda.',
            );
          }
          return;
        }
      }

      final payload = <String, dynamic>{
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
      if (uploadedReceiptUrl != null && uploadedReceiptUrl.isNotEmpty) {
        payload['receipt_url'] = uploadedReceiptUrl;
      }

      if (widget.existing == null) {
        try {
          await supabase
              .from('transactions')
              .insert(payload)
              .timeout(const Duration(seconds: 20));
        } catch (insertError) {
          if (uploadedReceiptUrl != null &&
              insertError.toString().contains('receipt_url')) {
            payload.remove('receipt_url');
            payload['note'] = '$note\n[Struk: $uploadedReceiptUrl]'.trim();
            await supabase
                .from('transactions')
                .insert(payload)
                .timeout(const Duration(seconds: 20));
          } else {
            rethrow;
          }
        }
      } else {
        final transactionId = widget.existing!['id']?.toString();
        if (transactionId == null || transactionId.isEmpty) {
          if (mounted) {
            AppNotification.showError(
              context,
              'Transaksi tidak ditemukan. Muat ulang daftar.',
            );
          }
          return;
        }
        final updatePayload = <String, dynamic>{
          'amount': amount,
          'type': type,
          'note': note,
          'category_id': categoryId,
          'transaction_date': payload['transaction_date'],
        };
        if (uploadedReceiptUrl != null) {
          updatePayload['receipt_url'] = uploadedReceiptUrl;
        }
        try {
          final updatedRows = await supabase
              .from('transactions')
              .update(updatePayload)
              .eq('id', transactionId)
              .eq('user_id', user.id)
              .select()
              .timeout(const Duration(seconds: 20));
          if (updatedRows.isEmpty) {
            if (mounted) {
              AppNotification.showError(
                context,
                'Transaksi tidak ditemukan. Muat ulang daftar.',
              );
            }
            return;
          }
        } catch (updateError) {
          if (uploadedReceiptUrl != null &&
              updateError.toString().contains('receipt_url')) {
            updatePayload.remove('receipt_url');
            updatePayload['note'] = '$note\n[Struk: $uploadedReceiptUrl]'.trim();
            final updatedRows = await supabase
                .from('transactions')
                .update(updatePayload)
                .eq('id', transactionId)
                .eq('user_id', user.id)
                .select()
                .timeout(const Duration(seconds: 20));
            if (updatedRows.isEmpty) {
              if (mounted) {
                AppNotification.showError(
                  context,
                  'Transaksi tidak ditemukan. Muat ulang daftar.',
                );
              }
              return;
            }
          } else {
            rethrow;
          }
        }
      }

      if (mounted) {
        _discardConfirmed = true;
        Navigator.pop(context, true);
      }
    } catch (error) {
      if (mounted) {
        AppNotification.showError(context, DataErrorMapper.messageFor(error));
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
      AppNotification.showError(context, 'Sesi berakhir. Silakan masuk lagi.');
      return;
    }

    final transactionId = widget.existing!['id']?.toString();
    if (transactionId == null || transactionId.isEmpty) {
      AppNotification.showError(
        context,
        'Transaksi tidak ditemukan. Muat ulang daftar.',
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
          AppNotification.showError(
            context,
            'Transaksi tidak ditemukan. Muat ulang daftar.',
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
        AppNotification.showError(context, DataErrorMapper.messageFor(error));
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  Future<void> _deleteCustomCategory(
    Map<String, dynamic> category,
  ) async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    if (user == null) {
      AppNotification.showError(context, 'Sesi berakhir. Silakan masuk lagi.');
      return;
    }

    final categoryId = category['id']?.toString();
    final categoryName = category['name']?.toString() ?? '';
    if (categoryId == null ||
        categoryId.isEmpty ||
        category['user_id']?.toString() != user.id) {
      AppNotification.showError(context, 'Kategori tidak dapat dihapus.');
      return;
    }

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
          'Hapus Kategori?',
          style: TextStyle(
            color: const Color(0xFF202A3B),
            fontSize: ResponsiveHelper.sp(dialogContext, 18),
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          "Apakah Anda yakin ingin menghapus kategori '$categoryName'?",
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
              style:
                  TextStyle(fontSize: ResponsiveHelper.sp(dialogContext, 14)),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC4654),
              foregroundColor: Colors.white,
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
              style:
                  TextStyle(fontSize: ResponsiveHelper.sp(dialogContext, 14)),
            ),
          ),
        ],
      ),
    );
    if (!mounted || shouldDelete != true || _deletingCategoryId != null) {
      return;
    }

    setState(() => _deletingCategoryId = categoryId);
    try {
      final deletedRows = await supabase
          .from('categories')
          .delete()
          .eq('id', categoryId)
          .eq('user_id', user.id)
          .select('id')
          .timeout(const Duration(seconds: 20));

      if (deletedRows.isEmpty) {
        if (mounted) {
          AppNotification.showError(
            context,
            'Kategori tidak ditemukan atau tidak dapat dihapus.',
          );
        }
        return;
      }

      if (!mounted) return;
      setState(() {
        _categories.removeWhere(
          (item) => item['id']?.toString() == categoryId,
        );
        if (_selectedCategoryId == categoryId) {
          _selectedCategoryId = null;
        }
      });
      AppNotification.showSuccess(
        context,
        'Kategori "$categoryName" berhasil dihapus.',
      );
    } catch (error) {
      if (mounted) {
        final message = error is PostgrestException && error.code == '23503'
            ? 'Kategori ini masih digunakan oleh transaksi dan tidak dapat dihapus.'
            : DataErrorMapper.messageFor(error);
        AppNotification.showError(context, message);
      }
    } finally {
      if (mounted) setState(() => _deletingCategoryId = null);
    }
  }

  Future<void> _showUpgradeDialog(String title, String message) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            ResponsiveHelper.sp(dialogContext, 18),
          ),
        ),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(ResponsiveHelper.wp(dialogContext, 2)),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(
                  ResponsiveHelper.sp(dialogContext, 10),
                ),
              ),
              child: Icon(
                Icons.workspace_premium_rounded,
                color: _royalBlue,
                size: ResponsiveHelper.sp(dialogContext, 22),
              ),
            ),
            SizedBox(width: ResponsiveHelper.wp(dialogContext, 3)),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: const Color(0xFF202A3B),
                  fontSize: ResponsiveHelper.sp(dialogContext, 17),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          message,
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
          ResponsiveHelper.hp(dialogContext, 2),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Nanti Saja',
              style: TextStyle(
                color: const Color(0xFF64748B),
                fontSize: ResponsiveHelper.sp(dialogContext, 14),
              ),
            ),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PremiumScreen()),
              );
            },
            icon: const Icon(
              Icons.workspace_premium_rounded,
              size: 18,
              color: Colors.white,
            ),
            label: const Text('Beli Lisensi PRO'),
            style: FilledButton.styleFrom(
              backgroundColor: _royalBlue,
              foregroundColor: Colors.white,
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
          ),
        ],
      ),
    );
  }

  Future<void> _showAddCategorySheet() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      AppNotification.showError(context, 'Sesi berakhir. Silakan masuk lagi.');
      return;
    }
    final isPremium = user.userMetadata?['is_premium'] == true;
    final customCategories = _categories
        .where((c) => c['user_id'] != null && c['user_id'].toString() == user.id)
        .toList();

    if (!isPremium && customCategories.length >= 3) {
      await _showUpgradeDialog(
        'Batas Kategori Kustom (3/3)',
        'Akun gratis dapat membuat maksimal 3 kategori kustom buatan sendiri. Kategori kustom yang sudah dibuat tetap aktif selamanya.\n\nIngin membuat kategori kustom tanpa batasan?',
      );
      return;
    }

    final nameController = TextEditingController();
    var categoryType = _type;
    var selectedIconKey = 'restaurant';
    var isSubmitting = false;

    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(ResponsiveHelper.sp(context, 20)),
        ),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (dialogCtx, setSheetState) {
          final bottomInset = MediaQuery.of(dialogCtx).viewInsets.bottom;
          final navBarPadding = MediaQuery.of(dialogCtx).padding.bottom;
          return SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                ResponsiveHelper.wp(dialogCtx, 5),
                ResponsiveHelper.hp(dialogCtx, 2.5),
                ResponsiveHelper.wp(dialogCtx, 5),
                ResponsiveHelper.hp(dialogCtx, 2.5) +
                    bottomInset +
                    (bottomInset > 0 ? 0 : navBarPadding),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Tambah Kategori Baru',
                          style: TextStyle(
                            fontSize: ResponsiveHelper.sp(dialogCtx, 18),
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF202A3B),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: isSubmitting
                              ? null
                              : () => Navigator.pop(sheetContext),
                        ),
                      ],
                    ),
                    SizedBox(height: ResponsiveHelper.hp(dialogCtx, 1.5)),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'expense',
                          label: Text('Pengeluaran'),
                          icon: Icon(Icons.arrow_downward, size: 16),
                        ),
                        ButtonSegment(
                          value: 'income',
                          label: Text('Pemasukan'),
                          icon: Icon(Icons.arrow_upward, size: 16),
                        ),
                      ],
                      selected: {categoryType},
                      showSelectedIcon: false,
                      onSelectionChanged: (val) {
                        setSheetState(() => categoryType = val.first);
                      },
                    ),
                    SizedBox(height: ResponsiveHelper.hp(dialogCtx, 2)),
                    TextField(
                      controller: nameController,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: 'Nama Kategori',
                        hintText: 'Contoh: Kopi & Cafe, Servis Mobil',
                        prefixIcon: const Icon(Icons.label_outline_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            ResponsiveHelper.sp(dialogCtx, 12),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: ResponsiveHelper.hp(dialogCtx, 2)),
                    Text(
                      'Pilih Ikon Kategori',
                      style: TextStyle(
                        fontSize: ResponsiveHelper.sp(dialogCtx, 13),
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                    SizedBox(height: ResponsiveHelper.hp(dialogCtx, 1)),
                    SizedBox(
                      height: ResponsiveHelper.hp(dialogCtx, 7),
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: CategoryIcon.presetIcons.length,
                      separatorBuilder: (_, __) =>
                          SizedBox(width: ResponsiveHelper.wp(dialogCtx, 2.5)),
                        itemBuilder: (context, index) {
                          final item = CategoryIcon.presetIcons[index];
                          final isSelected = item['key'] == selectedIconKey;
                          return InkWell(
                            onTap: () => setSheetState(
                                () => selectedIconKey = item['key'] as String),
                            borderRadius: BorderRadius.circular(
                              ResponsiveHelper.sp(dialogCtx, 12),
                            ),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: EdgeInsets.all(
                                  ResponsiveHelper.wp(dialogCtx, 2.8)),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFF3B82F6)
                                        .withValues(alpha: 0.15)
                                    : const Color(0xFFF1F5F9),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF3B82F6)
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Icon(
                                item['icon'] as IconData,
                                size: ResponsiveHelper.sp(dialogCtx, 22),
                                color: isSelected
                                    ? const Color(0xFF3B82F6)
                                    : item['color'] as Color,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(height: ResponsiveHelper.hp(dialogCtx, 3)),
                    FilledButton(
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              final name = nameController.text.trim();
                              if (name.isEmpty) {
                                AppNotification.showWarning(
                                  dialogCtx,
                                  'Nama kategori wajib diisi.',
                                );
                                return;
                              }
                              setSheetState(() => isSubmitting = true);
                              try {
                                final supabase = Supabase.instance.client;
                                final inserted = await supabase
                                    .from('categories')
                                    .insert({
                                      'name': name,
                                      'type': categoryType,
                                      'icon': selectedIconKey,
                                      'user_id': user.id,
                                    })
                                    .select()
                                    .timeout(const Duration(seconds: 15));

                                if (sheetContext.mounted) {
                                  Navigator.pop(sheetContext);
                                }
                                if (!mounted) return;
                                AppNotification.showSuccess(
                                  context,
                                  'Kategori "$name" berhasil ditambahkan!',
                                );
                                await _loadCategories();
                                if (inserted.isNotEmpty) {
                                  final newId =
                                      inserted.first['id']?.toString();
                                  if (mounted) {
                                    setState(() {
                                      _type = categoryType;
                                      _selectedCategoryId = newId;
                                    });
                                  }
                                }
                              } catch (error) {
                                if (mounted) {
                                  AppNotification.showError(
                                    context,
                                    DataErrorMapper.messageFor(error),
                                  );
                                }
                              } finally {
                                if (mounted) {
                                  setSheetState(() => isSubmitting = false);
                                }
                              }
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF3B82F6),
                        padding: EdgeInsets.symmetric(
                          vertical: ResponsiveHelper.hp(dialogCtx, 1.8),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            ResponsiveHelper.sp(dialogCtx, 12),
                          ),
                        ),
                      ),
                      child: isSubmitting
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Simpan Kategori',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _pickReceiptImage() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      AppNotification.showError(context, 'Sesi berakhir. Silakan masuk lagi.');
      return;
    }
    final isPremium = user.userMetadata?['is_premium'] == true;
    if (!isPremium) {
      final now = DateTime.now();
      final currentMonthKey =
          '${now.year}-${now.month.toString().padLeft(2, '0')}';
      final lastMonthKey = user.userMetadata?['receipt_month']?.toString();
      final currentCount = lastMonthKey == currentMonthKey
          ? (user.userMetadata?['receipt_count'] as num?)?.toInt() ?? 0
          : 0;
      if (currentCount >= 3) {
        await _showUpgradeDialog(
          'Kuota Foto Struk Habis (3/3)',
          'Kamu telah menggunakan kuota 3x upload foto bukti struk gratis bulan ini. Kuota akan direset otomatis pada awal bulan depan.\n\nIngin menyimpan foto bukti transaksi di cloud tanpa batasan?',
        );
        return;
      }
    }

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(ResponsiveHelper.sp(context, 18)),
        ),
      ),
      builder: (bottomSheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: ResponsiveHelper.hp(context, 2),
            horizontal: ResponsiveHelper.wp(context, 4),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Ambil Foto Bukti Struk',
                style: TextStyle(
                  fontSize: ResponsiveHelper.sp(context, 16),
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF202A3B),
                ),
              ),
              SizedBox(height: ResponsiveHelper.hp(context, 2)),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_rounded,
                  color: Color(0xFF3B82F6),
                ),
                title: const Text('Kamera Foto Langsung'),
                onTap: () =>
                    Navigator.pop(bottomSheetContext, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_rounded,
                  color: Color(0xFF3B82F6),
                ),
                title: const Text('Pilih dari Galeri HP'),
                onTap: () =>
                    Navigator.pop(bottomSheetContext, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );

    if (source == null) return;
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: 80,
      );
      if (picked != null && mounted) {
        setState(() {
          _receiptFile = picked;
          _receiptUrl = null;
        });
      }
    } catch (_) {
      if (mounted) {
        AppNotification.showError(
          context,
          'Gagal mengambil gambar. Periksa izin kamera / galeri.',
        );
      }
    }
  }

  void _viewReceiptFullscreen({String? url, String? filePath}) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: filePath != null
                    ? Image.file(File(filePath), fit: BoxFit.contain)
                    : Image.network(
                        url!,
                        fit: BoxFit.contain,
                        loadingBuilder: (_, child, progress) {
                          if (progress == null) return child;
                          return const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          );
                        },
                        errorBuilder: (_, __, ___) => const Center(
                          child: Text(
                            'Gagal memuat foto bukti',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
              ),
            ),
            Positioned(
              top: MediaQuery.of(dialogContext).padding.top + 8,
              right: 16,
              child: IconButton(
                icon: const Icon(
                  Icons.close_rounded,
                  color: Colors.white,
                  size: 30,
                ),
                onPressed: () => Navigator.pop(dialogContext),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReceiptSection(BuildContext context) {
    if (_receiptFile != null ||
        (_receiptUrl != null && _receiptUrl!.isNotEmpty)) {
      final hasLocal = _receiptFile != null;
      return InkWell(
        onTap: () {
          if (hasLocal) {
            _viewReceiptFullscreen(filePath: _receiptFile!.path);
          } else {
            _viewReceiptFullscreen(url: _receiptUrl);
          }
        },
        borderRadius: BorderRadius.circular(ResponsiveHelper.sp(context, 12)),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: 'Bukti Struk Terlampir',
            prefixIcon: const Icon(
              Icons.receipt_long_rounded,
              color: Color(0xFF3B82F6),
            ),
            suffixIcon: IconButton(
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: Color(0xFFEF4444),
              ),
              tooltip: 'Hapus bukti struk',
              onPressed: () {
                setState(() {
                  _receiptFile = null;
                  _receiptUrl = null;
                });
              },
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  hasLocal
                      ? '1 Foto struk dipilih (Ketuk untuk pratinjau)'
                      : 'Struk tersimpan di cloud (Ketuk untuk pratinjau)',
                  style: TextStyle(
                    color: const Color(0xFF1E293B),
                    fontSize: ResponsiveHelper.sp(context, 13),
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return InkWell(
      onTap: _pickReceiptImage,
      borderRadius: BorderRadius.circular(ResponsiveHelper.sp(context, 12)),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Bukti Struk (Opsional)',
          prefixIcon: Icon(Icons.receipt_long_outlined),
          suffixIcon: Icon(Icons.add_a_photo_outlined),
        ),
        child: Text(
          'Ketuk untuk lampirkan struk / foto',
          style: TextStyle(
            color: const Color(0xFF647084),
            fontSize: ResponsiveHelper.sp(context, 13),
          ),
        ),
      ),
    );
  }

  Widget _categoryField(BuildContext context) {
    if (_isLoadingCategories) {
      return InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Kategori',
          prefixIcon: Icon(Icons.grid_view_rounded),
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
          prefixIcon: Icon(Icons.grid_view_rounded),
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
    String? currentUserId;
    try {
      currentUserId = Supabase.instance.client.auth.currentUser?.id;
    } catch (_) {
      currentUserId = null;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: DropdownButtonFormField<String>(
            key: ValueKey('$_type-$_selectedCategoryId'),
            initialValue: _selectedCategoryId,
            isExpanded: true,
            validator: (value) => value == null || value.isEmpty
                ? 'Kategori wajib dipilih'
                : null,
            decoration: const InputDecoration(
              labelText: 'Kategori',
              prefixIcon: Icon(Icons.grid_view_rounded),
            ),
            items: categories.isEmpty
                ? [
                    const DropdownMenuItem<String>(
                      value: null,
                      enabled: false,
                      child: Text('Belum ada kategori untuk jenis ini'),
                    )
                  ]
                : categories
                    .map(
                    (category) {
                      final isCustom = category['user_id'] != null &&
                          category['user_id'].toString() == currentUserId;
                      final categoryName = category['name']?.toString() ?? '';
                      return DropdownMenuItem<String>(
                        value: category['id']?.toString(),
                        child: Row(
                          children: [
                            CategoryIcon(
                              category: category['name']?.toString() ?? '',
                              iconName: isCustom ? category['icon']?.toString() : null,
                              size: ResponsiveHelper.sp(context, 20),
                            ),
                            SizedBox(width: ResponsiveHelper.wp(context, 2.5)),
                            Expanded(
                              child: Text(
                                category['name']?.toString() ?? '',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isCustom)
                              IconButton(
                                onPressed: _deletingCategoryId == null
                                    ? () {
                                        Navigator.of(context).pop();
                                        _deleteCustomCategory(category);
                                      }
                                    : null,
                                tooltip: 'Hapus kategori $categoryName',
                                visualDensity: VisualDensity.compact,
                                constraints: const BoxConstraints(
                                  minWidth: 36,
                                  minHeight: 36,
                                ),
                                padding: EdgeInsets.zero,
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  size: ResponsiveHelper.sp(context, 19),
                                  color: const Color(0xFFDC4654),
                                ),
                              ),
                            if (isCustom)
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal:
                                        ResponsiveHelper.wp(context, 1.8),
                                    vertical:
                                        ResponsiveHelper.hp(context, 0.2),
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'Kustom',
                                  style: TextStyle(
                                    fontSize: ResponsiveHelper.sp(context, 10),
                                    color: const Color(0xFF3B82F6),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ).toList(),
            onChanged: (categoryId) {
              setState(() => _selectedCategoryId = categoryId);
            },
          ),
        ),
        SizedBox(width: ResponsiveHelper.wp(context, 2)),
        IconButton.filledTonal(
          onPressed: _showAddCategorySheet,
          tooltip: 'Tambah Kategori Baru',
          icon: const Icon(Icons.add_rounded),
          style: IconButton.styleFrom(
            backgroundColor: const Color(0xFFEFF6FF),
            foregroundColor: const Color(0xFF3B82F6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                ResponsiveHelper.sp(context, 12),
              ),
              side: const BorderSide(color: Color(0xFFBFDBFE)),
            ),
            padding: EdgeInsets.all(ResponsiveHelper.wp(context, 3.2)),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormatter.formatLong(_transactionDate);
    final canSave = !_isSaving &&
        !_isDeleting &&
        !_isLoadingCategories &&
        _categoryLoadError == null;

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
              color: Colors.white,
            ),
          ),
          centerTitle: false,
          titleSpacing: ResponsiveHelper.wp(context, 1),
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: const Color(0xFF3B82F6),
          foregroundColor: Colors.white,
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(ResponsiveHelper.wp(context, 4.3)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                SizedBox(height: ResponsiveHelper.hp(context, 2)),
                _buildReceiptSection(context),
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
                      borderRadius: BorderRadius.circular(
                          ResponsiveHelper.sp(context, 12)),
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
                              SizedBox(
                                  width: ResponsiveHelper.wp(context, 2.4)),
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
      ),
    );
  }
}
