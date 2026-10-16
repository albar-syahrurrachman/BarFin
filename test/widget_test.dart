// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:albarfin_ai/main.dart';
import 'package:albarfin_ai/screens/add_transaction_screen.dart';
import 'package:albarfin_ai/screens/auth_screen.dart';
import 'package:albarfin_ai/helpers/auth_error_mapper.dart';
import 'package:albarfin_ai/screens/auth_gate.dart';
import 'package:albarfin_ai/screens/forgot_password_screen.dart';
import 'package:albarfin_ai/screens/reset_password_screen.dart';
import 'package:albarfin_ai/screens/splash_screen.dart';

void main() {
  test('auth error mapper distinguishes same and weak passwords', () {
    expect(
      AuthErrorMapper.messageFor(
        const AuthException(
          'New password should be different from the old password.',
          code: 'same_password',
        ),
      ),
      'Password baru harus berbeda dari password lama.',
    );
    expect(
      AuthErrorMapper.messageFor(
        const AuthException(
          'Password should be at least 8 characters.',
          code: 'weak_password',
        ),
      ),
      'Password terlalu lemah. Gunakan password yang lebih kuat.',
    );
  });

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

  testWidgets('password recovery closes pushed routes above AuthGate',
      (WidgetTester tester) async {
    final authStateController = StreamController<AuthState>();
    final navigatorKey = GlobalKey<NavigatorState>();
    addTearDown(authStateController.close);

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        home: AuthGate(
          authStateChanges: authStateController.stream,
          getCurrentSession: () => null,
        ),
      ),
    );
    await tester.pump();

    unawaited(
      navigatorKey.currentState!.push<void>(
        MaterialPageRoute<void>(
          builder: (_) => const ForgotPasswordScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Atur ulang password'), findsOneWidget);

    authStateController.add(
      const AuthState(
        AuthChangeEvent.passwordRecovery,
        null,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(navigatorKey.currentState!.canPop(), isFalse);
    expect(find.byType(ForgotPasswordScreen), findsNothing);
    expect(find.byType(ResetPasswordScreen), findsOneWidget);
  });

  testWidgets('forgot password form validates email and guards loading',
      (WidgetTester tester) async {
    final request = Completer<void>();
    var requestCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: ForgotPasswordScreen(
          sendResetEmail: (_) {
            requestCount++;
            return request.future;
          },
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'not-an-email');
    await tester.ensureVisible(find.text('Kirim tautan reset'));
    await tester.tap(find.text('Kirim tautan reset'));
    await tester.pump();
    expect(find.text('Format email belum valid'), findsOneWidget);
    expect(requestCount, 0);

    await tester.enterText(find.byType(TextFormField), 'USER@example.com');
    await tester.tap(find.text('Kirim tautan reset'));
    await tester.pump();
    expect(find.text('Mengirim...'), findsOneWidget);
    expect(requestCount, 1);

    final loadingButton = find.ancestor(
      of: find.text('Mengirim...'),
      matching: find.byType(InkWell),
    );
    expect(tester.widget<InkWell>(loadingButton).onTap, isNull);

    request.complete();
    await tester.pump();
    expect(find.text('Periksa emailmu'), findsOneWidget);
    expect(
        find.text(
            'Jika user@example.com terdaftar, tautan reset akan segera dikirim.'),
        findsOneWidget);

    await tester.tap(find.text('Kirim ulang email (01:00)'));
    await tester.pump();
    expect(requestCount, 1);
    expect(
      find.text('Tunggu beberapa saat sebelum mengirim ulang.'),
      findsOneWidget,
    );
  });

  testWidgets('reset password validates and disables submit while loading',
      (WidgetTester tester) async {
    final updateRequest = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        home: ResetPasswordScreen(
          onResetCompleted: () {},
          updatePassword: (_) => updateRequest.future,
        ),
      ),
    );

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'weakpass');
    await tester.enterText(fields.at(1), 'weakpass');
    await tester.ensureVisible(find.text('Simpan password baru').last);
    await tester.tap(find.text('Simpan password baru').last);
    await tester.pump();
    expect(
      find.text('Password minimal 8 karakter dan mengandung huruf dan angka.'),
      findsOneWidget,
    );

    await tester.enterText(fields.at(0), 'Strong123');
    await tester.enterText(fields.at(1), 'Strong124');
    await tester.tap(find.text('Simpan password baru').last);
    await tester.pump();
    expect(find.text('Ulangi password baru belum sama.'), findsOneWidget);

    await tester.enterText(fields.at(0), 'Strong123');
    await tester.enterText(fields.at(1), 'Strong123');
    await tester.tap(find.text('Simpan password baru').last);
    await tester.pump();
    expect(find.text('Menyimpan...'), findsOneWidget);

    final loadingButton = find.ancestor(
      of: find.text('Menyimpan...'),
      matching: find.byType(InkWell),
    );
    expect(tester.widget<InkWell>(loadingButton).onTap, isNull);

    updateRequest.completeError(Exception('test'));
    await tester.pump();
    expect(find.text('Terjadi kesalahan. Silakan coba lagi.'), findsOneWidget);
  });

  testWidgets('splash screen shows session check state',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));

    expect(find.text('BarFin'), findsOneWidget);
    expect(find.text('Memeriksa sesi'), findsOneWidget);
  });
}
