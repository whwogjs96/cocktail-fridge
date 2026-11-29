import 'dart:async';

import 'package:cocktail_fridge/app/app_bootstrap.dart';
import 'package:cocktail_fridge/core/database/app_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late AppDatabase appDatabase;
  late Database database;

  setUpAll(() async {
    sqfliteFfiInit();
    appDatabase = AppDatabase(
      factoryOverride: databaseFactoryFfi,
      pathOverride: inMemoryDatabasePath,
    );
    database = await appDatabase.database;
  });

  tearDownAll(() => appDatabase.close());

  testWidgets('초기화 중에는 준비 화면을 보여준다', (tester) async {
    final pending = Completer<Database>();

    await tester.pumpWidget(
      AppBootstrap(
        initialize: () => pending.future,
        readyBuilder: (_) => const SizedBox.shrink(),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Getting Suljanggo ready'), findsOneWidget);
  });

  testWidgets('초기화 실패 시 오류 원문 없이 재시도를 제공한다', (tester) async {
    var attempts = 0;

    await tester.pumpWidget(
      AppBootstrap(
        initialize: () async {
          attempts += 1;
          if (attempts == 1) {
            throw StateError('database path and sensitive details');
          }
          return database;
        },
        readyBuilder: (_) => const MaterialApp(home: Text('ready')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text("Couldn't start the app"), findsOneWidget);
    expect(find.text('database path and sensitive details'), findsNothing);
    expect(find.text('Try again'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(attempts, 2);
    expect(find.text('ready'), findsOneWidget);
  });
}
