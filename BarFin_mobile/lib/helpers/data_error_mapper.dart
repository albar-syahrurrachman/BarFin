import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' show ClientException;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_error_mapper.dart';

class DataErrorMapper {
  const DataErrorMapper._();

  static String messageFor(Object error) {
    debugPrint('[DataErrorMapper] $error');

    if (error is AuthException) {
      return AuthErrorMapper.messageFor(error);
    }

    if (error is SocketException ||
        error is TimeoutException ||
        error is ClientException ||
        error is AuthRetryableFetchException) {
      return 'Tidak ada koneksi internet. Periksa jaringanmu dan coba lagi.';
    }

    if (error is PostgrestException) {
      final code = error.code;
      final message = error.message.toLowerCase();
      if (code == '42501' || message.contains('row-level security')) {
        return 'Kamu tidak memiliki izin untuk melakukan ini.';
      }
      if (code == '23503') {
        return 'Kategori tidak valid. Muat ulang lalu coba lagi.';
      }
      if (code == '23502' || code == '22003' || code == '22P02') {
        return 'Data tidak valid. Periksa nominal dan isian lainnya.';
      }
      return 'Terjadi kesalahan. Silakan coba lagi.';
    }

    return 'Terjadi kesalahan. Silakan coba lagi.';
  }
}
