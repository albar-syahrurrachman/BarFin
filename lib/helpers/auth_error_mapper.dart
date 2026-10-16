import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' show ClientException;
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthErrorMapper {
  const AuthErrorMapper._();

  static bool isEmailNotConfirmed(Object error) {
    if (error is! AuthException) return false;
    final details = _detailsFor(error);
    return _matches(details, [
      'email_not_confirmed',
      'email not confirmed',
      'email is not confirmed',
    ]);
  }

  static bool isEmailAlreadyRegistered(Object error) {
    if (error is! AuthException) return false;
    final details = _detailsFor(error);
    return _matches(details, [
      'user_already_exists',
      'email_exists',
      'already registered',
      'already been registered',
      'user already registered',
    ]);
  }

  static String messageFor(Object error) {
    if (error is AuthRetryableFetchException ||
        error is SocketException ||
        error is TimeoutException ||
        error is ClientException) {
      return 'Tidak ada koneksi internet. Periksa jaringanmu dan coba lagi.';
    }

    if (error is! AuthException) {
      return 'Terjadi kesalahan. Silakan coba lagi.';
    }

    final details = _detailsFor(error);

    if (_matches(details, [
      'user_already_exists',
      'email_exists',
      'already registered',
      'already been registered',
      'user already registered',
    ])) {
      return 'Email ini sudah terdaftar. Silakan masuk.';
    }
    if (_matches(details, [
      'weak_password',
      'password should be',
      'password is too weak',
      'weak password',
    ])) {
      return 'Password terlalu lemah. Gunakan password yang lebih kuat.';
    }
    if (_matches(details, [
      'email_address_invalid',
      'invalid_email',
      'invalid email',
      'email address is invalid',
    ])) {
      return 'Format email tidak valid.';
    }
    if (_matches(details, [
      'over_request_rate_limit',
      'over_email_send_rate_limit',
      'rate limit',
      'too many requests',
    ])) {
      return 'Terlalu banyak percobaan. Coba lagi beberapa saat.';
    }
    if (_matches(details, [
      'signup_disabled',
      'signups not allowed',
      'signup is disabled',
      'signups are disabled',
    ])) {
      return 'Pendaftaran sedang dinonaktifkan. Silakan coba lagi nanti.';
    }
    if (_matches(details, [
      'email_not_confirmed',
      'email not confirmed',
      'email is not confirmed',
    ])) {
      return 'Email belum diverifikasi. Cek kotak masuk atau kirim ulang email verifikasi.';
    }
    if (_matches(details, [
      'invalid_credentials',
      'invalid login credentials',
      'email or password is incorrect',
      'invalid password',
    ])) {
      return 'Email atau password salah.';
    }

    return 'Terjadi kesalahan. Silakan coba lagi.';
  }

  static String _detailsFor(AuthException error) {
    final code = error.code?.toLowerCase() ?? '';
    final message = error.message.toLowerCase();
    return '$code $message';
  }

  static bool _matches(String value, List<String> terms) {
    return terms.any(value.contains);
  }
}
