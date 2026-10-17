import 'dart:io';

import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../helpers/date_formatter.dart';

class ExcelService {
  static Future<String> exportToExcel(
    List<Map<String, dynamic>> data,
    DateTime month,
  ) async {
    final excel = Excel.createExcel();
    final sheet = excel['Laporan Transaksi'];
    excel.delete('Sheet1');

    final headerStyle = CellStyle(
      bold: true,
      horizontalAlign: HorizontalAlign.Center,
      backgroundColorHex: ExcelColor.fromHexString('#3B82F6'),
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
    );
    final headers = ['Tanggal', 'Jenis', 'Kategori', 'Nominal (Rp)', 'Catatan'];
    sheet.appendRow(headers.map(TextCellValue.new).toList());
    for (var column = 0; column < headers.length; column++) {
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: column, rowIndex: 0))
          .cellStyle = headerStyle;
    }

    var totalIncome = 0;
    var totalExpenses = 0;
    for (final transaction in data) {
      final amount = _amountOf(transaction['amount']);
      if (transaction['type'] == 'income') {
        totalIncome += amount;
      } else if (transaction['type'] == 'expense') {
        totalExpenses += amount;
      }
      final rawDate = transaction['transaction_date']?.toString() ?? '';
      final date = DateFormatter.parseDate(rawDate);
      sheet.appendRow([
        TextCellValue(date == null ? rawDate : DateFormatter.formatShort(date)),
        TextCellValue(
          transaction['type'] == 'expense' ? 'Pengeluaran' : 'Pemasukan',
        ),
        TextCellValue(
            transaction['categories']?['name']?.toString() ?? 'Lainnya'),
        IntCellValue(amount),
        TextCellValue(transaction['note']?.toString() ?? ''),
      ]);
    }

    sheet.appendRow([
      TextCellValue('Total Pemasukan'),
      TextCellValue(''),
      TextCellValue(''),
      IntCellValue(totalIncome),
      TextCellValue(''),
    ]);
    sheet.appendRow([
      TextCellValue('Total Pengeluaran'),
      TextCellValue(''),
      TextCellValue(''),
      IntCellValue(totalExpenses),
      TextCellValue(''),
    ]);
    sheet.appendRow([
      TextCellValue('Selisih'),
      TextCellValue(''),
      TextCellValue(''),
      IntCellValue(totalIncome - totalExpenses),
      TextCellValue(''),
    ]);

    final bytes = excel.save();
    if (bytes == null) {
      throw StateError('Excel file could not be generated.');
    }
    final directory = await getApplicationDocumentsDirectory();
    final monthName = DateFormatter.formatMonthYear(month).replaceAll(' ', '_');
    final file = File('${directory.path}/BarFin_$monthName.xlsx');
    await file.writeAsBytes(bytes);
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Laporan Keuangan BarFin ${DateFormatter.formatMonthYear(month)}',
    );
    return file.path;
  }

  static int _amountOf(dynamic value) {
    if (value is int) return value;
    if (value is num && value.isFinite) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}
