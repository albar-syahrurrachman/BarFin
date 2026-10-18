import 'dart:io';

import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../helpers/date_formatter.dart';

class ExcelService {
  static Future<String> exportToExcel(
    List<Map<String, dynamic>> data,
    DateTime month, {
    String? customPeriodTitle,
  }) async {
    final excel = Excel.createExcel();
    final sheet = excel['Laporan Transaksi'];
    excel.delete('Sheet1');

    final headerStyle = CellStyle(
      bold: true,
      horizontalAlign: HorizontalAlign.Center,
      backgroundColorHex: ExcelColor.fromHexString('#3B82F6'),
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
    );
    final headers = [
      'Tanggal',
      'Jenis',
      'Kategori',
      'Nominal (Rp)',
      'Catatan',
      'Bukti Struk',
    ];
    final maxCharacters = headers.map((header) => header.length).toList();

    void includeRow(List<String> values) {
      for (var column = 0; column < values.length; column++) {
        if (values[column].length > maxCharacters[column]) {
          maxCharacters[column] = values[column].length;
        }
      }
    }

    sheet.appendRow(headers.map(TextCellValue.new).toList());
    includeRow(headers);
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
      final dateText = date == null ? rawDate : DateFormatter.formatShort(date);
      final typeText =
          transaction['type'] == 'expense' ? 'Pengeluaran' : 'Pemasukan';
      final categoryName =
          transaction['categories']?['name']?.toString() ?? 'Lainnya';
      final note = transaction['note']?.toString() ?? '';
      final receiptUrl = transaction['receipt_url']?.toString() ?? '';
      final receiptStatus = receiptUrl.isNotEmpty ? 'Ada (Tersimpan)' : '-';
      includeRow([dateText, typeText, categoryName, amount.toString(), note, receiptStatus]);
      sheet.appendRow([
        TextCellValue(dateText),
        TextCellValue(typeText),
        TextCellValue(categoryName),
        IntCellValue(amount),
        TextCellValue(note),
        TextCellValue(receiptStatus),
      ]);
    }

    includeRow(['Total Pemasukan', '', '', totalIncome.toString(), '', '']);
    sheet.appendRow([
      TextCellValue('Total Pemasukan'),
      TextCellValue(''),
      TextCellValue(''),
      IntCellValue(totalIncome),
      TextCellValue(''),
      TextCellValue(''),
    ]);
    includeRow(['Total Pengeluaran', '', '', totalExpenses.toString(), '', '']);
    sheet.appendRow([
      TextCellValue('Total Pengeluaran'),
      TextCellValue(''),
      TextCellValue(''),
      IntCellValue(totalExpenses),
      TextCellValue(''),
      TextCellValue(''),
    ]);
    includeRow([
      'Selisih',
      '',
      '',
      (totalIncome - totalExpenses).toString(),
      '',
      '',
    ]);
    sheet.appendRow([
      TextCellValue('Selisih'),
      TextCellValue(''),
      TextCellValue(''),
      IntCellValue(totalIncome - totalExpenses),
      TextCellValue(''),
      TextCellValue(''),
    ]);

    const minWidths = [18.0, 14.0, 16.0, 16.0, 20.0, 16.0];
    for (var column = 0; column < minWidths.length; column++) {
      sheet.setColumnWidth(
        column,
        (maxCharacters[column] + 4.0).clamp(minWidths[column], double.infinity),
      );
    }

    final bytes = excel.save();
    if (bytes == null) {
      throw StateError('Excel file could not be generated.');
    }
    final directory = await getApplicationDocumentsDirectory();
    final String periodLabel;
    final String filePeriodSuffix;
    if (customPeriodTitle != null && customPeriodTitle.isNotEmpty) {
      periodLabel = customPeriodTitle;
      filePeriodSuffix = customPeriodTitle.replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '_');
    } else {
      periodLabel = DateFormatter.formatMonthYear(month);
      filePeriodSuffix = periodLabel.replaceAll(' ', '_');
    }
    final file = File('${directory.path}/BarFin_$filePeriodSuffix.xlsx');
    await file.writeAsBytes(bytes);
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Laporan Keuangan BarFin $periodLabel',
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
