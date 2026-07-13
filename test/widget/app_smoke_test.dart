import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tomyself/app.dart';
import 'package:tomyself/data/local/app_database.dart';
import 'package:tomyself/data/local/drift_letter_repository.dart';
import 'package:tomyself/presentation/thread/thread_screen.dart';

void main() {
  testWidgets('writes a first letter and opens its thread', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    final repository = DriftLetterRepository(database);

    await tester.pumpWidget(ToMyselfApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('还没有信'), findsOneWidget);
    await tester.tap(find.text('写下第一封'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.at(0), '给未来的我');
    await tester.enterText(fields.at(1), '记住今天为什么开始。');
    await tester.pump();
    await tester.tap(find.byTooltip('发送'));
    await tester.pumpAndSettle();

    expect(find.text('给未来的我'), findsOneWidget);
    expect(find.text('记住今天为什么开始。'), findsOneWidget);
    expect(find.byType(ThreadScreen), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });
}
