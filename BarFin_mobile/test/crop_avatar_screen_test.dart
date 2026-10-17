import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

import 'package:albarfin_ai/screens/crop_avatar_screen.dart';

void main() {
  testWidgets('crop editor displays controls and supports rotation',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CropAvatarScreen(imageFile: XFile('assets/images/app_icon.png')),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();

    expect(find.text('Potong Foto Profil'), findsOneWidget);
    expect(find.text('Skala'), findsOneWidget);
    expect(find.text('Putar'), findsOneWidget);
    expect(find.text('Potong & Simpan'), findsOneWidget);

    await tester.tap(find.text('Putar'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
