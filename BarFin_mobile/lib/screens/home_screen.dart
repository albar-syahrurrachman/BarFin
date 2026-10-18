import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:albarfin_ai/constants/support_contact.dart';
import 'package:albarfin_ai/helpers/app_notification.dart';
import 'package:albarfin_ai/helpers/auth_error_mapper.dart';
import 'package:albarfin_ai/helpers/data_error_mapper.dart';
import 'package:albarfin_ai/helpers/date_formatter.dart';
import 'package:albarfin_ai/helpers/password_validator.dart';
import 'package:albarfin_ai/helpers/responsive_helper.dart';
import 'package:albarfin_ai/helpers/app_version_helper.dart';

import '../services/excel_service.dart';
import '../widgets/category_icon.dart';
import '../widgets/announcement_dialog.dart';
import 'about_screen.dart';
import 'add_transaction_screen.dart';
import 'crop_avatar_screen.dart';
import 'privacy_policy_screen.dart';
import 'premium_screen.dart';
import 'terms_license_screen.dart';

const _royalBlue = Color(0xFF3B82F6);
const _electricIndigo = Color(0xFF4F46E5);
const _teal = Color(0xFF10B981);
const _surface = Color(0xFFF8FAFC);
const _incomeColor = Color(0xFF10B981);
const _expenseColor = Color(0xFFEF4444);

class _DailyTransactionGroup {
  _DailyTransactionGroup(this.date);

  final DateTime? date;
  final List<Map<String, dynamic>> transactions = [];
}

