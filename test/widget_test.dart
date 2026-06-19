import 'package:cocktail_fridge/app/suljanggo_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders main tabs', (WidgetTester tester) async {
    await tester.pumpWidget(const SuljanggoApp());

    expect(find.text('술장고'), findsOneWidget);
    expect(find.text('레시피'), findsOneWidget);
    expect(find.text('좋아요'), findsOneWidget);
    expect(find.text('내 술장'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite_border).last);
    await tester.pump();

    expect(find.text('찜해둔 레시피'), findsOneWidget);
  });
}
