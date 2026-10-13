// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:albarfin_ai/main.dart';
import 'package:albarfin_ai/screens/add_transaction_screen.dart';
import 'package:albarfin_ai/screens/auth_screen.dart';
import 'package:albarfin_ai/screens/forgot_password_screen.dart';
import 'package:albarfin_ai/screens/splash_screen.dart';

void main() {
  testWidgets('app shell renders its configured home',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const AlbarFinApp(home: Scaffold(body: Text('Test home'))),
    );

    expect(find.text('Test home'), findsOneWidget);
    expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).title, 'BarFin');
  });

  testWidgets('manual transaction form shows its input fields',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: AddTransactionScreen()));

    expect(find.text('Input Transaksi Manual'), findsOneWidget);
    expect(find.text('Nominal'), findsOneWidget);
    expect(find.text('Keterangan / Catatan'), findsOneWidget);
    expect(find.text('Kategori'), findsOneWidget);
    expect(find.text('Tanggal'), findsOneWidget);
    expect(find.text('Simpan'), findsOneWidget);
  });

  testWidgets('auth screen switches from login to registration',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

    expect(find.text('Lupa Password?'), findsOneWidget);
    await tester.tap(find.text('Daftar'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Nama lengkap'), findsOneWidget);
    expect(find.text('Ulangi Password'), findsOneWidget);
    expect(find.text('Buat Akun'), findsOneWidget);
  });

  testWidgets('forgot password screen asks for email',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: ForgotPasswordScreen()));

    expect(find.text('Atur ulang password'), findsOneWidget);
    expect(find.text('Kirim tautan reset'), findsOneWidget);
  });

  testWidgets('splash screen shows session check state',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));

    expect(find.text('BarFin'), findsOneWidget);
    expect(find.text('Memeriksa sesi'), findsOneWidget);
  });
}
