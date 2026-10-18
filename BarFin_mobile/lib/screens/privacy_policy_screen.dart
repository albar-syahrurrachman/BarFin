import 'package:flutter/material.dart';

import '../helpers/responsive_helper.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const _sections = [
    (
      'Komitmen Privasi',
      'BarFin menghargai privasi keuangan setiap pengguna. Kami tidak pernah '
          'menjual atau membagikan riwayat data keuangan kepada pihak ketiga '
          'atau pengiklan mana pun.',
    ),
    (
      'Keamanan Data & Enkripsi',
      'Data disimpan di Supabase Cloud Database yang dilindungi enkripsi '
          'standar industri dan Row-Level Security (RLS), sehingga hanya akun '
          'pemilik yang memiliki akses ke catatannya.',
    ),
    (
      'Kerahasiaan Kata Sandi',
      'Password dilindungi algoritma hashing modern sehingga tidak dapat '
          'dibaca oleh siapa pun.',
    ),
    (
      'Penyimpanan Lokal & Media',
      'Izin penyimpanan dan kamera hanya digunakan untuk memilih serta '
          'memotong foto profil atas kendali penuh pengguna.',
    ),
    (
      'Hak Pengguna',
      'Pengguna berhak mengubah profil, menghapus foto profil, atau '
          'memperbarui kata sandi kapan saja secara mandiri.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3B82F6),
        foregroundColor: Colors.white,
        title: const Text(
          'Kebijakan Privasi',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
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
                for (final section in _sections) ...[
                  _PrivacySectionCard(title: section.$1, body: section.$2),
                  SizedBox(height: ResponsiveHelper.hp(context, 1.5)),
                ],
                Padding(
                  padding: EdgeInsets.only(
                    top: ResponsiveHelper.hp(context, 1),
                    bottom: ResponsiveHelper.hp(context, 1),
                  ),
                  child: Text(
                    '© 2026 BarFin by Albar Syahrurrachman. All rights reserved.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: const Color(0xFF94A3B8),
                      fontSize: ResponsiveHelper.sp(context, 11),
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
}

class _PrivacySectionCard extends StatelessWidget {
  const _PrivacySectionCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(ResponsiveHelper.wp(context, 4.3)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(ResponsiveHelper.sp(context, 16)),
        border: Border.all(color: const Color(0xFFE8EDF5)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E3A8A).withValues(alpha: 0.04),
            blurRadius: ResponsiveHelper.sp(context, 12),
            offset: Offset(0, ResponsiveHelper.hp(context, 0.5)),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: const Color(0xFF202A3B),
              fontSize: ResponsiveHelper.sp(context, 15),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: ResponsiveHelper.hp(context, 0.8)),
          Text(
            body,
            style: TextStyle(
              color: const Color(0xFF788397),
              fontSize: ResponsiveHelper.sp(context, 13),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
