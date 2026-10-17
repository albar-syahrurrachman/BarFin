import 'package:flutter/services.dart';

class RupiahInputFormatter extends TextInputFormatter {
  const RupiahInputFormatter();

  static const maxDigits = 12;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final formatted = _formatDigits(digits);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection(
        baseOffset: _formattedOffset(
          newValue.text,
          digits,
          newValue.selection.baseOffset,
        ),
        extentOffset: _formattedOffset(
          newValue.text,
          digits,
          newValue.selection.extentOffset,
        ),
        affinity: newValue.selection.affinity,
        isDirectional: newValue.selection.isDirectional,
      ),
      composing: TextRange.empty,
    );
  }

  static int? parse(String? value) {
    if (value == null) return null;
    final digits = value.replaceAll('.', '');
    if (digits.isEmpty || !RegExp(r'^\d+$').hasMatch(digits)) return null;
    return int.tryParse(digits);
  }

  static String _formatDigits(String digits) {
    final result = StringBuffer();
    for (var index = 0; index < digits.length; index++) {
      if (index > 0 && (digits.length - index) % 3 == 0) {
        result.write('.');
      }
      result.write(digits[index]);
    }
    return result.toString();
  }

  static int _formattedOffset(String source, String digits, int offset) {
    if (offset < 0) return 0;
    final boundedOffset = offset > source.length ? source.length : offset;
    final digitsBeforeCursor =
        source.substring(0, boundedOffset).replaceAll(RegExp(r'\D'), '').length;
    final cursorDigits =
        digitsBeforeCursor > digits.length ? digits.length : digitsBeforeCursor;
    var formattedOffset = cursorDigits;
    for (var index = 0; index < cursorDigits; index++) {
      if ((digits.length - index) % 3 == 0 && index > 0) {
        formattedOffset++;
      }
    }
    return formattedOffset;
  }
}
