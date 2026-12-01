import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laporwarga/app.dart';
import 'package:laporwarga/state/app_scope.dart';

void main() {
  testWidgets('splash lalu halaman login', (tester) async {
    await tester.pumpWidget(LaporWargaApp(deps: AppDependencies()));
    // Data awal dimuat setelah login, jadi tidak ada timer lain yang tertunda.
    // pumpAndSettle tidak dipakai karena latar terus bergerak.
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    await tester.pumpWidget(const SizedBox());
  });
}
