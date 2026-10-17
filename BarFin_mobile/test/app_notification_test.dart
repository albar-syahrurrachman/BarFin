import 'package:albarfin_ai/helpers/app_notification.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<BuildContext> mountNotificationHost(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: AppNotification.navigatorKey,
        home: const Scaffold(
          body: SizedBox(key: Key('notification-host')),
        ),
      ),
    );
    return tester.element(find.byKey(const Key('notification-host')));
  }

  testWidgets('automatically dismisses and disposes its timer', (tester) async {
    final context = await mountNotificationHost(tester);

    AppNotification.showSuccess(
      context,
      'Saved',
      duration: const Duration(milliseconds: 100),
    );
    await tester.pump();
    expect(find.text('Saved'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('action runs and dismisses the banner', (tester) async {
    final context = await mountNotificationHost(tester);
    var actionInvoked = false;

    AppNotification.showAction(
      context,
      message: 'Transaction deleted',
      actionLabel: 'Undo',
      onAction: () => actionInvoked = true,
      duration: const Duration(seconds: 10),
    );
    await tester.pump();
    await tester.tap(find.text('Undo'));
    await tester.pump();
    expect(actionInvoked, isTrue);

    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();
    expect(find.text('Transaction deleted'), findsNothing);
  });

  testWidgets('swiping upward dismisses the banner', (tester) async {
    final context = await mountNotificationHost(tester);

    AppNotification.showInfo(
      context,
      'Swipe me',
      duration: const Duration(seconds: 10),
    );
    await tester.pump();
    await tester.drag(find.text('Swipe me'), const Offset(0, -80));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();

    expect(find.text('Swipe me'), findsNothing);
  });
}
