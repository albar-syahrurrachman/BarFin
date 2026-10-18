import 'package:flutter/material.dart';

import '../helpers/responsive_helper.dart';

class TermsLicenseScreen extends StatelessWidget {
  const TermsLicenseScreen({super.key});

  static const _sections = [
    (
      'Hak Cipta & Kepemilikan Intelektual',
      'Hak cipta penuh atas aplikasi BarFin, mencakup nama merek, kode '
          'sumber, struktur basis data, aset grafis, dan desain antarmuka '
          'adalah milik sah Albar Syahrurrachman.',
    ),
    (
      'Ketentuan Lisensi Komersial',
      'Aplikasi ini dilisensikan kepada pengguna untuk keperluan pengelolaan '
          'keuangan pribadi atau usaha. Dilarang keras merekayasa balik '
          '(reverse-engineering), membajak, menggandakan, mendistribusikan '
          'ulang, atau menjual kembali (reselling) tanpa izin tertulis dari '
          'pemilik hak cipta.',
    ),
    (
      'Tanggung Jawab Akun',
      'Pengguna bertanggung jawab menjaga keamanan kredensial akun dan '
          'perangkat masing-masing.',
    ),
    (
      'Ketentuan Layanan',
      'Pengembang berkomitmen menjaga keandalan dan ketersediaan aplikasi '
          'dengan pembaruan sistem berkala.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3B82F6),
        foregroundColor: Colors.white,
        title: Text(
          'Syarat & Ketentuan',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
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
                for (final section in _sections) ...[
                  _TermsSectionCard(title: section.$1, body: section.$2),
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

class _TermsSectionCard extends StatelessWidget {
  const _TermsSectionCard({required this.title, required this.body});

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
