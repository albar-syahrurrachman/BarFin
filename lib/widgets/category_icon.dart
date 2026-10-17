import 'package:flutter/material.dart';

/// Widget untuk menampilkan ikon kategori transaksi.
///
/// Jika file gambar `.png` kustom ditemukan di folder `assets/icons/categories/`,
/// gambar tersebut akan otomatis ditampilkan. Jika file belum ada,
/// widget akan otomatis menggunakan ikon Material Icons bawaan sebagai fallback.
class CategoryIcon extends StatelessWidget {
  const CategoryIcon({
    super.key,
    required this.category,
    this.size = 22.0,
    this.color,
  });

  final String category;
  final double size;
  final Color? color;

  /// Memetakan nama kategori ke path file PNG
  static String? assetPathFor(String category) {
    final normalized = category.toLowerCase().trim();
    if (normalized.contains('makan') || normalized.contains('minum')) {
      return 'assets/icons/categories/makanan.png';
    }
    if (normalized.contains('transport')) {
      return 'assets/icons/categories/transportasi.png';
    }
    if (normalized.contains('belanja')) {
      return 'assets/icons/categories/belanja.png';
    }
    if (normalized.contains('tagihan') || normalized.contains('utilitas')) {
      return 'assets/icons/categories/tagihan.png';
    }
    if (normalized.contains('hiburan')) {
      return 'assets/icons/categories/hiburan.png';
    }
    if (normalized.contains('gaji')) {
      return 'assets/icons/categories/gaji.png';
    }
    if (normalized.contains('bonus')) {
      return 'assets/icons/categories/bonus.png';
    }
    if (normalized.contains('invest')) {
      return 'assets/icons/categories/investasi.png';
    }
    if (normalized.contains('kesehatan')) {
      return 'assets/icons/categories/kesehatan.png';
    }
    if (normalized.contains('pendidikan')) {
      return 'assets/icons/categories/pendidikan.png';
    }
    return 'assets/icons/categories/lainnya.png';
  }

  /// Ikon Material Icons bawaan sebagai fallback
  static IconData defaultIcon(String category) {
    final normalized = category.toLowerCase().trim();
    if (normalized.contains('makan') || normalized.contains('minum')) {
      return Icons.restaurant;
    }
    if (normalized.contains('transport')) return Icons.directions_car;
    if (normalized.contains('belanja')) return Icons.shopping_bag;
    if (normalized.contains('tagihan') || normalized.contains('utilitas')) {
      return Icons.receipt_long;
    }
    if (normalized.contains('hiburan')) return Icons.movie;
    if (normalized.contains('gaji')) return Icons.payments_outlined;
    if (normalized.contains('bonus')) return Icons.card_giftcard;
    if (normalized.contains('invest')) return Icons.trending_up;
    if (normalized.contains('kesehatan')) {
      return Icons.medical_services_outlined;
    }
    if (normalized.contains('pendidikan')) return Icons.school_outlined;
    return Icons.grid_view_rounded;
  }

  /// Warna default kategori
  static Color defaultColor(String category) {
    final normalized = category.toLowerCase().trim();
    if (normalized.contains('makan') || normalized.contains('minum')) {
      return const Color(0xFFE18A37);
    }
    if (normalized.contains('transport')) return const Color(0xFF3977C3);
    if (normalized.contains('belanja')) return const Color(0xFFB34878);
    if (normalized.contains('tagihan') || normalized.contains('utilitas')) {
      return const Color(0xFF7658B6);
    }
    if (normalized.contains('hiburan')) return const Color(0xFF10B981);
    if (normalized.contains('gaji') || normalized.contains('bonus')) {
      return const Color(0xFF10B981);
    }
    return const Color(0xFF3B82F6);
  }

  @override
  Widget build(BuildContext context) {
    final path = assetPathFor(category);
    final fallbackIcon = defaultIcon(category);
    final iconColor = color ?? defaultColor(category);

    if (path != null) {
      return Image.asset(
        path,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            fallbackIcon,
            size: size,
            color: iconColor,
          );
        },
      );
    }

    return Icon(
      fallbackIcon,
      size: size,
      color: iconColor,
    );
  }
}
