import 'dart:io';
import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

class ExcelService {
  static Future<String> exportToExcel(List<Map<String, dynamic>> data) async {
    final excel = Excel.createExcel();
    final Sheet sheet = excel['Laporan Transaksi'];
    excel.delete('Sheet1');

    final CellStyle headerStyle = CellStyle(
      bold: true,
      horizontalAlign: HorizontalAlign.Center,
    );

    final headers = ['Tanggal', 'Jenis', 'Kategori', 'Nominal (Rp)', 'Catatan'];
    sheet.appendRow(headers.map((h) => TextCellValue(h)).toList());

    for (int i = 0; i < headers.length; i++) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0)).cellStyle = headerStyle;
    }

    final currencyFormat = NumberFormat.currency(locale: 'id', symbol: '', decimalDigits: 0);

    for (var tx in data) {
      sheet.appendRow([
        TextCellValue(tx['transaction_date'] ?? ''),
        TextCellValue(tx['type'] == 'expense' ? 'Pengeluaran' : 'Pemasukan'),
        TextCellValue(tx['categories']?['name'] ?? 'Lainnya'),
        TextCellValue(currencyFormat.format(tx['amount'] ?? 0)),
        TextCellValue(tx['note'] ?? ''),
      ]);
    }

    final bytes = excel.save();
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/BarFin_Export_${DateTime.now().millisecondsSinceEpoch}.xlsx');
    await file.writeAsBytes(bytes!);

    return file.path;
  }
}