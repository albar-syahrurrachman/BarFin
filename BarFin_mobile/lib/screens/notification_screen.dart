import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../helpers/app_notification.dart';
import '../helpers/responsive_helper.dart';
import '../widgets/announcement_dialog.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  static const _royalBlue = Color(0xFF3B82F6);
  static const _navyDark = Color(0xFF1E3A8A);

  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _notifications = [];

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await Supabase.instance.client
          .from('app_announcements')
          .select(
            'id, title, message, type, action_url, action_label, created_at',
          )
          .eq('is_active', true)
          .order('created_at', ascending: false);

      final list = List<Map<String, dynamic>>.from(response);

      if (mounted) {
        setState(() {
          _notifications = list;
          _isLoading = false;
        });
      }

      // Tandai notifikasi terbaru telah dilihat
      if (list.isNotEmpty) {
        final latestId = list.first['id']?.toString();
        if (latestId != null && latestId.isNotEmpty) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('last_seen_announcement_id', latestId);
        }
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = error.toString();
        });
        AppNotification.showError(
          context,
          'Gagal memuat notifikasi: ${error.toString()}',
        );
      }
    }
  }

  Future<bool> _launchUrl(String value) async {
    final uri = Uri.tryParse(value);
    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty) {
      if (mounted) {
        AppNotification.showError(context, 'Tautan notifikasi tidak valid.');
      }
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

  IconData _getTypeIcon(String type) {
    switch (type.toLowerCase()) {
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

  String _getTypeLabel(String type) {
    switch (type.toLowerCase()) {
      case 'update':
        return 'PEMBARUAN APLIKASI';
      case 'maintenance':
        return 'PEMELIHARAAN SISTEM';
      case 'bugfix':
        return 'PERBAIKAN BUG';
      default:
        return 'INFORMASI SISTEM';
    }
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'update':
        return const Color(0xFF2563EB);
      case 'maintenance':
        return const Color(0xFFD97706);
      case 'bugfix':
        return const Color(0xFF059669);
      default:
        return const Color(0xFF3B82F6);
    }
  }

  Color _getTypeBackgroundColor(String type) {
    switch (type.toLowerCase()) {
      case 'update':
        return const Color(0xFFEFF6FF);
      case 'maintenance':
        return const Color(0xFFFEF3C7);
      case 'bugfix':
        return const Color(0xFFECFDF5);
      default:
        return const Color(0xFFF1F5F9);
    }
  }

  String _formatDateTime(dynamic value) {
    if (value == null) return '';
    try {
      final date = DateTime.parse(value.toString()).toLocal();
      return DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(date);
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: _royalBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Notifikasi',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: ResponsiveHelper.sp(context, 18),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: ResponsiveHelper.maxContentWidth(context),
            ),
            child: _buildBody(),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: _royalBlue,
        ),
      );
    }

    if (_errorMessage != null && _notifications.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(ResponsiveHelper.wp(context, 6)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: Color(0xFFEF4444),
              ),
              const SizedBox(height: 12),
              Text(
                'Gagal memuat notifikasi',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: ResponsiveHelper.sp(context, 16),
                  color: const Color(0xFF202A3B),
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: _fetchNotifications,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _royalBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_notifications.isEmpty) {
      return RefreshIndicator(
        onRefresh: _fetchNotifications,
        color: _royalBlue,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveHelper.wp(context, 8),
                    vertical: ResponsiveHelper.hp(context, 5),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFDBEAFE),
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.notifications_none_rounded,
                          size: 46,
                          color: _royalBlue,
                        ),
                      ),
                      SizedBox(height: ResponsiveHelper.hp(context, 2.5)),
                      Text(
                        'Belum Ada Notifikasi',
                        style: TextStyle(
                          color: const Color(0xFF202A3B),
                          fontSize: ResponsiveHelper.sp(context, 17),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: ResponsiveHelper.hp(context, 1)),
                      Text(
                        'Semua pengumuman sistem, info pembaruan fitur, dan pemberitahuan penting akan ditampilkan di sini.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: const Color(0xFF788397),
                          fontSize: ResponsiveHelper.sp(context, 13),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchNotifications,
      color: _royalBlue,
      child: ListView.separated(
        padding: EdgeInsets.fromLTRB(
          ResponsiveHelper.wp(context, 4.5),
          ResponsiveHelper.hp(context, 2),
          ResponsiveHelper.wp(context, 4.5),
          ResponsiveHelper.hp(context, 3),
        ),
        itemCount: _notifications.length,
        separatorBuilder: (_, __) =>
            SizedBox(height: ResponsiveHelper.hp(context, 1.6)),
        itemBuilder: (context, index) {
          final item = _notifications[index];
          return _buildNotificationCard(item);
        },
      ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> item) {
    final type = item['type']?.toString() ?? 'info';
    final title = item['title']?.toString() ?? 'Notifikasi';
    final message = item['message']?.toString() ?? '';
    final actionUrl = item['action_url']?.toString();
    final actionLabel = item['action_label']?.toString().trim();
    final dateStr = _formatDateTime(item['created_at']);

    final typeColor = _getTypeColor(type);
    final typeBg = _getTypeBackgroundColor(type);
    final typeIcon = _getTypeIcon(type);
    final typeLabel = _getTypeLabel(type);

    return InkWell(
      onTap: () {
        // Buka AnnouncementDialog jika diketuk untuk melihat modal penuh
        showDialog<void>(
          context: context,
          barrierDismissible: true,
          builder: (_) => AnnouncementDialog(
            announcement: item,
            onLaunchAction: _launchUrl,
          ),
        );
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: EdgeInsets.all(ResponsiveHelper.wp(context, 4.5)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: typeBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: typeColor.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(typeIcon, size: 14, color: typeColor),
                      const SizedBox(width: 6),
                      Text(
                        typeLabel,
                        style: TextStyle(
                          color: typeColor,
                          fontSize: ResponsiveHelper.sp(context, 10.5),
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                if (dateStr.isNotEmpty)
                  Text(
                    dateStr,
                    style: TextStyle(
                      color: const Color(0xFF94A3B8),
                      fontSize: ResponsiveHelper.sp(context, 11),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
            SizedBox(height: ResponsiveHelper.hp(context, 1.4)),
            Text(
              title,
              style: TextStyle(
                color: const Color(0xFF1E293B),
                fontSize: ResponsiveHelper.sp(context, 15.5),
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
            SizedBox(height: ResponsiveHelper.hp(context, 0.8)),
            Text(
              message,
              style: TextStyle(
                color: const Color(0xFF475569),
                fontSize: ResponsiveHelper.sp(context, 13),
                height: 1.5,
              ),
            ),
            if (actionUrl != null && actionUrl.trim().isNotEmpty) ...[
              SizedBox(height: ResponsiveHelper.hp(context, 1.8)),
              Align(
                alignment: Alignment.centerLeft,
                child: ElevatedButton.icon(
                  onPressed: () => _launchUrl(actionUrl),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _navyDark,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.open_in_new_rounded, size: 15),
                  label: Text(
                    actionLabel?.isNotEmpty == true
                        ? actionLabel!
                        : 'Buka Tautan',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: ResponsiveHelper.sp(context, 12.5),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
