class PasswordValidator {
  const PasswordValidator._();

  static String? validate(String? value) {
    if (value == null || value.isEmpty) return 'Masukkan password';
    if (value.length < 8 ||
        !RegExp(r'[A-Za-z]').hasMatch(value) ||
        !RegExp(r'\d').hasMatch(value)) {
      return 'Password minimal 8 karakter dan mengandung huruf dan angka.';
    }
    return null;
  }
}
