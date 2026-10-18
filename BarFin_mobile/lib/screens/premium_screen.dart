import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../helpers/app_notification.dart';
import '../helpers/auth_error_mapper.dart';
import '../helpers/responsive_helper.dart';

const _premiumNavy = Color(0xFF0F172A);
const _premiumGold = Color(0xFFF59E0B);

class _LicenseDialog extends StatefulWidget {
  const _LicenseDialog();

  @override
  State<_LicenseDialog> createState() => _LicenseDialogState();
}

class _LicenseDialogState extends State<_LicenseDialog> {
  late final TextEditingController _controller;
  var _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _activateLicense() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      setState(() => _errorMessage = 'Silakan masuk terlebih dahulu.');
      return;
    }

    if (user.userMetadata?['is_premium'] == true) {
      setState(
        () => _errorMessage = 'Akun Anda sudah berstatus BarFin Premium.',
      );
      return;
    }

    final code = _controller.text.trim().toUpperCase();
    if (code.isEmpty) {
      setState(() => _errorMessage = 'Kode lisensi tidak boleh kosong');
      return;
    }

    final userCodes = [
      'premium_code',
      'premium_voucher_code',
      'license_code',
      'voucher_code',
    ]
        .map((key) => user.userMetadata?[key]?.toString().trim().toUpperCase())
        .whereType<String>();

    if (code != 'BARFINPRO2026' && !userCodes.contains(code)) {
      setState(() {
        _errorMessage = 'Kode lisensi atau voucher tidak valid.';
      });
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(
          data: {
            ...?user.userMetadata,
            'is_premium': true,
          },
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _errorMessage = AuthErrorMapper.messageFor(error);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSubmitting,
      child: AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            ResponsiveHelper.sp(context, 16),
          ),
        ),
        title: Text(
          'Masukkan Kode Lisensi',
          style: TextStyle(
            color: const Color(0xFF202A3B),
            fontSize: ResponsiveHelper.sp(context, 18),
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              textCapitalization: TextCapitalization.characters,
              autofocus: true,
              enabled: !_isSubmitting,
              decoration: InputDecoration(
                hintText: 'Masukkan kode lisensi Anda',
                hintStyle: TextStyle(
                  fontSize: ResponsiveHelper.sp(context, 13),
                  color: const Color(0xFF94A3B8),
                ),
                errorText: _errorMessage,
                errorMaxLines: 2,
                errorStyle: TextStyle(
                  fontSize: ResponsiveHelper.sp(context, 12),
                  height: 1.3,
                  color: const Color(0xFFEF4444),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    ResponsiveHelper.sp(context, 10),
                  ),
                ),
              ),
              onChanged: (_) {
                if (_errorMessage != null) {
                  setState(() => _errorMessage = null);
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed:
                _isSubmitting ? null : () => Navigator.of(context).pop(false),
            child: Text(
              'Batal',
              style: TextStyle(
                fontSize: ResponsiveHelper.sp(context, 14),
                color: const Color(0xFF64748B),
              ),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _premiumGold,
              foregroundColor: _premiumNavy,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  ResponsiveHelper.sp(context, 8),
                ),
              ),
            ),
            onPressed: _isSubmitting ? null : _activateLicense,
            child: _isSubmitting
                ? SizedBox.square(
                    dimension: ResponsiveHelper.sp(context, 16),
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: _premiumNavy,
                    ),
                  )
                : Text(
                    'Aktifkan',
                    style: TextStyle(
                      fontSize: ResponsiveHelper.sp(context, 14),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  Future<void> _openWhatsApp() async {
    final user = Supabase.instance.client.auth.currentUser;
    final message = user?.userMetadata?['is_premium'] == true
        ? 'Halo Admin BarFin, saya member BarFin Premium (${user?.email}), '
            'ingin konsultasi layanan VIP.'
        : 'Halo Admin BarFin, saya ingin membeli lisensi BarFin Premium '
            'Lifetime (Rp 49.000) untuk akun saya: ${user?.email}. '
            'Mohon info pembayarannya.';
    final uri = Uri.https(
      'wa.me',
      '/6281990608817',
      {'text': message},
    );

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        AppNotification.showError(
          context,
          'WhatsApp tidak dapat dibuka. Silakan coba lagi.',
        );
      }
    } catch (error) {
      if (mounted) {
        AppNotification.showError(
          context,
          'Gagal membuka WhatsApp: ${AuthErrorMapper.messageFor(error)}',
        );
      }
    }
  }

  Future<void> _showLicenseDialog() async {
    final activated = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _LicenseDialog(),
    );

    if (activated == true && mounted) {
      setState(() {});
      AppNotification.showSuccess(
        context,
        'Lisensi BarFin Premium berhasil diaktifkan!',
      );
    }
  }

  Widget _feature(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: ResponsiveHelper.hp(context, 1.5)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle_rounded,
            color: _premiumGold,
            size: ResponsiveHelper.sp(context, 20),
          ),
          SizedBox(width: ResponsiveHelper.wp(context, 3)),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.88),
                fontSize: ResponsiveHelper.sp(context, 14),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final isPremium = user?.userMetadata?['is_premium'] == true;
    final horizontalPadding = ResponsiveHelper.wp(context, 5.3);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0F1E3D), Color(0xFF090D1A)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            tooltip: 'Kembali',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          ),
          title: Text(
            'BarFin Premium',
            style: TextStyle(
              color: _premiumGold,
              fontSize: ResponsiveHelper.sp(context, 19),
              fontWeight: FontWeight.w700,
            ),
          ),
          centerTitle: true,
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
                  horizontalPadding,
                  ResponsiveHelper.hp(context, 2),
                  horizontalPadding,
                  ResponsiveHelper.hp(context, 4),
                ),
                children: [
                  Container(
                    width: ResponsiveHelper.sp(context, 96),
                    height: ResponsiveHelper.sp(context, 96),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _premiumGold.withValues(alpha: 0.15),
                      boxShadow: [
                        BoxShadow(
                          color: _premiumGold.withValues(alpha: 0.12),
                          blurRadius: ResponsiveHelper.sp(context, 32),
                          spreadRadius: ResponsiveHelper.sp(context, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.workspace_premium_rounded,
                      color: _premiumGold,
                      size: ResponsiveHelper.sp(context, 64),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.hp(context, 2.5)),
                  Text(
                    'Buka Potensi Penuh BarFin',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: ResponsiveHelper.sp(context, 24),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.hp(context, 1)),
                  Text(
                    'Kelola keuangan lebih cerdas tanpa batasan dengan akun '
                    'Premium selamanya.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: ResponsiveHelper.sp(context, 14),
                      height: 1.5,
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.hp(context, 3)),
                  Container(
                    padding: EdgeInsets.all(ResponsiveHelper.wp(context, 5)),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E3A8A), Color(0xFF0F172A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(
                        ResponsiveHelper.sp(context, 20),
                      ),
                      border: Border.all(
                        color: _premiumGold.withValues(alpha: 0.65),
                      ),
                    ),
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: ResponsiveHelper.wp(context, 3),
                          vertical: ResponsiveHelper.hp(context, 0.8),
                        ),
                        decoration: BoxDecoration(
                          color: _premiumGold.withValues(alpha: 0.13),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          isPremium
                              ? '👑 STATUS: MEMBER PREMIUM AKTIF'
                              : '👑 PROMO PERILISAN RESMI',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _premiumGold,
                            fontSize: ResponsiveHelper.sp(context, 11),
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      SizedBox(height: ResponsiveHelper.hp(context, 2)),
                      if (isPremium) ...[
                        Text(
                          'Lisensi Seumur Hidup (Lifetime)',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _premiumGold,
                            fontSize: ResponsiveHelper.sp(context, 21),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: ResponsiveHelper.hp(context, 0.8)),
                        Text(
                          'Semua fitur eksklusif BarFin telah aktif tanpa '
                          'batasan.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.72),
                            fontSize: ResponsiveHelper.sp(context, 13),
                          ),
                        ),
                      ] else ...[
                        Text(
                          'Rp 99.000',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.55),
                            fontSize: ResponsiveHelper.sp(context, 16),
                            decoration: TextDecoration.lineThrough,
                            decorationColor:
                                Colors.white.withValues(alpha: 0.55),
                          ),
                        ),
                        SizedBox(height: ResponsiveHelper.hp(context, 0.4)),
                        Text(
                          'Rp 49.000',
                          style: TextStyle(
                            color: _premiumGold,
                            fontSize: ResponsiveHelper.sp(context, 36),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: ResponsiveHelper.hp(context, 0.3)),
                        Text(
                          'Sekali bayar, aktif selamanya',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.72),
                            fontSize: ResponsiveHelper.sp(context, 13),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(height: ResponsiveHelper.hp(context, 3)),
                Text(
                  'FITUR EKSKLUSIF',
                  style: TextStyle(
                    color: _premiumGold,
                    fontSize: ResponsiveHelper.sp(context, 12),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
                SizedBox(height: ResponsiveHelper.hp(context, 1.5)),
                _feature('👑 Badge Eksklusif Premium di profil kamu.'),
                _feature(
                    '📑 Ekspor laporan keuangan Excel (.xlsx) tanpa batas.'),
                _feature('🎨 Kustomisasi kategori transaksi tanpa batasan.'),
                _feature(
                    '📅 Filter rentang tanggal transaksi bebas (Custom Date Range).'),
                _feature(
                    '🛒 Catat transaksi Multi-Kategori sekaligus (Split belanja supermarket/mall).'),
                _feature(
                  '⚡ Sinkronisasi cloud database Supabase prioritas tinggi.',
                ),
                _feature(
                  '🎧 Layanan Customer Service VIP langsung via WhatsApp.',
                ),
                SizedBox(height: ResponsiveHelper.hp(context, 1)),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _openWhatsApp,
                    icon: Icon(
                      isPremium
                          ? Icons.support_agent_rounded
                          : Icons.chat_rounded,
                    ),
                    label: Text(
                      isPremium
                          ? 'Hubungi Customer Service VIP via WhatsApp'
                          : 'Beli Lisensi Premium via WhatsApp',
                      textAlign: TextAlign.center,
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: _premiumGold,
                      foregroundColor: _premiumNavy,
                      padding: EdgeInsets.symmetric(
                        vertical: ResponsiveHelper.hp(context, 1.8),
                      ),
                      textStyle: TextStyle(
                        fontSize: ResponsiveHelper.sp(context, 14),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                if (!isPremium)
                  TextButton(
                    onPressed: _showLicenseDialog,
                    child: Text(
                      'Punya kode lisensi / voucher? Masukkan di sini',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.76),
                        fontSize: ResponsiveHelper.sp(context, 12),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
}
