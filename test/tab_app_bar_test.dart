import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 하단 탭 세 화면의 상단 앱바 동작.
///
/// floating 이면 스크롤을 조금만 되올려도 앱바가 튀어나온다. 세 화면 모두
/// 고정(pinned)이어야 한다.
void main() {
  test('탭 세 화면의 앱바가 floating으로 되돌아가지 않는다', () {
    // floating이면 스크롤을 조금만 되올려도 앱바가 튀어나온다.
    const paths = [
      'lib/features/recipes/screens/recipes_screen.dart',
      'lib/features/favorites/screens/favorites_screen.dart',
      'lib/features/my_bar/screens/my_bar_screen.dart',
    ];

    for (final path in paths) {
      final source = File(path).readAsStringSync();
      expect(
        source,
        contains('pinned: true'),
        reason: '$path 의 앱바가 고정되어 있지 않음',
      );
      expect(
        source,
        isNot(contains('floating: true')),
        reason: '$path 의 앱바가 floating으로 돌아감',
      );
    }
  });

  testWidgets('pinned 앱바는 항목 순서가 바뀌어도 스크롤 위치를 유지한다', (tester) async {
    // 정렬 전환은 항목 수를 바꾸지 않으므로 목록 높이도 그대로여야 한다.
    var reversed = false;
    late StateSetter setOuter;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            setOuter = setState;
            final items = List.generate(30, (i) => 'item$i');
            final visible = reversed ? items.reversed.toList() : items;
            return Scaffold(
              body: CustomScrollView(
                slivers: [
                  const SliverAppBar(pinned: true, title: Text('레시피')),
                  SliverList.separated(
                    itemCount: visible.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) =>
                        SizedBox(height: 100, child: Text(visible[i])),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    position.jumpTo(1200);
    await tester.pumpAndSettle();
    final offsetBefore = position.pixels;
    final extentBefore = position.maxScrollExtent;

    setOuter(() => reversed = true);
    await tester.pumpAndSettle();

    expect(position.pixels, offsetBefore, reason: '정렬만 바뀌었는데 스크롤이 튐');
    expect(position.maxScrollExtent, extentBefore, reason: '목록 높이가 변함');
  });

  testWidgets('pinned 앱바는 아래로 스크롤해도 계속 보인다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              const SliverAppBar(pinned: true, title: Text('레시피')),
              SliverList.list(
                children: List.generate(
                  30,
                  (i) => SizedBox(height: 100, child: Text('item$i')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    position.jumpTo(1500);
    await tester.pumpAndSettle();

    expect(find.text('레시피'), findsOneWidget);
  });
}
