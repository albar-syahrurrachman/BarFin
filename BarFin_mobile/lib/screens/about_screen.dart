import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../helpers/app_version_helper.dart';
import '../helpers/responsive_helper.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _royalBlue = Color(0xFF3B82F6);
  static const _ink = Color(0xFF202A3B);
  static const _muted = Color(0xFF788397);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: _royalBlue,
        foregroundColor: Colors.white,
        title: Text(
          'Tentang BarFin',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: ResponsiveHelper.sp(context, 18),
          ),
        ),
        elevation: 0,
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: ResponsiveHelper.maxContentWidth(context),
            ),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                ResponsiveHelper.wp(context, 5.3),
                ResponsiveHelper.hp(context, 2),
                ResponsiveHelper.wp(context, 5.3),
                ResponsiveHelper.hp(context, 4),
              ),
              children: [
                _buildBrandHeader(context),
                SizedBox(height: ResponsiveHelper.hp(context, 2.5)),
                Text(
                  'BarFin adalah aplikasi pencatat keuangan pribadi cerdas yang '
                  'dirancang untuk membantu kamu memonitor pemasukan, '
                  'mengendalikan pengeluaran, dan mengelola arus kas bulanan '
                  'secara mudah, aman, dan terpercaya.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _muted,
                    fontSize: ResponsiveHelper.sp(context, 14),
                    height: 1.55,
                  ),
                ),
                SizedBox(height: ResponsiveHelper.hp(context, 3)),
                _sectionLabel(context, 'FITUR UTAMA'),
                SizedBox(height: ResponsiveHelper.hp(context, 1.2)),
                _buildFeaturesCard(context),
                SizedBox(height: ResponsiveHelper.hp(context, 2.5)),
                _sectionLabel(context, 'PENGEMBANG'),
                SizedBox(height: ResponsiveHelper.hp(context, 1.2)),
                _buildDeveloperCard(context),
                SizedBox(height: ResponsiveHelper.hp(context, 2)),
                Text(
                  '© 2026 BarFin by Albar Syahrurrachman. All rights reserved.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color(0xFF94A3B8),
                    fontSize: ResponsiveHelper.sp(context, 11),
                  ),
                ),
                SizedBox(height: ResponsiveHelper.hp(context, 1)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBrandHeader(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(ResponsiveHelper.wp(context, 3)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(
              ResponsiveHelper.sp(context, 22),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1E3A8A).withValues(alpha: 0.10),
                blurRadius: ResponsiveHelper.sp(context, 20),
                offset: Offset(0, ResponsiveHelper.hp(context, 0.8)),
              ),
            ],
          ),
          child: Image.asset(
            'assets/images/app_icon.png',
            width: ResponsiveHelper.sp(context, 76),
            height: ResponsiveHelper.sp(context, 76),
          ),
        ),
        SizedBox(height: ResponsiveHelper.hp(context, 1.8)),
        Text(
          'BarFin',
          style: TextStyle(
            color: _ink,
            fontSize: ResponsiveHelper.sp(context, 28),
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: ResponsiveHelper.hp(context, 0.4)),
        Text(
          'Smart Personal Financial Tracker',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _muted,
            fontSize: ResponsiveHelper.sp(context, 14),
          ),
        ),
        SizedBox(height: ResponsiveHelper.hp(context, 1.2)),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveHelper.wp(context, 3.5),
            vertical: ResponsiveHelper.hp(context, 0.7),
          ),
          decoration: BoxDecoration(
            color: _royalBlue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(100),
          ),
          child: Text(
            AppVersionHelper.currentVersionLabel,
            style: TextStyle(
              color: _royalBlue,
              fontSize: ResponsiveHelper.sp(context, 12),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionLabel(BuildContext context, String label) {
    return Text(
      label,
      style: TextStyle(
        color: _muted,
        fontSize: ResponsiveHelper.sp(context, 11),
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
    );
  }

  Widget _buildFeaturesCard(BuildContext context) {
    const features = [
      (
        Icons.bolt_rounded,
        Color(0xFFF59E0B),
        'Pencatatan Cepat & Realtime',
        'Sinkronisasi instan ke cloud database Supabase.',
      ),
      (
        Icons.insights_rounded,
        Color(0xFF3B82F6),
        'Filter Bulanan & Subtotal Harian',
        'Visualisasi arus kas per hari dan per bulan secara transparan.',
      ),
      (
        Icons.table_chart_rounded,
        Color(0xFF10B981),
        'Ekspor Laporan Excel',
        'Unduh laporan berformat .xlsx otomatis rapi kapan saja.',
      ),
      (
        Icons.lock_outline_rounded,
        Color(0xFF4F46E5),
        'Privasi & Keamanan Data',
        'Dilindungi autentikasi dan enkripsi row-level security.',
      ),
    ];

    return _whiteCard(
      context,
      Column(
        children: [
          for (var index = 0; index < features.length; index++) ...[
            _FeatureItem(
              icon: features[index].$1,
              color: features[index].$2,
              title: features[index].$3,
              description: features[index].$4,
            ),
            if (index < features.length - 1)
              Padding(
                padding: EdgeInsets.only(
                  left: ResponsiveHelper.wp(context, 14),
                ),
                child: Divider(
                  height: ResponsiveHelper.hp(context, 2.5),
                  color: const Color(0xFFF1F5F9),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildDeveloperCard(BuildContext context) {
    return _whiteCard(
      context,
      Row(
        children: [
          const _IconBadge(
            icon: Icons.code_rounded,
            color: _royalBlue,
          ),
          SizedBox(width: ResponsiveHelper.wp(context, 3.5)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dibuat & Dikembangkan oleh',
                  style: TextStyle(
                    color: _muted,
                    fontSize: ResponsiveHelper.sp(context, 12),
                  ),
                ),
                SizedBox(height: ResponsiveHelper.hp(context, 0.4)),
                Text(
                  'Albar Syahrurrachman',
                  style: TextStyle(
                    color: _ink,
                    fontSize: ResponsiveHelper.sp(context, 14),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: ResponsiveHelper.hp(context, 0.5)),
                _contactLink(
                  context,
                  icon: Icons.chat_rounded,
                  label: '0819-9060-8817',
                  color: const Color(0xFF16A34A),
                  backgroundColor: const Color(0xFFDCFCE7),
                  url:
                      'https://wa.me/6281990608817?text=Halo%20Albar%2C%20saya%20pengguna%20BarFin.',
                ),
                _contactLink(
                  context,
                  icon: Icons.email_rounded,
                  label: 'albars2020@gmail.com',
                  color: const Color(0xFF0284C7),
                  backgroundColor: const Color(0xFFE0F2FE),
                  url:
                      'mailto:albars2020@gmail.com?subject=Tanya%20Pengembang%20BarFin',
                ),
                _contactLink(
                  context,
                  icon: Icons.camera_alt_rounded,
                  label: '@with.abey',
                  color: const Color(0xFFDB2777),
                  backgroundColor: const Color(0xFFFCE7F3),
                  url: 'https://www.instagram.com/with.abey',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _contactLink(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required Color backgroundColor,
    required String url,
  }) {
    return Padding(
      padding: EdgeInsets.only(top: ResponsiveHelper.hp(context, 0.35)),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _launchContact(context, url),
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 15, color: color),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _ink,
                      fontSize: ResponsiveHelper.sp(context, 11),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _launchContact(BuildContext context, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final launched = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!launched) _showContactLaunchError(messenger);
    } on Exception {
      _showContactLaunchError(messenger);
    }
  }

  void _showContactLaunchError(ScaffoldMessengerState messenger) {
    if (!messenger.mounted) return;
    messenger.showSnackBar(
      const SnackBar(content: Text('Tidak dapat membuka tautan kontak.')),
    );
  }

  Widget _whiteCard(BuildContext context, Widget child) {
    return Container(
      padding: EdgeInsets.all(ResponsiveHelper.wp(context, 4.3)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(ResponsiveHelper.sp(context, 16)),
        border: Border.all(color: const Color(0xFFE8EDF5)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E3A8A).withValues(alpha: 0.04),
            blurRadius: ResponsiveHelper.sp(context, 14),
            offset: Offset(0, ResponsiveHelper.hp(context, 0.5)),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _IconBadge(icon: icon, color: color),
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
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: ResponsiveHelper.hp(context, 0.4)),
              Text(
                description,
                style: TextStyle(
                  color: const Color(0xFF788397),
                  fontSize: ResponsiveHelper.sp(context, 12),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({
    required this.icon,
    required this.color,
  });

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final size = ResponsiveHelper.wp(context, 10).clamp(38.0, 44.0).toDouble();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(ResponsiveHelper.sp(context, 12)),
      ),
      child: Icon(icon, color: color, size: ResponsiveHelper.sp(context, 21)),
    );
  }
}
