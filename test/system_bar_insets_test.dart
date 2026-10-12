import 'package:cocktail_fridge/shared/utils/system_bar_insets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// [child]를 주어진 [viewPadding] / [viewInsets] 환경에서 렌더링한다.
Future<void> pumpWithInsets(
  WidgetTester tester, {
  required EdgeInsets viewPadding,
  EdgeInsets viewInsets = EdgeInsets.zero,
  required Widget child,
}) {
  return tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(viewPadding: viewPadding, viewInsets: viewInsets),
      child: Directionality(textDirection: TextDirection.ltr, child: child),
    ),
  );
}

void main() {
  group('systemBottomInset', () {
    testWidgets('시스템 바가 없으면 0', (tester) async {
      late double inset;
      await pumpWithInsets(
        tester,
        viewPadding: EdgeInsets.zero,
        child: Builder(
          builder: (context) {
            inset = systemBottomInset(context);
            return const SizedBox();
          },
        ),
      );
      expect(inset, 0);
    });

    testWidgets('3버튼 내비게이션 바 높이를 그대로 반환', (tester) async {
      late double inset;
      await pumpWithInsets(
        tester,
        viewPadding: const EdgeInsets.only(bottom: 48),
        child: Builder(
          builder: (context) {
            inset = systemBottomInset(context);
            return const SizedBox();
          },
        ),
      );
      expect(inset, 48);
    });

    testWidgets('키보드가 올라와도 시스템 바 높이는 유지된다', (tester) async {
      // viewInsets(키보드)가 커져도 viewPadding 기반이라 값이 흔들리지 않는다.
      late double inset;
      await pumpWithInsets(
        tester,
        viewPadding: const EdgeInsets.only(bottom: 24),
        viewInsets: const EdgeInsets.only(bottom: 300),
        child: Builder(
          builder: (context) {
            inset = systemBottomInset(context);
            return const SizedBox();
          },
        ),
      );
      expect(inset, 24);
    });
  });

  group('bottomSafePadding', () {
    testWidgets('시스템 바가 없으면 기본 여백 그대로', (tester) async {
      late EdgeInsets padding;
      await pumpWithInsets(
        tester,
        viewPadding: EdgeInsets.zero,
        child: Builder(
          builder: (context) {
            padding = bottomSafePadding(
              context,
              base: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            );
            return const SizedBox();
          },
        ),
      );
      expect(padding, const EdgeInsets.fromLTRB(20, 8, 20, 24));
    });

    testWidgets('시스템 바가 있으면 하단만 그만큼 늘어난다', (tester) async {
      late EdgeInsets padding;
      await pumpWithInsets(
        tester,
        viewPadding: const EdgeInsets.only(bottom: 48),
        child: Builder(
          builder: (context) {
            padding = bottomSafePadding(
              context,
              base: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            );
            return const SizedBox();
          },
        ),
      );
      // 좌우·상단은 그대로, 하단만 24 + 48.
      expect(padding, const EdgeInsets.fromLTRB(20, 8, 20, 72));
    });
  });
}
