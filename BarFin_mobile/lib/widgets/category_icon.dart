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
    this.iconName,
    this.size = 22.0,
    this.color,
  });

  final String category;
  final String? iconName;
  final double size;
  final Color? color;

  static const List<Map<String, dynamic>> presetIcons = [
    {
      'key': 'restaurant',
      'label': 'Makanan',
      'icon': Icons.restaurant,
      'color': Color(0xFFE18A37)
    },
    {
      'key': 'coffee',
      'label': 'Kopi & Cafe',
      'icon': Icons.local_cafe_rounded,
      'color': Color(0xFF8D6E63)
    },
    {
      'key': 'shopping_bag',
      'label': 'Belanja',
      'icon': Icons.shopping_bag_rounded,
      'color': Color(0xFFB34878)
    },
    {
      'key': 'directions_car',
      'label': 'Transport',
      'icon': Icons.directions_car_rounded,
      'color': Color(0xFF3977C3)
    },
    {
      'key': 'home',
      'label': 'Tempat Tinggal',
      'icon': Icons.home_rounded,
      'color': Color(0xFF6366F1)
    },
    {
      'key': 'receipt_long',
      'label': 'Tagihan',
      'icon': Icons.receipt_long_rounded,
      'color': Color(0xFF7658B6)
    },
    {
      'key': 'movie',
      'label': 'Hiburan',
      'icon': Icons.movie_rounded,
      'color': Color(0xFF10B981)
    },
    {
      'key': 'fitness_center',
      'label': 'Olahraga',
      'icon': Icons.fitness_center_rounded,
      'color': Color(0xFFEF4444)
    },
    {
      'key': 'medical_services',
      'label': 'Kesehatan',
      'icon': Icons.medical_services_rounded,
      'color': Color(0xFF06B6D4)
    },
    {
      'key': 'school',
      'label': 'Pendidikan',
      'icon': Icons.school_rounded,
      'color': Color(0xFF3B82F6)
    },
    {
      'key': 'pets',
      'label': 'Hewan',
      'icon': Icons.pets_rounded,
      'color': Color(0xFFF59E0B)
    },
    {
      'key': 'flight',
      'label': 'Liburan',
      'icon': Icons.flight_rounded,
      'color': Color(0xFF0EA5E9)
    },
    {
      'key': 'payments',
      'label': 'Gaji',
      'icon': Icons.payments_rounded,
      'color': Color(0xFF10B981)
    },
    {
      'key': 'trending_up',
      'label': 'Investasi',
      'icon': Icons.trending_up_rounded,
      'color': Color(0xFF10B981)
    },
    {
      'key': 'card_giftcard',
      'label': 'Hadiah / Bonus',
      'icon': Icons.card_giftcard_rounded,
      'color': Color(0xFFEC4899)
    },
    {
      'key': 'grid_view',
      'label': 'Lainnya',
      'icon': Icons.grid_view_rounded,
      'color': Color(0xFF64748B)
    },
  ];

  static IconData iconForKey(String? key) {
    if (key == null) return Icons.grid_view_rounded;
    for (final item in presetIcons) {
      if (item['key'] == key) return item['icon'] as IconData;
    }
    return Icons.grid_view_rounded;
  }

  static Color colorForKey(String? key) {
    if (key == null) return const Color(0xFF3B82F6);
    for (final item in presetIcons) {
      if (item['key'] == key) return item['color'] as Color;
    }
    return const Color(0xFF3B82F6);
  }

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
  static IconData defaultIcon(String category, [String? explicitIcon]) {
    if (isPresetKey(explicitIcon)) {
      return iconForKey(explicitIcon);
    }
    final normalized = category.toLowerCase().trim();
    if (normalized.contains('makan') || normalized.contains('minum')) {
      return Icons.restaurant;
    }
    if (normalized.contains('kopi') || normalized.contains('cafe')) {
      return Icons.local_cafe_rounded;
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
    if (normalized.contains('olahraga') || normalized.contains('gym')) {
      return Icons.fitness_center_rounded;
    }
    if (normalized.contains('hewan') || normalized.contains('pet')) {
      return Icons.pets_rounded;
    }
    if (normalized.contains('liburan') || normalized.contains('wisata')) {
      return Icons.flight_rounded;
    }
    return Icons.grid_view_rounded;
  }

  /// Warna default kategori
  static Color defaultColor(String category, [String? explicitIcon]) {
    if (isPresetKey(explicitIcon)) {
      return colorForKey(explicitIcon);
    }
    final normalized = category.toLowerCase().trim();
    if (normalized.contains('makan') || normalized.contains('minum')) {
      return const Color(0xFFE18A37);
    }
    if (normalized.contains('kopi') || normalized.contains('cafe')) {
      return const Color(0xFF8D6E63);
    }
    if (normalized.contains('transport')) return const Color(0xFF3977C3);
    if (normalized.contains('belanja')) return const Color(0xFFB34878);
    if (normalized.contains('rumah') || normalized.contains('tempat tinggal')) {
      return const Color(0xFF6366F1);
    }
    if (normalized.contains('tagihan') || normalized.contains('utilitas')) {
      return const Color(0xFF7658B6);
    }
    if (normalized.contains('hiburan')) return const Color(0xFF10B981);
    if (normalized.contains('gaji') || normalized.contains('bonus')) {
      return const Color(0xFF10B981);
    }
    if (normalized.contains('olahraga') || normalized.contains('gym')) {
      return const Color(0xFFEF4444);
    }
    if (normalized.contains('kesehatan')) return const Color(0xFF06B6D4);
    if (normalized.contains('pendidikan')) return const Color(0xFF3B82F6);
    if (normalized.contains('hewan') || normalized.contains('pet')) {
      return const Color(0xFFF59E0B);
    }
    if (normalized.contains('liburan') || normalized.contains('wisata')) {
      return const Color(0xFF0EA5E9);
    }
    if (normalized.contains('invest')) return const Color(0xFF10B981);
    if (normalized.contains('hadiah')) return const Color(0xFFEC4899);
    return const Color(0xFF3B82F6);
  }

  static bool isPresetKey(String? key) {
    if (key == null || key.isEmpty) return false;
    for (final item in presetIcons) {
      if (item['key'] == key) return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    // Kategori kustom dengan pilihan ikon preset eksplisit
    if (iconName != null && isPresetKey(iconName)) {
      final explicitIcon = defaultIcon(category, iconName);
      final explicitColor = color ?? defaultColor(category, iconName);
      return Icon(
        explicitIcon,
        size: size,
        color: explicitColor,
      );
    }

    // Kategori bawaan: selalu prioritaskan aset gambar PNG asli BarFin
    final path = assetPathFor(category);
    final fallbackIcon = defaultIcon(category, iconName);
    final iconColor = color ?? defaultColor(category, iconName);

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