enum _AvatarOption { camera, gallery, remove }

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
  DateTime _selectedMonth = DateFormatter.startOfMonth(DateTime.now());
  bool _isCustomDateRange = false;
  DateTimeRange? _customDateRange;
  int _allTimeIncome = 0;
  int _allTimeExpenses = 0;
  int _fetchGeneration = 0;
  bool _isLoading = true;
  String? _loadError;
  bool _isSigningOut = false;
  int _selectedTab = 0;
  List<Map<String, dynamic>> _announcements = [];

  @override
  void initState() {
    super.initState();
    _fetchTransactions();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAnnouncements());
  }

  Future<void> _loadAnnouncements({bool showLatest = true}) async {
    try {
      final response = await _supabase
          .from('app_announcements')
          .select(
            'id, title, message, type, action_url, action_label, created_at',
          )
          .eq('is_active', true)
          .order('created_at', ascending: false);
      final announcements = List<Map<String, dynamic>>.from(response);
      final preferences = await SharedPreferences.getInstance();
      final lastSeenId = preferences.getString('last_seen_announcement_id');
      if (!mounted) return;
      setState(() {
        _announcements = announcements;
      });

      if (showLatest &&
          announcements.isNotEmpty &&
          announcements.first['id']?.toString() != lastSeenId) {
        await _showAnnouncementDialog(announcements.first);
      }
    } catch (error) {
      if (mounted) {
        AppNotification.showError(
          context,
          'Gagal memuat pengumuman: ${error.toString()}',
        );
      }
    }
  }

  Future<void> _showAnnouncementDialog(
    Map<String, dynamic> announcement,
  ) async {
    final announcementId = announcement['id']?.toString();
    if (announcementId == null || announcementId.isEmpty) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => AnnouncementDialog(
        announcement: announcement,
        onLaunchAction: _launchAnnouncementUrl,
      ),
    );
    if (!mounted) return;
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        'last_seen_announcement_id',
        announcementId,
      );
    } catch (error) {
      if (mounted) {
        AppNotification.showError(
          context,
          'Gagal menyimpan status pengumuman: ${error.toString()}',
        );
      }
    }
  }

  Future<bool> _launchAnnouncementUrl(String value) async {
    final uri = Uri.tryParse(value);
    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty) {
      AppNotification.showError(context, 'Tautan pengumuman tidak valid.');
      return false;
    }
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        AppNotification.showError(context, 'Tautan tidak dapat dibuka.');
      }
      return opened;
    } catch (error) {
      if (mounted) {
        AppNotification.showError(
          context,
          'Gagal membuka tautan: ${error.toString()}',
        );
      }
      return false;
    }
  }

  Future<void> _showAnnouncementHistory() async {
    await _loadAnnouncements(showLatest: false);
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.78,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  ResponsiveHelper.wp(sheetContext, 5),
                  ResponsiveHelper.hp(sheetContext, 2.5),
                  ResponsiveHelper.wp(sheetContext, 5),
                  ResponsiveHelper.hp(sheetContext, 1),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.notifications_active_rounded,
                      color: Color(0xFF1E3A8A),
                    ),
                    SizedBox(width: ResponsiveHelper.wp(sheetContext, 2.5)),
                    Expanded(
                      child: Text(
                        'Pengumuman BarFin',
                        style: TextStyle(
                          color: const Color(0xFF202A3B),
                          fontSize: ResponsiveHelper.sp(sheetContext, 18),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Tutup',
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: _announcements.isEmpty
                    ? Padding(
                        padding: EdgeInsets.all(
                          ResponsiveHelper.wp(sheetContext, 8),
                        ),
                        child: Text(
                          'Belum ada pengumuman aktif.',
                          style: TextStyle(
                            color: const Color(0xFF788397),
                            fontSize: ResponsiveHelper.sp(sheetContext, 14),
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.fromLTRB(
                          ResponsiveHelper.wp(sheetContext, 4),
                          0,
                          ResponsiveHelper.wp(sheetContext, 4),
                          ResponsiveHelper.hp(sheetContext, 2),
                        ),
                        itemCount: _announcements.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final announcement = _announcements[index];
                          final type =
                              announcement['type']?.toString() ?? 'info';
                          final icon = _announcementIcon(type);
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 4,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: const BorderSide(
                                color: Color(0xFFE6ECF5),
                              ),
                            ),
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFF3B82F6)
                                  .withValues(alpha: 0.1),
                              foregroundColor: const Color(0xFF1E3A8A),
                              child: Icon(icon),
                            ),
                            title: Text(
                              announcement['title']?.toString() ??
                                  'Pengumuman BarFin',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF202A3B),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              announcement['message']?.toString() ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF788397),
                              ),
                            ),
                            trailing: const Icon(
                              Icons.chevron_right_rounded,
                              color: Color(0xFF94A3B8),
                            ),
                            onTap: () async {
                              Navigator.pop(sheetContext);
                              await _showAnnouncementDialog(announcement);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _announcementIcon(String type) {
    switch (type) {
      case 'update':
        return Icons.rocket_launch_rounded;
      case 'maintenance':
        return Icons.build_rounded;
      case 'bugfix':
        return Icons.verified_user_rounded;
      default:
        return Icons.campaign_rounded;
    }
  }

  Future<void> _fetchTransactions() async {
    final requestGeneration = ++_fetchGeneration;
    final selectedMonth = _selectedMonth;
    final isCustom = _isCustomDateRange && _customDateRange != null;
    final customRange = _customDateRange;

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
      final String startIso;
      final String nextPeriodIso;
      if (isCustom && customRange != null) {
        startIso = DateFormatter.toIsoDate(customRange.start);
        nextPeriodIso = DateFormatter.toIsoDate(
          customRange.end.add(const Duration(days: 1)),
        );
      } else {
        startIso = DateFormatter.toIsoDate(
          DateFormatter.startOfMonth(selectedMonth),
        );
        nextPeriodIso = DateFormatter.toIsoDate(
          DateFormatter.startOfNextMonth(selectedMonth),
        );
      }

      final response = await _supabase
          .from('transactions')
          .select('*, categories(name, icon, user_id)')
          .eq('user_id', userId)
          .gte('transaction_date', startIso)
          .lt('transaction_date', nextPeriodIso)
          .order('transaction_date', ascending: false)
          .order('created_at', ascending: false)
          .timeout(const Duration(seconds: 20));
      final summaryResponse = await _supabase
          .from('transactions')
          .select('type, amount')
          .eq('user_id', userId)
          .timeout(const Duration(seconds: 20));

      if (!mounted || requestGeneration != _fetchGeneration) return;
      var allTimeIncome = 0;
      var allTimeExpenses = 0;
      for (final row in List<Map<String, dynamic>>.from(summaryResponse)) {
        final amount = _amountOf(row);
        if (amount == null) continue;
        if (row['type'] == 'income') {
          allTimeIncome += amount;
        } else if (row['type'] == 'expense') {
          allTimeExpenses += amount;
        }
      }
      setState(() {
        _transactions = List<Map<String, dynamic>>.from(response);
        _allTimeIncome = allTimeIncome;
        _allTimeExpenses = allTimeExpenses;
        _loadError = null;
      });
    } catch (error) {
      if (mounted && requestGeneration == _fetchGeneration) {
        final message = DataErrorMapper.messageFor(error);
        AppNotification.showError(context, message);
        if (_transactions.isEmpty) {
          setState(() => _loadError = message);
        }
      }
    } finally {
      if (mounted && requestGeneration == _fetchGeneration) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _exportData() async {
    if (_transactions.isEmpty) {
      if (mounted) {
        AppNotification.showWarning(
          context,
          'Tidak ada data transaksi untuk diexport',
        );
      }
      return;
    }

    final user = _supabase.auth.currentUser;
    final isPremium = user?.userMetadata?['is_premium'] == true;
    String? currentMonthKey;
    var currentCount = 0;
    if (!isPremium && user != null) {
      final now = DateTime.now();
      currentMonthKey = '${now.year}-${now.month.toString().padLeft(2, '0')}';
      final lastMonthKey = user.userMetadata?['export_month']?.toString();
      currentCount = lastMonthKey == currentMonthKey
          ? (user.userMetadata?['export_count'] as num?)?.toInt() ?? 0
          : 0;
      if (currentCount >= 3) {
        await _showExportLimitDialog();
        return;
      }
    }

    try {
      final isCustom = _isCustomDateRange && _customDateRange != null;
      final customPeriodTitle = isCustom
          ? '${DateFormatter.formatShort(_customDateRange!.start)} - ${DateFormatter.formatShort(_customDateRange!.end)}'
          : null;

      await ExcelService.exportToExcel(
        _transactions,
        _selectedMonth,
        customPeriodTitle: customPeriodTitle,
      );
      final periodTitle =
          customPeriodTitle ?? DateFormatter.formatMonthYear(_selectedMonth);
      if (!isPremium && user != null) {
        final nextCount = currentCount + 1;
        final remaining = 3 - nextCount;
        await _supabase.auth.updateUser(
          UserAttributes(
            data: {
              ...?user.userMetadata,
              'export_month': currentMonthKey,
              'export_count': nextCount,
            },
          ),
        );
        if (mounted) {
          if (remaining > 0) {
            AppNotification.showSuccess(
              context,
              'Laporan transaksi $periodTitle berhasil diekspor. '
              '(Sisa kuota gratis bulan ini: ${remaining}x)',
            );
          } else {
            AppNotification.showSuccess(
              context,
              'Laporan transaksi $periodTitle berhasil diekspor. '
              '(Kuota gratis bulan ini telah habis)',
            );
          }
        }
      } else if (mounted) {
        AppNotification.showSuccess(
          context,
          'Laporan transaksi $periodTitle berhasil diekspor.',
        );
      }
    } catch (error) {
      if (mounted) {
        AppNotification.showError(context, DataErrorMapper.messageFor(error));
      }
    }
  }

  Future<void> _showExportLimitDialog() async {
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
                'Kuota Ekspor Habis',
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
          'Kamu telah menggunakan kuota 3x ekspor Excel gratis untuk bulan '
          'ini. Kuota akan di-reset otomatis pada awal bulan depan.\n\n'
          'Ingin ekspor laporan keuangan tanpa batasan kapan saja?',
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
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PremiumScreen(),
                ),
              );
            },
            icon: const Icon(
              Icons.workspace_premium_rounded,
              size: 18,
              color: Colors.white,
            ),
            label: const Text('Beli Lisensi Premium'),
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
        AppNotification.showError(context, AuthErrorMapper.messageFor(error));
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

  void _changeMonth(int offset) {
    final nextMonth = DateTime(
      _selectedMonth.year,
      _selectedMonth.month + offset,
    );
    final currentMonth = DateFormatter.startOfMonth(DateTime.now());
    if (nextMonth.isAfter(currentMonth)) return;
    setState(() => _selectedMonth = DateFormatter.startOfMonth(nextMonth));
    _fetchTransactions();
  }

  Future<void> _openAddTransaction() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddTransactionScreen(),
      ),
    );
    if (mounted && saved == true) await _fetchTransactions();
  }

  List<_DailyTransactionGroup> _groupTransactionsByDay() {
    final groups = <String, _DailyTransactionGroup>{};
    for (final transaction in _transactions) {
      final date = DateFormatter.parseDate(
        transaction['transaction_date']?.toString(),
      );
      final key = date == null ? 'unknown' : DateFormatter.toIsoDate(date);
      groups.putIfAbsent(key, () => _DailyTransactionGroup(date));
      groups[key]!.transactions.add(transaction);
    }
    return groups.values.toList();
  }

  int _dailySubtotal(List<Map<String, dynamic>> transactions) {
    var subtotal = 0;
    for (final transaction in transactions) {
      final amount = _amountOf(transaction);
      if (amount == null) continue;
      if (transaction['type'] == 'income') {
        subtotal += amount;
      } else if (transaction['type'] == 'expense') {
        subtotal -= amount;
      }
    }
    return subtotal;
  }

  Widget _dailyTransactionGroup(
    BuildContext context,
    _DailyTransactionGroup group,
  ) {
    final subtotal = _dailySubtotal(group.transactions);
    final isIncomeOrBalanced = subtotal >= 0;
    final dateLabel = group.date == null
        ? 'Tanggal tidak tersedia'
        : DateFormatter.formatDayHeader(group.date!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            ResponsiveHelper.wp(context, 1),
            ResponsiveHelper.hp(context, 1.25),
            ResponsiveHelper.wp(context, 1),
            ResponsiveHelper.hp(context, 0.75),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  dateLabel,
                  style: TextStyle(
                    color: const Color(0xFF4B5565),
                    fontSize: ResponsiveHelper.sp(context, 13),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${isIncomeOrBalanced ? '+' : '−'}'
                '${_currencyFormat.format(subtotal.abs())}',
                style: TextStyle(
                  color: isIncomeOrBalanced ? _incomeColor : _expenseColor,
                  fontSize: ResponsiveHelper.sp(context, 12),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        for (final transaction in group.transactions)
          _transactionItem(context, transaction),
      ],
    );
  }

  Future<void> _openDateRangeFilter() async {
    final user = _supabase.auth.currentUser;
    final isPremium = user?.userMetadata?['is_premium'] == true;

    if (!isPremium) {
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
                  'Rentang Tanggal Khusus',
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
            'Filter Rentang Tanggal Khusus (Custom Date Range) adalah fitur eksklusif BarFin Premium untuk menganalisis pengeluaran & pemasukan pada periode tanggal bebas (misal: mingguan, liburan, atau proyek khusus).\n\nUpgrade ke BarFin Premium untuk membuka fitur ini selamanya!',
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
              label: const Text('Beli Lisensi Premium'),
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
      return;
    }

    final now = DateTime.now();
    final initialRange = _customDateRange ??
        DateTimeRange(
          start: now.subtract(const Duration(days: 7)),
          end: now,
        );

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: now,
      initialDateRange: initialRange,
      helpText: 'PILIH RENTANG TANGGAL TRANSAKSI',
      cancelText: 'BATAL',
      confirmText: 'TERAPKAN',
      saveText: 'PILIH',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF3B82F6),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xFF202A3B),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        _isCustomDateRange = true;
        _customDateRange = picked;
      });
      await _fetchTransactions();
    }
  }

  Widget _monthSelector(BuildContext context) {
    if (_isCustomDateRange && _customDateRange != null) {
      final startStr = DateFormatter.formatShort(_customDateRange!.start);
      final endStr = DateFormatter.formatShort(_customDateRange!.end);
      return Padding(
        padding: EdgeInsets.fromLTRB(
          ResponsiveHelper.wp(context, 4.8),
          ResponsiveHelper.hp(context, 1.5),
          ResponsiveHelper.wp(context, 4.8),
          ResponsiveHelper.hp(context, 0.5),
        ),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveHelper.wp(context, 3.5),
            vertical: ResponsiveHelper.hp(context, 1),
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFEFF6FF), Color(0xFFDBEAFE)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius:
                BorderRadius.circular(ResponsiveHelper.sp(context, 16)),
            border: Border.all(
              color: const Color(0xFF93C5FD),
              width: ResponsiveHelper.sp(context, 1),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1E3A8A).withValues(alpha: 0.06),
                blurRadius: ResponsiveHelper.sp(context, 10),
                offset: Offset(0, ResponsiveHelper.hp(context, 0.3)),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.date_range_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              SizedBox(width: ResponsiveHelper.wp(context, 3)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Rentang Tanggal Khusus (Premium)',
                      style: TextStyle(
                        color: const Color(0xFF1E40AF),
                        fontSize: ResponsiveHelper.sp(context, 11),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$startStr - $endStr',
                      style: TextStyle(
                        color: const Color(0xFF1E3A8A),
                        fontSize: ResponsiveHelper.sp(context, 14),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Kembali ke tampilan bulanan',
                icon: const Icon(Icons.close_rounded, color: Color(0xFF1E40AF)),
                onPressed: () {
                  setState(() {
                    _isCustomDateRange = false;
                    _customDateRange = null;
                  });
                  _fetchTransactions();
                },
              ),
            ],
          ),
        ),
      );
    }

    final currentMonth = DateFormatter.startOfMonth(DateTime.now());
    final canGoForward = _selectedMonth.isBefore(currentMonth);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        ResponsiveHelper.wp(context, 4.8),
        ResponsiveHelper.hp(context, 1.5),
        ResponsiveHelper.wp(context, 4.8),
        ResponsiveHelper.hp(context, 0.5),
      ),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: ResponsiveHelper.wp(context, 2),
          vertical: ResponsiveHelper.hp(context, 0.5),
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(ResponsiveHelper.sp(context, 16)),
          border: Border.all(
            color: const Color(0xFFE8EDF5),
            width: ResponsiveHelper.sp(context, 1),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1E3A8A).withValues(alpha: 0.04),
              blurRadius: ResponsiveHelper.sp(context, 10),
              offset: Offset(0, ResponsiveHelper.hp(context, 0.3)),
            ),
          ],
        ),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Bulan sebelumnya',
              onPressed: () => _changeMonth(-1),
              padding: EdgeInsets.all(ResponsiveHelper.wp(context, 2)),
              iconSize: ResponsiveHelper.sp(context, 20),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Center(
                child: Text(
                  DateFormatter.formatMonthYear(_selectedMonth),
                  style: TextStyle(
                    color: const Color(0xFF202A3B),
                    fontSize: ResponsiveHelper.sp(context, 15),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Bulan berikutnya',
              onPressed: canGoForward ? () => _changeMonth(1) : null,
              style: IconButton.styleFrom(
                disabledForegroundColor: const Color(0xFFB8C0CC),
              ),
              padding: EdgeInsets.all(ResponsiveHelper.wp(context, 2)),
              iconSize: ResponsiveHelper.sp(context, 20),
              icon: const Icon(Icons.chevron_right),
            ),
            Container(
              height: ResponsiveHelper.hp(context, 3),
              width: 1,
              color: const Color(0xFFE2E8F0),
              margin: EdgeInsets.symmetric(
                horizontal: ResponsiveHelper.wp(context, 1),
              ),
            ),
            IconButton(
              tooltip: 'Filter rentang tanggal (Premium)',
              onPressed: _openDateRangeFilter,
              padding: EdgeInsets.all(ResponsiveHelper.wp(context, 2)),
              iconSize: ResponsiveHelper.sp(context, 20),
              icon: const Icon(
                Icons.calendar_month_outlined,
                color: Color(0xFF3B82F6),
              ),
            ),
          ],
        ),
      ),
    );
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

    AppNotification.showAction(
      context,
      message: 'Transaksi dihapus',
      actionLabel: 'Urungkan',
      type: AppNotificationType.success,
      duration: const Duration(seconds: 6),
      onAction: () {
        if (mounted) _undoDeletedTransaction(result.transaction);
      },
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
        AppNotification.showError(context, DataErrorMapper.messageFor(error));
      }
    }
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
    final totalBalance = _allTimeIncome - _allTimeExpenses;
    final greetingName =
        _profileName(_supabase.auth.currentUser).split(' ').first;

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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, $greetingName 👋',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: ResponsiveHelper.sp(context, 18),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Catatan Keuangan BarFin',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: ResponsiveHelper.sp(context, 12),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Pengumuman',
                onPressed: _showAnnouncementHistory,
                style: IconButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.white.withValues(alpha: 0.14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      ResponsiveHelper.sp(context, 8),
                    ),
                  ),
                ),
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      Icons.notifications_outlined,
                      size: ResponsiveHelper.sp(context, 22),
                    ),
                    if (_announcements.isNotEmpty)
                      Positioned(
                        top: -3,
                        right: -3,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444),
                            shape: BoxShape.circle,
                            border: Border.all(color: _royalBlue, width: 1.5),
                          ),
                        ),
                      ),
                  ],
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
                  _currencyFormat.format(totalBalance),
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
    final categoryData = transaction['categories'];
    final isCustomCategory = categoryData?['user_id'] != null;
    final iconName = isCustomCategory ? categoryData['icon']?.toString() : null;
    final categoryColor = CategoryIcon.defaultColor(category, iconName);

    final note = transaction['note']?.toString() ?? '';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(ResponsiveHelper.sp(context, 16)),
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
                  child: Center(
                    child: isCustomCategory
                        ? CategoryIcon(
                            category: category,
                            iconName: iconName,
                            color: categoryColor,
                            size: ResponsiveHelper.sp(context, 21),
                          )
                        : Icon(
                            CategoryIcon.defaultIcon(category),
                            color: categoryColor,
                            size: ResponsiveHelper.sp(context, 21),
                          ),
                  ),
                ),
                SizedBox(width: ResponsiveHelper.wp(context, 3.2)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        note.isNotEmpty ? note : 'Tanpa Catatan',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: const Color(0xFF202A3B),
                          fontWeight: FontWeight.w600,
                          fontSize: ResponsiveHelper.sp(context, 14),
                        ),
                      ),
                      SizedBox(height: ResponsiveHelper.hp(context, 0.5)),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              category,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: const Color(0xFF788397),
                                fontSize: ResponsiveHelper.sp(context, 12),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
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
            color: _royalBlue,
            size: ResponsiveHelper.sp(context, 38),
          ),
        ),
        SizedBox(height: ResponsiveHelper.hp(context, 1.75)),
        Text(
          'Belum ada transaksi di bulan ini',
          style: TextStyle(
            color: const Color(0xFF4B5565),
            fontSize: ResponsiveHelper.sp(context, 15),
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: ResponsiveHelper.hp(context, 0.8)),
        Text(
          'Ketuk tombol Tambah Transaksi di bawah untuk mencatat transaksi pertamamu.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: const Color(0xFF788397),
            fontSize: ResponsiveHelper.sp(context, 12),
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
    final dailyGroups = _groupTransactionsByDay();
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
              SliverToBoxAdapter(child: _monthSelector(context)),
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
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_transactions.isEmpty && _loadError != null)
                SliverFillRemaining(
                  hasScrollBody: false,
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
                          SizedBox(height: ResponsiveHelper.hp(context, 1.5)),
                          FilledButton(
                            onPressed: _fetchTransactions,
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else if (_transactions.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: ResponsiveHelper.hp(context, 12),
                    ),
                    child: Center(child: _emptyState(context)),
                  ),
                )
              else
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
                          _dailyTransactionGroup(context, dailyGroups[index]),
                      childCount: dailyGroups.length,
                    ),
                  ),
                ),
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

  Future<void> _showAvatarOptions(bool hasAvatar) async {
    final option = await showModalBottomSheet<_AvatarOption>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => Container(
        padding: EdgeInsets.fromLTRB(
          ResponsiveHelper.wp(sheetContext, 5),
          ResponsiveHelper.hp(sheetContext, 2.5),
          ResponsiveHelper.wp(sheetContext, 5),
          ResponsiveHelper.hp(sheetContext, 2),
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: ResponsiveHelper.wp(sheetContext, 10),
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD7DEE8),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              SizedBox(height: ResponsiveHelper.hp(sheetContext, 2.5)),
              Text(
                'Foto Profil',
                style: TextStyle(
                  color: const Color(0xFF202A3B),
                  fontSize: ResponsiveHelper.sp(sheetContext, 18),
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: ResponsiveHelper.hp(sheetContext, 1)),
              _avatarOptionTile(
                sheetContext,
                icon: Icons.camera_alt_rounded,
                title: 'Ambil dari Kamera',
                onTap: () => Navigator.pop(sheetContext, _AvatarOption.camera),
              ),
              _avatarOptionTile(
                sheetContext,
                icon: Icons.photo_library_rounded,
                title: 'Pilih dari Galeri',
                onTap: () => Navigator.pop(sheetContext, _AvatarOption.gallery),
              ),
              if (hasAvatar)
                _avatarOptionTile(
                  sheetContext,
                  icon: Icons.delete_outline_rounded,
                  title: 'Hapus Foto Profil',
                  foregroundColor: const Color(0xFFEF4444),
                  onTap: () =>
                      Navigator.pop(sheetContext, _AvatarOption.remove),
                ),
            ],
          ),
        ),
      ),
    );

    if (!mounted || option == null) return;
    switch (option) {
      case _AvatarOption.camera:
        await _pickAvatar(ImageSource.camera);
      case _AvatarOption.gallery:
        await _pickAvatar(ImageSource.gallery);
      case _AvatarOption.remove:
        await _removeAvatar();
    }
  }

  Widget _avatarOptionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color foregroundColor = const Color(0xFF3B82F6),
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: ResponsiveHelper.wp(context, 11),
        height: ResponsiveHelper.wp(context, 11),
        decoration: BoxDecoration(
          color: foregroundColor.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: foregroundColor),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: foregroundColor == const Color(0xFFEF4444)
              ? foregroundColor
              : const Color(0xFF202A3B),
          fontSize: ResponsiveHelper.sp(context, 14),
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }

  Future<void> _pickAvatar(ImageSource source) async {
    try {
      final image = await ImagePicker().pickImage(
        source: source,
        imageQuality: 100,
      );
      if (image == null || !mounted) return;

      final saved = await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (_) => CropAvatarScreen(imageFile: image),
        ),
      );
      if (saved == true && mounted) {
        setState(() {});
        AppNotification.showSuccess(
          context,
          'Foto profil berhasil diperbarui.',
        );
      }
    } catch (_) {
      if (mounted) {
        AppNotification.showError(
          context,
          'Foto profil gagal dipilih. Silakan coba lagi.',
        );
      }
    }
  }

  Future<void> _removeAvatar() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      AppNotification.showError(context, 'Sesi berakhir. Silakan masuk lagi.');
      return;
    }

    try {
      final metadata = <String, dynamic>{
        ...?user.userMetadata,
        'avatar_url': null,
      };
      final response = await _supabase.auth.updateUser(
        UserAttributes(data: metadata),
      );
      if (response.user?.userMetadata?['avatar_url'] != null) {
        throw StateError('Avatar profile metadata was not cleared.');
      }
      if (!mounted) return;
      setState(() {});
      AppNotification.showSuccess(context, 'Foto profil berhasil dihapus.');
    } catch (_) {
      if (mounted) {
        AppNotification.showError(
          context,
          'Foto profil gagal dihapus. Silakan coba lagi.',
        );
      }
    }
  }

  Future<void> _showEditNameDialog(
    BuildContext context,
    String currentName,
  ) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: currentName);
    var isSubmitting = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogBuilderContext, setDialogState) {
            return PopScope(
              canPop: !isSubmitting,
              child: AlertDialog(
                backgroundColor: Colors.white,
                insetPadding: EdgeInsets.symmetric(
                  horizontal: ResponsiveHelper.wp(dialogContext, 5),
                  vertical: ResponsiveHelper.hp(dialogContext, 3),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    ResponsiveHelper.sp(dialogContext, 18),
                  ),
                ),
                title: Text(
                  'Ubah Nama',
                  style: TextStyle(
                    color: const Color(0xFF202A3B),
                    fontSize: ResponsiveHelper.sp(dialogContext, 18),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                content: SizedBox(
                  width: double.maxFinite,
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: nameController,
                          textCapitalization: TextCapitalization.words,
                          enabled: !isSubmitting,
                          decoration: InputDecoration(
                            labelText: 'Nama Lengkap',
                            errorMaxLines: 2,
                            errorStyle: TextStyle(
                              fontSize: ResponsiveHelper.sp(dialogContext, 11),
                              height: 1.3,
                            ),
                            prefixIcon: Icon(
                              Icons.person_outline,
                              size: ResponsiveHelper.sp(dialogContext, 20),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Nama tidak boleh kosong';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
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
                    onPressed: isSubmitting
                        ? null
                        : () => Navigator.pop(dialogContext),
                    child: Text(
                      'Batal',
                      style: TextStyle(
                        fontSize: ResponsiveHelper.sp(dialogContext, 14),
                      ),
                    ),
                  ),
                  FilledButton(
                    onPressed: isSubmitting
                        ? null
                        : () async {
                            if (!(formKey.currentState?.validate() ?? false)) {
                              return;
                            }
                            setDialogState(() => isSubmitting = true);
                            final newName = nameController.text.trim();
                            try {
                              await _supabase.auth
                                  .updateUser(
                                    UserAttributes(
                                        data: {'full_name': newName}),
                                  )
                                  .timeout(const Duration(seconds: 20));
                              if (dialogContext.mounted) {
                                Navigator.pop(dialogContext);
                              }
                              if (!mounted) return;
                              setState(() {});
                              AppNotification.showSuccess(
                                this.context,
                                'Nama berhasil diperbarui.',
                              );
                            } catch (error) {
                              if (!mounted) return;
                              AppNotification.showError(
                                this.context,
                                AuthErrorMapper.messageFor(error),
                              );
                            } finally {
                              if (dialogContext.mounted) {
                                setDialogState(() => isSubmitting = false);
                              }
                            }
                          },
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
                    child: isSubmitting
                        ? SizedBox.square(
                            dimension: ResponsiveHelper.sp(dialogContext, 18),
                            child: CircularProgressIndicator(
                              strokeWidth:
                                  ResponsiveHelper.sp(dialogContext, 2),
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Simpan',
                            style: TextStyle(
                              fontSize: ResponsiveHelper.sp(dialogContext, 14),
                            ),
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    nameController.dispose();
  }

  Future<void> _showChangePasswordDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    var isNewPasswordVisible = false;
    var isConfirmPasswordVisible = false;
    var isSubmitting = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogBuilderContext, setDialogState) {
            return PopScope(
              canPop: !isSubmitting,
              child: AlertDialog(
                backgroundColor: Colors.white,
                insetPadding: EdgeInsets.symmetric(
                  horizontal: ResponsiveHelper.wp(dialogContext, 5),
                  vertical: ResponsiveHelper.hp(dialogContext, 3),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    ResponsiveHelper.sp(dialogContext, 18),
                  ),
                ),
                title: Text(
                  'Ubah Kata Sandi',
                  style: TextStyle(
                    color: const Color(0xFF202A3B),
                    fontSize: ResponsiveHelper.sp(dialogContext, 18),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                content: SizedBox(
                  width: double.maxFinite,
                  child: SingleChildScrollView(
                    child: Form(
                      key: formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextFormField(
                            controller: newPasswordController,
                            obscureText: !isNewPasswordVisible,
                            enabled: !isSubmitting,
                            decoration: InputDecoration(
                              labelText: 'Password Baru',
                              errorMaxLines: 3,
                              errorStyle: TextStyle(
                                fontSize:
                                    ResponsiveHelper.sp(dialogContext, 11),
                                height: 1.3,
                              ),
                              prefixIcon: Icon(
                                Icons.lock_outline,
                                size: ResponsiveHelper.sp(dialogContext, 20),
                              ),
                              suffixIcon: IconButton(
                                tooltip: isNewPasswordVisible
                                    ? 'Sembunyikan Kata Sandi'
                                    : 'Tampilkan Kata Sandi',
                                icon: Icon(
                                  isNewPasswordVisible
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: ResponsiveHelper.sp(dialogContext, 20),
                                ),
                                onPressed: () {
                                  setDialogState(() {
                                    isNewPasswordVisible =
                                        !isNewPasswordVisible;
                                  });
                                },
                              ),
                            ),
                            validator: PasswordValidator.validate,
                          ),
                          SizedBox(
                            height: ResponsiveHelper.hp(dialogContext, 1.8),
                          ),
                          TextFormField(
                            controller: confirmPasswordController,
                            obscureText: !isConfirmPasswordVisible,
                            enabled: !isSubmitting,
                            decoration: InputDecoration(
                              labelText: 'Ulangi Password',
                              errorMaxLines: 2,
                              errorStyle: TextStyle(
                                fontSize:
                                    ResponsiveHelper.sp(dialogContext, 11),
                                height: 1.3,
                              ),
                              prefixIcon: Icon(
                                Icons.verified_user_outlined,
                                size: ResponsiveHelper.sp(dialogContext, 20),
                              ),
                              suffixIcon: IconButton(
                                tooltip: isConfirmPasswordVisible
                                    ? 'Sembunyikan Kata Sandi'
                                    : 'Tampilkan Kata Sandi',
                                icon: Icon(
                                  isConfirmPasswordVisible
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: ResponsiveHelper.sp(dialogContext, 20),
                                ),
                                onPressed: () {
                                  setDialogState(() {
                                    isConfirmPasswordVisible =
                                        !isConfirmPasswordVisible;
                                  });
                                },
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Ulangi kata sandi baru';
                              }
                              if (value != newPasswordController.text) {
                                return 'Kata sandi belum sama.';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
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
                    onPressed: isSubmitting
                        ? null
                        : () => Navigator.pop(dialogContext),
                    child: Text(
                      'Batal',
                      style: TextStyle(
                        fontSize: ResponsiveHelper.sp(dialogContext, 14),
                      ),
                    ),
                  ),
                  FilledButton(
                    onPressed: isSubmitting
                        ? null
                        : () async {
                            if (!(formKey.currentState?.validate() ?? false)) {
                              return;
                            }
                            setDialogState(() => isSubmitting = true);
                            final newPassword = newPasswordController.text;
                            try {
                              await _supabase.auth
                                  .updateUser(
                                    UserAttributes(password: newPassword),
                                  )
                                  .timeout(const Duration(seconds: 20));
                              if (dialogContext.mounted) {
                                Navigator.pop(dialogContext);
                              }
                              if (!mounted) return;
                              AppNotification.showSuccess(
                                this.context,
                                'Kata sandi berhasil diubah.',
                              );
                            } catch (error) {
                              if (!mounted) return;
                              AppNotification.showError(
                                this.context,
                                AuthErrorMapper.messageFor(error),
                              );
                            } finally {
                              if (dialogContext.mounted) {
                                setDialogState(() => isSubmitting = false);
                              }
                            }
                          },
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
                    child: isSubmitting
                        ? SizedBox.square(
                            dimension: ResponsiveHelper.sp(dialogContext, 18),
                            child: CircularProgressIndicator(
                              strokeWidth:
                                  ResponsiveHelper.sp(dialogContext, 2),
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Simpan',
                            style: TextStyle(
                              fontSize: ResponsiveHelper.sp(dialogContext, 14),
                            ),
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    newPasswordController.dispose();
    confirmPasswordController.dispose();
  }

  Future<void> _contactCustomerService() async {
    final message = SupportContact.messageFor(DateTime.now());
    final encoded = Uri.encodeComponent(message);
    final url = Uri.parse(
      'https://wa.me/${SupportContact.phoneNumber}?text=$encoded',
    );
    try {
      final launched = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        AppNotification.showError(
          context,
          'Tidak dapat membuka WhatsApp.',
        );
      }
    } catch (_) {
      if (mounted) {
        AppNotification.showError(
          context,
          'Gagal membuka WhatsApp. Silakan coba lagi.',
        );
      }
    }
  }

  Widget _avatarInitial(String initial, BuildContext context) {
    return Center(
      child: Text(
        initial,
        style: TextStyle(
          color: Colors.white,
          fontSize: ResponsiveHelper.sp(context, 25),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _profileInfoMenuItem(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isFirst = false,
    bool isLast = false,
    bool showVersion = false,
  }) {
    final radius = ResponsiveHelper.sp(context, 16);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.vertical(
          top: isFirst ? Radius.circular(radius) : Radius.zero,
          bottom: isLast ? Radius.circular(radius) : Radius.zero,
        ),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveHelper.wp(context, 4.3),
            vertical: ResponsiveHelper.hp(context, 1.8),
          ),
          child: Row(
            children: [
              Container(
                width: ResponsiveHelper.wp(context, 10)
                    .clamp(36.0, 44.0)
                    .toDouble(),
                height: ResponsiveHelper.wp(context, 10)
                    .clamp(36.0, 44.0)
                    .toDouble(),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(
                    ResponsiveHelper.sp(context, 10),
                  ),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: ResponsiveHelper.sp(context, 20),
                ),
              ),
              SizedBox(width: ResponsiveHelper.wp(context, 3.5)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: const Color(0xFF202A3B),
                        fontSize: ResponsiveHelper.sp(context, 14),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: ResponsiveHelper.hp(context, 0.3)),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: const Color(0xFF788397),
                        fontSize: ResponsiveHelper.sp(context, 12),
                      ),
                    ),
                  ],
                ),
              ),
              if (showVersion) ...[
                SizedBox(width: ResponsiveHelper.wp(context, 2)),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveHelper.wp(context, 2.7),
                    vertical: ResponsiveHelper.hp(context, 0.4),
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(
                      ResponsiveHelper.sp(context, 8),
                    ),
                  ),
                  child: Text(
                    AppVersionHelper.currentVersionTag,
                    style: TextStyle(
                      color: const Color(0xFF64748B),
                      fontSize: ResponsiveHelper.sp(context, 12),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              Icon(
                Icons.chevron_right_rounded,
                color: const Color(0xFF94A3B8),
                size: ResponsiveHelper.sp(context, 20),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _profileTab(BuildContext context) {
    final user = _supabase.auth.currentUser;
    final name = _profileName(user);
    final initial = name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '?';
    final avatarUrl = user?.userMetadata?['avatar_url']?.toString().trim();
    final hasAvatar = avatarUrl != null && avatarUrl.isNotEmpty;
    final isPremium = user?.userMetadata?['is_premium'] == true;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: ResponsiveHelper.maxContentWidth(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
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
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(24),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profil',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: ResponsiveHelper.sp(context, 24),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.hp(context, 0.6)),
                  Text(
                    'Informasi akun BarFin kamu',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: ResponsiveHelper.sp(context, 14),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  ResponsiveHelper.wp(context, 5.3),
                  ResponsiveHelper.hp(context, 2.75),
                  ResponsiveHelper.wp(context, 5.3),
                  ResponsiveHelper.hp(context, 4),
                ),
                children: [
                  // Card 1: Identitas Pengguna
                  Container(
                    padding: EdgeInsets.all(ResponsiveHelper.wp(context, 5.3)),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(
                        ResponsiveHelper.sp(context, 16),
                      ),
                      border: Border.all(
                        color: const Color(0xFFE8EDF5),
                        width: ResponsiveHelper.sp(context, 1),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFF1E3A8A).withValues(alpha: 0.06),
                          blurRadius: ResponsiveHelper.sp(context, 18),
                          offset: Offset(0, ResponsiveHelper.hp(context, 0.9)),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Semantics(
                          button: true,
                          label: 'Ubah foto profil',
                          child: InkWell(
                            onTap: () => _showAvatarOptions(hasAvatar),
                            customBorder: const CircleBorder(),
                            child: SizedBox.square(
                              dimension: ResponsiveHelper.wp(context, 16.5)
                                  .clamp(60.0, 76.0)
                                  .toDouble(),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Positioned.fill(
                                    child: Container(
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          colors: [_royalBlue, _electricIndigo],
                                        ),
                                      ),
                                      child: ClipOval(
                                        child: hasAvatar
                                            ? Image.network(
                                                avatarUrl,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) =>
                                                    _avatarInitial(
                                                        initial, context),
                                              )
                                            : _avatarInitial(initial, context),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: -2,
                                    bottom: -2,
                                    child: Container(
                                      width: ResponsiveHelper.wp(context, 7),
                                      height: ResponsiveHelper.wp(context, 7),
                                      decoration: BoxDecoration(
                                        color: _royalBlue,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2,
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.camera_alt_rounded,
                                        size: ResponsiveHelper.sp(context, 13),
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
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
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: const Color(0xFF202A3B),
                                  fontSize: ResponsiveHelper.sp(context, 16.5),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(
                                  height: ResponsiveHelper.hp(context, 0.4)),
                              Text(
                                user?.email ?? 'Email tidak tersedia',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: const Color(0xFF788397),
                                  fontSize: ResponsiveHelper.sp(context, 12.5),
                                ),
                              ),
                              SizedBox(
                                  height: ResponsiveHelper.hp(context, 1.0)),
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: ResponsiveHelper.wp(context, 2),
                                runSpacing: ResponsiveHelper.hp(context, 0.5),
                                children: [
                                  if (isPremium)
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal:
                                            ResponsiveHelper.wp(context, 2.5),
                                        vertical:
                                            ResponsiveHelper.hp(context, 0.4),
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFF7E6),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: const Color(0xFFF59E0B)
                                              .withValues(alpha: 0.45),
                                        ),
                                      ),
                                      child: Text(
                                        '👑 Premium',
                                        style: TextStyle(
                                          color: const Color(0xFFB45309),
                                          fontSize: ResponsiveHelper.sp(
                                              context, 10.5),
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: () =>
                                          _showEditNameDialog(context, name),
                                      borderRadius: BorderRadius.circular(
                                        ResponsiveHelper.sp(context, 8),
                                      ),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal:
                                              ResponsiveHelper.wp(context, 2.5),
                                          vertical:
                                              ResponsiveHelper.hp(context, 0.4),
                                        ),
                                        decoration: BoxDecoration(
                                          color: _royalBlue.withValues(
                                              alpha: 0.08),
                                          borderRadius: BorderRadius.circular(
                                            ResponsiveHelper.sp(context, 6),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.edit_outlined,
                                              size: ResponsiveHelper.sp(
                                                  context, 12),
                                              color: _royalBlue,
                                            ),
                                            SizedBox(
                                              width: ResponsiveHelper.wp(
                                                  context, 1),
                                            ),
                                            Text(
                                              'Ubah Nama',
                                              style: TextStyle(
                                                color: _royalBlue,
                                                fontSize: ResponsiveHelper.sp(
                                                    context, 11),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: ResponsiveHelper.hp(context, 2.5)),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const PremiumScreen(),
                          ),
                        );
                        if (mounted) setState(() {});
                      },
                      borderRadius: BorderRadius.circular(
                        ResponsiveHelper.sp(context, 16),
                      ),
                      child: Container(
                        padding:
                            EdgeInsets.all(ResponsiveHelper.wp(context, 4)),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1E3A8A), Color(0xFF0F172A)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(
                            ResponsiveHelper.sp(context, 16),
                          ),
                          border: Border.all(
                            color:
                                const Color(0xFFF59E0B).withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: ResponsiveHelper.wp(context, 13),
                              height: ResponsiveHelper.wp(context, 13),
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                                maxWidth: 60,
                                maxHeight: 60,
                              ),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFFF59E0B)
                                    .withValues(alpha: 0.15),
                              ),
                              child: Icon(
                                Icons.workspace_premium_rounded,
                                color: const Color(0xFFF59E0B),
                                size: ResponsiveHelper.sp(context, 27),
                              ),
                            ),
                            SizedBox(width: ResponsiveHelper.wp(context, 3.5)),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'BarFin Premium',
                                    style: TextStyle(
                                      color: const Color(0xFFF59E0B),
                                      fontSize:
                                          ResponsiveHelper.sp(context, 15),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(
                                    height: ResponsiveHelper.hp(context, 0.4),
                                  ),
                                  Text(
                                    isPremium
                                        ? 'Status Akun: Premium Member Aktif'
                                        : 'Buka semua fitur eksklusif selamanya',
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.78),
                                      fontSize:
                                          ResponsiveHelper.sp(context, 11),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: ResponsiveHelper.wp(context, 2)),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: const Color(0xFFF59E0B),
                              size: ResponsiveHelper.sp(context, 24),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Card 2: Keamanan Akun
                  SizedBox(height: ResponsiveHelper.hp(context, 3)),
                  Text(
                    'KEAMANAN',
                    style: TextStyle(
                      color: const Color(0xFF788397),
                      fontSize: ResponsiveHelper.sp(context, 11),
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.hp(context, 1.2)),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(
                        ResponsiveHelper.sp(context, 16),
                      ),
                      border: Border.all(
                        color: const Color(0xFFE8EDF5),
                        width: ResponsiveHelper.sp(context, 1),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFF1E3A8A).withValues(alpha: 0.04),
                          blurRadius: ResponsiveHelper.sp(context, 12),
                          offset: Offset(0, ResponsiveHelper.hp(context, 0.5)),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(
                          ResponsiveHelper.sp(context, 16),
                        ),
                        onTap: () => _showChangePasswordDialog(context),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: ResponsiveHelper.wp(context, 4.3),
                            vertical: ResponsiveHelper.hp(context, 1.8),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: ResponsiveHelper.wp(context, 10)
                                    .clamp(36.0, 44.0)
                                    .toDouble(),
                                height: ResponsiveHelper.wp(context, 10)
                                    .clamp(36.0, 44.0)
                                    .toDouble(),
                                decoration: BoxDecoration(
                                  color: _royalBlue.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(
                                    ResponsiveHelper.sp(context, 10),
                                  ),
                                ),
                                child: Icon(
                                  Icons.lock_outline,
                                  color: _royalBlue,
                                  size: ResponsiveHelper.sp(context, 20),
                                ),
                              ),
                              SizedBox(
                                  width: ResponsiveHelper.wp(context, 3.5)),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Ubah Kata Sandi',
                                      style: TextStyle(
                                        color: const Color(0xFF202A3B),
                                        fontSize:
                                            ResponsiveHelper.sp(context, 14),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(
                                      height: ResponsiveHelper.hp(context, 0.3),
                                    ),
                                    Text(
                                      'Perbarui kata sandi akunmu',
                                      style: TextStyle(
                                        color: const Color(0xFF788397),
                                        fontSize:
                                            ResponsiveHelper.sp(context, 12),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right,
                                color: const Color(0xFF94A3B8),
                                size: ResponsiveHelper.sp(context, 20),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Card 3: Bantuan & Informasi
                  SizedBox(height: ResponsiveHelper.hp(context, 3)),
                  Text(
                    'BANTUAN & INFORMASI',
                    style: TextStyle(
                      color: const Color(0xFF788397),
                      fontSize: ResponsiveHelper.sp(context, 11),
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.hp(context, 1.2)),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(
                        ResponsiveHelper.sp(context, 16),
                      ),
                      border: Border.all(
                        color: const Color(0xFFE8EDF5),
                        width: ResponsiveHelper.sp(context, 1),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFF1E3A8A).withValues(alpha: 0.04),
                          blurRadius: ResponsiveHelper.sp(context, 12),
                          offset: Offset(0, ResponsiveHelper.hp(context, 0.5)),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(
                                ResponsiveHelper.sp(context, 16),
                              ),
                            ),
                            onTap: _contactCustomerService,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: ResponsiveHelper.wp(context, 4.3),
                                vertical: ResponsiveHelper.hp(context, 1.8),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: ResponsiveHelper.wp(context, 10)
                                        .clamp(36.0, 44.0)
                                        .toDouble(),
                                    height: ResponsiveHelper.wp(context, 10)
                                        .clamp(36.0, 44.0)
                                        .toDouble(),
                                    decoration: BoxDecoration(
                                      color: _teal.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(
                                        ResponsiveHelper.sp(context, 10),
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.support_agent_rounded,
                                      color: _teal,
                                      size: ResponsiveHelper.sp(context, 20),
                                    ),
                                  ),
                                  SizedBox(
                                      width: ResponsiveHelper.wp(context, 3.5)),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Hubungi Customer Service',
                                          style: TextStyle(
                                            color: const Color(0xFF202A3B),
                                            fontSize: ResponsiveHelper.sp(
                                                context, 14),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        SizedBox(
                                          height:
                                              ResponsiveHelper.hp(context, 0.3),
                                        ),
                                        Text(
                                          'Bantuan via WhatsApp',
                                          style: TextStyle(
                                            color: const Color(0xFF788397),
                                            fontSize: ResponsiveHelper.sp(
                                                context, 12),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right,
                                    color: const Color(0xFF94A3B8),
                                    size: ResponsiveHelper.sp(context, 20),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Divider(
                          height: ResponsiveHelper.sp(context, 1),
                          thickness: ResponsiveHelper.sp(context, 1),
                          color: const Color(0xFFF1F5F9),
                          indent: ResponsiveHelper.wp(context, 17.5),
                        ),
                        _profileInfoMenuItem(
                          context,
                          icon: Icons.shield_outlined,
                          color: _royalBlue,
                          title: 'Kebijakan Privasi',
                          subtitle: 'Privasi & keamanan data akun',
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const PrivacyPolicyScreen(),
                              ),
                            );
                          },
                        ),
                        Divider(
                          height: ResponsiveHelper.sp(context, 1),
                          thickness: ResponsiveHelper.sp(context, 1),
                          color: const Color(0xFFF1F5F9),
                          indent: ResponsiveHelper.wp(context, 17.5),
                        ),
                        _profileInfoMenuItem(
                          context,
                          icon: Icons.gavel_rounded,
                          color: _electricIndigo,
                          title: 'Syarat & Hak Cipta',
                          subtitle: 'Ketentuan penggunaan lisensi',
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const TermsLicenseScreen(),
                              ),
                            );
                          },
                        ),
                        Divider(
                          height: ResponsiveHelper.sp(context, 1),
                          thickness: ResponsiveHelper.sp(context, 1),
                          color: const Color(0xFFF1F5F9),
                          indent: ResponsiveHelper.wp(context, 17.5),
                        ),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(
                                ResponsiveHelper.sp(context, 16),
                              ),
                            ),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const AboutScreen(),
                                ),
                              );
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: ResponsiveHelper.wp(context, 4.3),
                                vertical: ResponsiveHelper.hp(context, 1.8),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: ResponsiveHelper.wp(context, 10)
                                        .clamp(36.0, 44.0)
                                        .toDouble(),
                                    height: ResponsiveHelper.wp(context, 10)
                                        .clamp(36.0, 44.0)
                                        .toDouble(),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF64748B)
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(
                                        ResponsiveHelper.sp(context, 10),
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.info_rounded,
                                      color: const Color(0xFF64748B),
                                      size: ResponsiveHelper.sp(context, 20),
                                    ),
                                  ),
                                  SizedBox(
                                    width: ResponsiveHelper.wp(context, 3.5),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Tentang BarFin',
                                          style: TextStyle(
                                            color: const Color(0xFF202A3B),
                                            fontSize: ResponsiveHelper.sp(
                                                context, 14),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        SizedBox(
                                          height:
                                              ResponsiveHelper.hp(context, 0.3),
                                        ),
                                        Text(
                                          'Informasi aplikasi, fitur & pengembang',
                                          style: TextStyle(
                                            color: const Color(0xFF788397),
                                            fontSize: ResponsiveHelper.sp(
                                                context, 12),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    width: ResponsiveHelper.wp(context, 2),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal:
                                          ResponsiveHelper.wp(context, 2.7),
                                      vertical:
                                          ResponsiveHelper.hp(context, 0.4),
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF1F5F9),
                                      borderRadius: BorderRadius.circular(
                                        ResponsiveHelper.sp(context, 8),
                                      ),
                                    ),
                                    child: Text(
                                      AppVersionHelper.currentVersionTag,
                                      style: TextStyle(
                                        color: const Color(0xFF64748B),
                                        fontSize:
                                            ResponsiveHelper.sp(context, 12),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: const Color(0xFF94A3B8),
                                    size: ResponsiveHelper.sp(context, 20),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Tombol Logout
                  SizedBox(height: ResponsiveHelper.hp(context, 3.5)),
                  OutlinedButton.icon(
                    onPressed: _isSigningOut ? null : _signOut,
                    icon: _isSigningOut
                        ? SizedBox.square(
                            dimension: ResponsiveHelper.sp(context, 18),
                            child: CircularProgressIndicator(
                              strokeWidth: ResponsiveHelper.sp(context, 2),
                            ),
                          )
                        : Icon(
                            Icons.logout_rounded,
                            size: ResponsiveHelper.sp(context, 18),
                          ),
                    label: Text(
                      _isSigningOut ? 'Keluar...' : 'Logout',
                      style: TextStyle(
                        fontSize: ResponsiveHelper.sp(context, 14),
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFDC4654),
                      backgroundColor: Colors.white,
                      side: BorderSide(
                        color: const Color(0xFFF2C9CD),
                        width: ResponsiveHelper.sp(context, 1),
                      ),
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
                  _copyrightFooter(context),
                ],
              ),
            ),
          ],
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
                        await _openAddTransaction();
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
