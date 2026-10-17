import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:albarfin_ai/helpers/auth_error_mapper.dart';
import 'package:albarfin_ai/helpers/data_error_mapper.dart';
import 'package:albarfin_ai/helpers/date_formatter.dart';
import 'package:albarfin_ai/helpers/responsive_helper.dart';

import '../services/excel_service.dart';
import 'add_transaction_screen.dart';

const _royalBlue = Color(0xFF3B82F6);
const _electricIndigo = Color(0xFF4F46E5);
const _teal = Color(0xFF10B981);
const _surface = Color(0xFFF8FAFC);
const _incomeColor = Color(0xFF10B981);
const _expenseColor = Color(0xFFEF4444);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _supabase = Supabase.instance.client;
  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  List<Map<String, dynamic>> _transactions = [];
  bool _isLoading = true;
  String? _loadError;
  bool _isSigningOut = false;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _fetchTransactions();
  }

  Future<void> _fetchTransactions() async {
    if (mounted) {
      setState(() {
        _isLoading = _transactions.isEmpty;
        _loadError = null;
      });
    }
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        throw StateError('No authenticated user is available.');
      }
      final response = await _supabase
          .from('transactions')
          .select('*, categories(name)')
          .eq('user_id', userId)
          .order('transaction_date', ascending: false)
          .order('created_at', ascending: false)
          .timeout(const Duration(seconds: 20));

      if (!mounted) return;
      setState(() {
        _transactions = List<Map<String, dynamic>>.from(response);
        _loadError = null;
      });
    } catch (error) {
      if (mounted) {
        final message = DataErrorMapper.messageFor(error);
        if (_transactions.isEmpty) {
          setState(() => _loadError = message);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message)),
          );
        }
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _exportData() async {
    if (_transactions.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak ada data transaksi untuk diexport'),
          ),
        );
      }
      return;
    }

    try {
      final path = await ExcelService.exportToExcel(_transactions);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('File Excel berhasil disimpan di: $path')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(DataErrorMapper.messageFor(error))),
        );
      }
    }
  }

  Future<void> _signOut() async {
    if (_isSigningOut) return;

    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            ResponsiveHelper.sp(dialogContext, 18),
          ),
        ),
        title: Text(
          'Keluar dari akun?',
          style: TextStyle(
            color: const Color(0xFF202A3B),
            fontSize: ResponsiveHelper.sp(dialogContext, 18),
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Kamu perlu masuk lagi untuk mengakses BarFin.',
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
              backgroundColor: _royalBlue,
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
              'Keluar',
              style:
                  TextStyle(fontSize: ResponsiveHelper.sp(dialogContext, 14)),
            ),
          ),
        ],
      ),
    );

    if (!mounted || shouldSignOut != true) return;
    setState(() => _isSigningOut = true);

    try {
      await _supabase.auth.signOut(scope: SignOutScope.local);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AuthErrorMapper.messageFor(error))),
        );
      }
    } finally {
      if (mounted) setState(() => _isSigningOut = false);
    }
  }

  int? _amountOf(Map<String, dynamic> transaction) {
    final amount = transaction['amount'];
    if (amount is int) return amount;
    if (amount is num && amount.isFinite && amount % 1 == 0) {
      return amount.toInt();
    }
    if (amount is String) {
      final parsedInt = int.tryParse(amount);
      if (parsedInt != null) return parsedInt;
      final parsedNum = num.tryParse(amount);
      if (parsedNum != null && parsedNum.isFinite && parsedNum % 1 == 0) {
        return parsedNum.toInt();
      }
    }
    debugPrint('Skipping transaction with invalid amount: $amount');
    return null;
  }

  int _totalForType(String type) {
    var total = 0;
    for (final transaction in _transactions) {
      if (transaction['type'] != type) continue;
      final amount = _amountOf(transaction);
      if (amount != null) total += amount;
    }
    return total;
  }

  String _formatDate(dynamic value) {
    final date = DateFormatter.parseDate(value?.toString());
    if (date == null) return 'Tanggal tidak tersedia';
    return DateFormatter.formatShort(date);
  }

  Future<void> _openTransaction(
    Map<String, dynamic> transaction,
  ) async {
    final result = await Navigator.push<Object?>(
      context,
      MaterialPageRoute(
        builder: (context) => AddTransactionScreen(existing: transaction),
      ),
    );
    if (!mounted || result == null) return;
    await _fetchTransactions();
    if (!mounted || result is! TransactionDeleteResult) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Transaksi dihapus'),
        duration: const Duration(seconds: 6),
        action: SnackBarAction(
          label: 'Urungkan',
          onPressed: () {
            if (mounted) _undoDeletedTransaction(result.transaction);
          },
        ),
      ),
    );
  }

  Future<void> _undoDeletedTransaction(
    Map<String, dynamic> transaction,
  ) async {
    try {
      await _supabase
          .from('transactions')
          .insert(transaction)
          .timeout(const Duration(seconds: 20));
      if (mounted) await _fetchTransactions();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(DataErrorMapper.messageFor(error))),
        );
      }
    }
  }

  IconData _categoryIcon(String category) {
    final normalized = category.toLowerCase();
    if (normalized.contains('makanan')) return Icons.restaurant;
    if (normalized.contains('transportasi')) return Icons.directions_car;
    if (normalized.contains('belanja')) return Icons.shopping_bag;
    if (normalized.contains('tagihan')) return Icons.receipt_long;
    if (normalized.contains('hiburan')) return Icons.movie;
    return Icons.category;
  }

  Color _categoryColor(String category) {
    final normalized = category.toLowerCase();
    if (normalized.contains('makanan')) return const Color(0xFFE18A37);
    if (normalized.contains('transportasi')) return const Color(0xFF3977C3);
    if (normalized.contains('belanja')) return const Color(0xFFB34878);
    if (normalized.contains('tagihan')) return const Color(0xFF7658B6);
    if (normalized.contains('hiburan')) return _teal;
    return _teal;
  }

  Widget _summaryMetric(
    BuildContext context,
    String label,
    num amount,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: const Color(0xFF697386),
            fontSize: ResponsiveHelper.sp(context, 12),
          ),
        ),
        SizedBox(height: ResponsiveHelper.hp(context, 0.6)),
        Text(
          _currencyFormat.format(amount),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontSize: ResponsiveHelper.sp(context, 14),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _summaryHeader(BuildContext context) {
    final income = _totalForType('income');
    final expenses = _totalForType('expense');

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        ResponsiveHelper.wp(context, 5.3),
        ResponsiveHelper.statusBarHeight(context) +
            ResponsiveHelper.hp(context, 2),
        ResponsiveHelper.wp(context, 5.3),
        ResponsiveHelper.hp(context, 3),
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_royalBlue, _electricIndigo],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: ResponsiveHelper.wp(context, 10).clamp(36.0, 44.0),
                height: ResponsiveHelper.wp(context, 10).clamp(36.0, 44.0),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(
                    ResponsiveHelper.sp(context, 8),
                  ),
                ),
                child: Icon(
                  Icons.account_balance_wallet,
                  color: Colors.white,
                  size: ResponsiveHelper.sp(context, 21),
                ),
              ),
              SizedBox(width: ResponsiveHelper.wp(context, 2.7)),
              Expanded(
                child: Text(
                  'BarFin',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: ResponsiveHelper.sp(context, 21),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Export Excel',
                onPressed: _exportData,
                style: IconButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.white.withValues(alpha: 0.14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      ResponsiveHelper.sp(context, 8),
                    ),
                  ),
                ),
                icon: Icon(
                  Icons.file_download_outlined,
                  size: ResponsiveHelper.sp(context, 22),
                ),
              ),
            ],
          ),
          SizedBox(height: ResponsiveHelper.hp(context, 2.5)),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(ResponsiveHelper.wp(context, 4.8)),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1E3A8A).withValues(alpha: 0.13),
                  blurRadius: ResponsiveHelper.sp(context, 24),
                  offset: Offset(0, ResponsiveHelper.hp(context, 1.25)),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Saldo',
                  style: TextStyle(
                    color: const Color(0xFF697386),
                    fontSize: ResponsiveHelper.sp(context, 13),
                  ),
                ),
                SizedBox(height: ResponsiveHelper.hp(context, 0.5)),
                Text(
                  _currencyFormat.format(income - expenses),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFF202A3B),
                    fontSize: ResponsiveHelper.sp(context, 28),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: ResponsiveHelper.hp(context, 1.9),
                  ),
                  child: const Divider(height: 1, color: Color(0xFFE8ECF2)),
                ),
                Row(
                  children: [
                    Expanded(
                      child: _summaryMetric(
                        context,
                        'Pemasukan',
                        income,
                        _incomeColor,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: ResponsiveHelper.hp(context, 4.25),
                      color: const Color(0xFFE8ECF2),
                    ),
                    SizedBox(width: ResponsiveHelper.wp(context, 3.7)),
                    Expanded(
                      child: _summaryMetric(
                        context,
                        'Pengeluaran',
                        expenses,
                        _expenseColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _transactionItem(
    BuildContext context,
    Map<String, dynamic> transaction,
  ) {
    final isExpense = transaction['type'] == 'expense';
    final amount = _amountOf(transaction);
    final category =
        transaction['categories']?['name']?.toString() ?? 'Lainnya';
    final categoryColor = _categoryColor(category);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius:
            BorderRadius.circular(ResponsiveHelper.sp(context, 16)),
        onTap: () => _openTransaction(transaction),
        child: Container(
          margin: EdgeInsets.only(bottom: ResponsiveHelper.hp(context, 1.25)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE8EDF5)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1E3A8A).withValues(alpha: 0.045),
                blurRadius: ResponsiveHelper.sp(context, 14),
                offset: Offset(0, ResponsiveHelper.hp(context, 0.6)),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveHelper.wp(context, 3.2),
              vertical: ResponsiveHelper.hp(context, 1.6),
            ),
            child: Row(
          children: [
            Container(
              width: ResponsiveHelper.wp(context, 11.7)
                  .clamp(42.0, 54.0)
                  .toDouble(),
              height: ResponsiveHelper.wp(context, 11.7)
                  .clamp(42.0, 54.0)
                  .toDouble(),
              decoration: BoxDecoration(
                color: categoryColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _categoryIcon(category),
                color: categoryColor,
                size: ResponsiveHelper.sp(context, 21),
              ),
            ),
            SizedBox(width: ResponsiveHelper.wp(context, 3.2)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction['note']?.toString().trim().isNotEmpty == true
                        ? transaction['note'].toString()
                        : 'Tanpa Catatan',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: const Color(0xFF202A3B),
                      fontWeight: FontWeight.w600,
                      fontSize: ResponsiveHelper.sp(context, 14),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.hp(context, 0.5)),
                  Text(
                    '$category  ·  ${_formatDate(transaction['transaction_date'])}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: const Color(0xFF788397),
                      fontSize: ResponsiveHelper.sp(context, 12),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: ResponsiveHelper.wp(context, 2.1)),
            Text(
              amount == null
                  ? 'Nominal tidak valid'
                  : '${isExpense ? '−' : '+'}${_currencyFormat.format(amount)}',
              maxLines: 1,
              style: TextStyle(
                color: isExpense ? _expenseColor : _incomeColor,
                fontWeight: FontWeight.w700,
                fontSize: ResponsiveHelper.sp(context, 13),
              ),
            ),
          ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width:
              ResponsiveHelper.wp(context, 21.3).clamp(72.0, 92.0).toDouble(),
          height:
              ResponsiveHelper.wp(context, 21.3).clamp(72.0, 92.0).toDouble(),
          decoration: BoxDecoration(
            color: _teal.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(
            Icons.receipt_long,
            color: _teal,
            size: ResponsiveHelper.sp(context, 38),
          ),
        ),
        SizedBox(height: ResponsiveHelper.hp(context, 1.75)),
        Text(
          'Belum ada transaksi',
          style: TextStyle(
            color: const Color(0xFF4B5565),
            fontSize: ResponsiveHelper.sp(context, 15),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _copyrightFooter(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        ResponsiveHelper.wp(context, 4.3),
        ResponsiveHelper.hp(context, 2.25),
        ResponsiveHelper.wp(context, 4.3),
        ResponsiveHelper.hp(context, 2.5),
      ),
      child: Text(
        '© 2026 BarFin • Created by Albar Syahrurrachman',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: const Color(0xFF94A3B8),
          fontSize: ResponsiveHelper.sp(context, 11),
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }

  Widget _homeTab(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: ResponsiveHelper.maxContentWidth(context),
        ),
        child: RefreshIndicator(
          onRefresh: _fetchTransactions,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _summaryHeader(context)),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  ResponsiveHelper.wp(context, 4.8),
                  ResponsiveHelper.hp(context, 2.75),
                  ResponsiveHelper.wp(context, 4.8),
                  ResponsiveHelper.hp(context, 1.25),
                ),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Transaksi',
                          style: TextStyle(
                            color: const Color(0xFF202A3B),
                            fontSize: ResponsiveHelper.sp(context, 18),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '${_transactions.length} catatan',
                        style: TextStyle(
                          color: const Color(0xFF788397),
                          fontSize: ResponsiveHelper.sp(context, 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_isLoading)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
                    children: [
                      const Expanded(
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      _copyrightFooter(context),
                    ],
                  ),
                )
              else if (_transactions.isEmpty && _loadError != null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: ResponsiveHelper.wp(context, 6),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _loadError!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: const Color(0xFF4B5565),
                                    fontSize: ResponsiveHelper.sp(context, 14),
                                  ),
                                ),
                                SizedBox(
                                  height: ResponsiveHelper.hp(context, 1.5),
                                ),
                                FilledButton(
                                  onPressed: _fetchTransactions,
                                  child: const Text('Coba lagi'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      _copyrightFooter(context),
                    ],
                  ),
                )
              else if (_transactions.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
                    children: [
                      Expanded(child: Center(child: _emptyState(context))),
                      _copyrightFooter(context),
                    ],
                  ),
                )
              else ...[
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    ResponsiveHelper.wp(context, 4.8),
                    ResponsiveHelper.hp(context, 0.25),
                    ResponsiveHelper.wp(context, 4.8),
                    ResponsiveHelper.hp(context, 13),
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) =>
                          _transactionItem(context, _transactions[index]),
                      childCount: _transactions.length,
                    ),
                  ),
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: _copyrightFooter(context),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _profileName(User? user) {
    final metadata = user?.userMetadata;
    for (final key in ['full_name', 'name']) {
      final name = metadata?[key]?.toString().trim();
      if (name != null && name.isNotEmpty) return name;
    }
    final emailName = user?.email?.split('@').first.trim();
    return emailName == null || emailName.isEmpty ? 'Pengguna' : emailName;
  }

  Widget _profileDetail(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding:
          EdgeInsets.symmetric(vertical: ResponsiveHelper.hp(context, 1.5)),
      child: Row(
        children: [
          Icon(icon, color: _royalBlue, size: ResponsiveHelper.sp(context, 20)),
          SizedBox(width: ResponsiveHelper.wp(context, 3.2)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: const Color(0xFF788397),
                    fontSize: ResponsiveHelper.sp(context, 12),
                  ),
                ),
                SizedBox(height: ResponsiveHelper.hp(context, 0.4)),
                Text(
                  value,
                  style: TextStyle(
                    color: const Color(0xFF202A3B),
                    fontSize: ResponsiveHelper.sp(context, 14),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileTab(BuildContext context) {
    final user = _supabase.auth.currentUser;
    final name = _profileName(user);
    final initial = name.substring(0, 1).toUpperCase();

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: ResponsiveHelper.maxContentWidth(context),
          ),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              ResponsiveHelper.wp(context, 5.3),
              ResponsiveHelper.hp(context, 3.25),
              ResponsiveHelper.wp(context, 5.3),
              ResponsiveHelper.hp(context, 4),
            ),
            children: [
              Text(
                'Profil',
                style: TextStyle(
                  color: const Color(0xFF202A3B),
                  fontSize: ResponsiveHelper.sp(context, 24),
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: ResponsiveHelper.hp(context, 0.6)),
              Text(
                'Informasi akun BarFin kamu',
                style: TextStyle(
                  color: const Color(0xFF788397),
                  fontSize: ResponsiveHelper.sp(context, 14),
                ),
              ),
              SizedBox(height: ResponsiveHelper.hp(context, 2.75)),
              Container(
                padding: EdgeInsets.all(ResponsiveHelper.wp(context, 5.3)),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE8EDF5)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1E3A8A).withValues(alpha: 0.06),
                      blurRadius: ResponsiveHelper.sp(context, 18),
                      offset: Offset(0, ResponsiveHelper.hp(context, 0.9)),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: ResponsiveHelper.wp(context, 16.5)
                          .clamp(60.0, 76.0)
                          .toDouble(),
                      height: ResponsiveHelper.wp(context, 16.5)
                          .clamp(60.0, 76.0)
                          .toDouble(),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [_royalBlue, _electricIndigo],
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        initial,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: ResponsiveHelper.sp(context, 25),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(width: ResponsiveHelper.wp(context, 4.3)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: const Color(0xFF202A3B),
                              fontSize: ResponsiveHelper.sp(context, 18),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: ResponsiveHelper.hp(context, 0.6)),
                          Text(
                            user?.email ?? 'Email tidak tersedia',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: const Color(0xFF788397),
                              fontSize: ResponsiveHelper.sp(context, 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: ResponsiveHelper.hp(context, 3.25)),
              Text(
                'DETAIL AKUN',
                style: TextStyle(
                  color: const Color(0xFF788397),
                  fontSize: ResponsiveHelper.sp(context, 11),
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: ResponsiveHelper.hp(context, 1.25)),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveHelper.wp(context, 4.3),
                  vertical: ResponsiveHelper.hp(context, 0.5),
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE8EDF5)),
                ),
                child: _profileDetail(
                  context,
                  Icons.mail_outline,
                  'Alamat email',
                  user?.email ?? 'Tidak tersedia',
                ),
              ),
              SizedBox(height: ResponsiveHelper.hp(context, 3)),
              OutlinedButton.icon(
                onPressed: _isSigningOut ? null : _signOut,
                icon: _isSigningOut
                    ? SizedBox.square(
                        dimension: ResponsiveHelper.sp(context, 18),
                        child: CircularProgressIndicator(
                          strokeWidth: ResponsiveHelper.sp(context, 2),
                        ),
                      )
                    : Icon(Icons.logout_rounded,
                        size: ResponsiveHelper.sp(context, 18)),
                label: Text(
                  _isSigningOut ? 'Keluar...' : 'Logout',
                  style: TextStyle(fontSize: ResponsiveHelper.sp(context, 14)),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFDC4654),
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFFF2C9CD)),
                  padding: EdgeInsets.symmetric(
                    vertical: ResponsiveHelper.hp(context, 1.9),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      ResponsiveHelper.sp(context, 12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final overlayStyle = _selectedTab == 0
        ? SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
          )
        : SystemUiOverlayStyle.dark.copyWith(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: _surface,
        body: IndexedStack(
          index: _selectedTab,
          children: [
            _homeTab(context),
            _profileTab(context),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedTab,
          onTap: (index) => setState(() => _selectedTab = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: _royalBlue,
          unselectedItemColor: const Color(0xFF94A3B8),
          selectedFontSize: ResponsiveHelper.sp(context, 12),
          unselectedFontSize: ResponsiveHelper.sp(context, 12),
          elevation: ResponsiveHelper.sp(context, 12),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
        floatingActionButton: _selectedTab == 0
            ? Semantics(
                button: true,
                label: 'Tambah Transaksi',
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_royalBlue, _electricIndigo],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(
                      ResponsiveHelper.sp(context, 16),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _electricIndigo.withValues(alpha: 0.28),
                        blurRadius: ResponsiveHelper.sp(context, 16),
                        offset: Offset(0, ResponsiveHelper.hp(context, 0.9)),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(
                        ResponsiveHelper.sp(context, 16),
                      ),
                      onTap: () async {
                        final saved = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AddTransactionScreen(),
                          ),
                        );
                        if (saved == true) _fetchTransactions();
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: ResponsiveHelper.wp(context, 5.3),
                          vertical: ResponsiveHelper.hp(context, 2),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.add,
                              color: Colors.white,
                              size: ResponsiveHelper.sp(context, 20),
                            ),
                            SizedBox(width: ResponsiveHelper.wp(context, 2.4)),
                            Text(
                              'Tambah Transaksi',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: ResponsiveHelper.sp(context, 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }
}
