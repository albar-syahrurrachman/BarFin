class SupportContact {
  const SupportContact._();

  static const phoneNumber = '6281990608817';
  static const messageBody = 'Tim Customer Service BarFin.\n\n'
      'Saya pengguna aplikasi BarFin dan memerlukan bantuan terkait penggunaan aplikasi. '
      'Mohon informasi dan arahannya.\n\n'
      'Terima kasih.';

  static String messageFor(DateTime dateTime) {
    final greeting = switch (dateTime.hour) {
      >= 4 && < 11 => 'pagi',
      >= 11 && < 15 => 'siang',
      >= 15 && < 18 => 'sore',
      _ => 'malam',
    };

    return 'Selamat $greeting, $messageBody';
  }
}
