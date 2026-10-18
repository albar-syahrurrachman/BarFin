import 'package:package_info_plus/package_info_plus.dart';

/// Helper untuk membaca versi aplikasi secara dinamis dari pubspec.yaml
class AppVersionHelper {
  static String? _cachedVersion;

  /// Inisialisasi awal saat aplikasi mulai berjalan
  static Future<void> init() async {
    try {
      final info = await PackageInfo.fromPlatform();
      _cachedVersion = info.version;
    } catch (_) {
      _cachedVersion = '1.0.0';
    }
  }

  /// Mengambil nomor versi murni (contoh: "1.0.0")
  static String get currentVersion => _cachedVersion ?? '1.0.0';

  /// Mengambil nomor versi dengan prefix 'v' (contoh: "v1.0.0")
  static String get currentVersionTag => 'v$currentVersion';

  /// Mengambil label versi lengkap untuk halaman Tentang (contoh: "Versi 1.0.0 (Rilis Resmi)")
  static String get currentVersionLabel => 'Versi $currentVersion (Rilis Resmi)';
}
