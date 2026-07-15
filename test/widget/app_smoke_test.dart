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
    expect(find.text('写下回应…'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
    await repository.close();
  });

  testWidgets('continues writing with the complete message path', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    final repository = DriftLetterRepository(database);
    final threadId = await repository.write(subject: '方向', body: 'A：最初的想法');
    final root =
        (await repository.watchThread(threadId).first)!.messages.single;
    final secondId = await repository.reply(
      threadId: threadId,
      parentMessageId: root.id,
      body: 'B：后来补充的判断',
    );
    final thirdId = await repository.reply(
      threadId: threadId,
      parentMessageId: secondId,
      body: 'C：现在的结论',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: ThreadScreen(repository: repository, threadId: threadId),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('A：最初的想法'), findsWidgets);
    expect(find.text('B：后来补充的判断'), findsWidgets);
    expect(find.text('C：现在的结论'), findsOneWidget);
    expect(find.textContaining('上文'), findsNothing);
    expect(find.textContaining('接着'), findsNothing);

    await tester.tap(find.text('B：后来补充的判断').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('脉络'), findsNothing);
    expect(find.byTooltip('收起上下文'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'D：沿着这条脉络继续');
    await tester.pump();
    await tester.tap(find.text('存下'));
    await tester.pumpAndSettle();

    expect(find.text('继续写'), findsNothing);
    expect(find.byType(TextField), findsOneWidget);
    final thread = await repository.watchThread(threadId).first;
    expect(thread!.messages.last.parentMessageId, thirdId);

    await tester.tap(find.byTooltip('查看上下文'));
    await tester.pumpAndSettle();
    expect(find.text('D：沿着这条脉络继续'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '下一段草稿');
    expect(find.text('下一段草稿'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
    await repository.close();
  });

  testWidgets('deletes one message without deleting its reply and can undo', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    final repository = DriftLetterRepository(database);
    final threadId = await repository.write(subject: '删除', body: 'A：起点');
    final root =
        (await repository.watchThread(threadId).first)!.messages.single;
    final secondId = await repository.reply(
      threadId: threadId,
      parentMessageId: root.id,
      body: 'B：中间判断',
    );
    await repository.reply(
      threadId: threadId,
      parentMessageId: secondId,
      body: 'C：保留的回应',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: ThreadScreen(repository: repository, threadId: threadId),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(Dismissible).at(1), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('B：中间判断'), findsNothing);
    expect(find.text('C：保留的回应'), findsOneWidget);
    expect(find.text('回复对象已删除'), findsOneWidget);
    expect(find.text('已移到最近删除'), findsOneWidget);

    await tester.tap(find.text('撤销'));
    await tester.pumpAndSettle();

    expect(find.text('B：中间判断'), findsWidgets);
    expect(find.text('回复对象已删除'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
    await repository.close();
  });
}
