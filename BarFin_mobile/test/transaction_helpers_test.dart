import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:albarfin_ai/helpers/data_error_mapper.dart';
import 'package:albarfin_ai/helpers/date_formatter.dart';
import 'package:albarfin_ai/helpers/rupiah_input_formatter.dart';
import 'package:albarfin_ai/helpers/transaction_category_filter.dart';
import 'package:albarfin_ai/widgets/category_icon.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  group('DateFormatter', () {
    test('formats long and short dates with Indonesian day and month names',
        () {
      final date = DateTime(2026, 10, 17);

      expect(DateFormatter.formatLong(date), 'Sabtu, 17 Okt 2026');
      expect(DateFormatter.formatShort(date), '17 Okt 2026');
    });

    test('parses yyyy-MM-dd into a local date without shifting the day', () {
      final date = DateFormatter.parseDate('2026-10-17');

      expect(date, DateTime(2026, 10, 17));
      expect(date!.isUtc, isFalse);
      expect(date.year, 2026);
      expect(date.month, 10);
      expect(date.day, 17);
    });

    test('rejects malformed and impossible calendar dates', () {
      expect(DateFormatter.parseDate('2026-1-17'), isNull);
      expect(DateFormatter.parseDate('2026-02-30'), isNull);
    });

    test('formats month and relative day headers in Indonesian', () {
      final today = DateTime.now();
      final localToday = DateTime(today.year, today.month, today.day);

      expect(DateFormatter.formatMonthYear(DateTime(2026, 10, 17)),
          'Oktober 2026');
      expect(DateFormatter.formatDayHeader(localToday), 'Hari Ini');
      expect(
        DateFormatter.formatDayHeader(
          localToday.subtract(const Duration(days: 1)),
        ),
        'Kemarin',
      );
      expect(
        DateFormatter.formatDayHeader(DateTime(2000, 1, 1)),
        'Sabtu, 1 Jan 2000',
      );
    });

    test('calculates exact local month boundaries and ISO dates', () {
      final date = DateTime(2024, 12, 31, 23, 59);

      expect(DateFormatter.startOfMonth(date), DateTime(2024, 12));
      expect(DateFormatter.startOfNextMonth(date), DateTime(2025, 1));
      expect(DateFormatter.toIsoDate(DateTime(2026, 2, 3)), '2026-02-03');
      expect(
        DateFormatter.toIsoDate(
          DateFormatter.startOfNextMonth(DateTime(2024, 1)),
        ),
        '2024-02-01',
      );
    });
  });

  group('RupiahInputFormatter', () {
    const formatter = RupiahInputFormatter();

    test('formats thousands separators and keeps the caret near the digits',
        () {
      final result = formatter.formatEditUpdate(
        const TextEditingValue(),
        const TextEditingValue(
          text: '50000',
          selection: TextSelection.collapsed(offset: 5),
        ),
      );

      expect(result.text, '50.000');
      expect(result.selection, const TextSelection.collapsed(offset: 6));
    });

    test('preserves the caret position when typing before a separator', () {
      final result = formatter.formatEditUpdate(
        const TextEditingValue(),
        const TextEditingValue(
          text: '50000',
          selection: TextSelection.collapsed(offset: 2),
        ),
      );

      expect(result.text, '50.000');
      expect(result.selection, const TextSelection.collapsed(offset: 2));
    });

    test('formats long input without discarding digits', () {
      final result = formatter.formatEditUpdate(
        const TextEditingValue(),
        const TextEditingValue(
          text: '1234567890123',
          selection: TextSelection.collapsed(offset: 13),
        ),
      );

      expect(result.text, '1.234.567.890.123');
      expect(RupiahInputFormatter.parse(result.text), 1234567890123);
    });

    test('parses a formatted rupiah amount as an integer', () {
      expect(RupiahInputFormatter.parse('50.000'), 50000);
      expect(RupiahInputFormatter.parse('0000000000001'), 1);
      expect(RupiahInputFormatter.parse(''), isNull);
      expect(RupiahInputFormatter.parse('50,000'), isNull);
    });
  });

  group('DataErrorMapper', () {
    test('maps row-level security and constraint errors', () {
      expect(
        DataErrorMapper.messageFor(
          const PostgrestException(message: 'permission denied', code: '42501'),
        ),
        'Kamu tidak memiliki izin untuk melakukan ini.',
      );
      expect(
        DataErrorMapper.messageFor(
          const PostgrestException(
            message: 'foreign key violation',
            code: '23503',
          ),
        ),
        'Kategori tidak valid. Muat ulang lalu coba lagi.',
      );
      expect(
        DataErrorMapper.messageFor(
          const PostgrestException(
            message: 'invalid input',
            code: '22P02',
          ),
        ),
        'Data tidak valid. Periksa nominal dan isian lainnya.',
      );
      expect(
        DataErrorMapper.messageFor(
          const PostgrestException(
            message: 'null value',
            code: '23502',
          ),
        ),
        'Data tidak valid. Periksa nominal dan isian lainnya.',
      );
      expect(
        DataErrorMapper.messageFor(
          const PostgrestException(
            message: 'numeric field overflow',
            code: '22003',
          ),
        ),
        'Data tidak valid. Periksa nominal dan isian lainnya.',
      );
      expect(
        DataErrorMapper.messageFor(
          const PostgrestException(
            message: 'new row violates row-level security policy',
          ),
        ),
        'Kamu tidak memiliki izin untuk melakukan ini.',
      );
    });

    test('maps network timeouts to a friendly message', () {
      expect(
        DataErrorMapper.messageFor(TimeoutException('technical detail')),
        'Tidak ada koneksi internet. Periksa jaringanmu dan coba lagi.',
      );
      expect(
        DataErrorMapper.messageFor(const SocketException('offline')),
        'Tidak ada koneksi internet. Periksa jaringanmu dan coba lagi.',
      );
    });

    test('delegates authentication errors to AuthErrorMapper', () {
      expect(
        DataErrorMapper.messageFor(
          const AuthException(
            'Password should be at least 8 characters.',
            code: 'weak_password',
          ),
        ),
        'Password terlalu lemah. Gunakan password yang lebih kuat.',
      );
    });

    test('maps unknown errors to a generic message', () {
      expect(
        DataErrorMapper.messageFor(StateError('technical detail')),
        'Terjadi kesalahan. Silakan coba lagi.',
      );
    });
  });

  group('filterCategoriesByType', () {
    final categories = [
      {'id': 'expense-id', 'name': 'Makan', 'type': 'expense'},
      {'id': 'income-id', 'name': 'Gaji', 'type': 'income'},
      {'id': 'other-id', 'name': 'Hadiah', 'type': 'income'},
    ];

    test('returns only categories matching the selected transaction type', () {
      expect(
        filterCategoriesByType(categories, 'expense').map((row) => row['id']),
        ['expense-id'],
      );
      expect(
        filterCategoriesByType(categories, 'income').map((row) => row['id']),
        ['income-id', 'other-id'],
      );
    });

    test('returns an empty result when the selected type has no categories',
        () {
      expect(filterCategoriesByType(categories, 'transfer'), isEmpty);
    });
  });

  group('CategoryIcon defaults', () {
    test('falls back to category names when explicit icon keys are invalid',
        () {
      expect(
        CategoryIcon.defaultIcon('Makanan & Minuman', 'unknown_icon'),
        Icons.restaurant,
      );
      expect(
        CategoryIcon.defaultIcon('Belanja', 'unknown_icon'),
        Icons.shopping_bag,
      );
      expect(
        CategoryIcon.defaultIcon('Makanan & Minuman'),
        Icons.restaurant,
      );
      expect(
        CategoryIcon.defaultIcon('Makanan & Minuman', ''),
        Icons.restaurant,
      );
    });

    test('uses category colors when explicit icon keys are invalid', () {
      expect(
        CategoryIcon.defaultColor('Makanan & Minuman', 'unknown_icon'),
        const Color(0xFFE18A37),
      );
      expect(
        CategoryIcon.defaultColor('Belanja', 'unknown_icon'),
        const Color(0xFFB34878),
      );
      expect(
        CategoryIcon.defaultColor('Belanja'),
        const Color(0xFFB34878),
      );
    });

    test('keeps valid preset icon and color overrides', () {
      expect(
        CategoryIcon.defaultIcon('Makanan', 'shopping_bag'),
        Icons.shopping_bag_rounded,
      );
      expect(
        CategoryIcon.defaultColor('Makanan', 'shopping_bag'),
        const Color(0xFFB34878),
      );
    });
  });
}
