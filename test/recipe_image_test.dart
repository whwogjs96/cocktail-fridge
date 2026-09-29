import 'package:cocktail_fridge/features/recipes/widgets/recipe_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('thumbnail decode width accounts for device pixel ratio', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: RecipeImage(
          assetPath: 'assets/images/recipes/gin_tonic.jpg',
          decodeWidth: 88,
        ),
      ),
    );

    final image = tester.widget<Image>(find.byType(Image));
    final provider = image.image as ResizeImage;
    expect(provider.width, 264);
  });

  testWidgets('full-resolution image does not set a decode width', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RecipeImage(assetPath: 'assets/images/recipes/gin_tonic.jpg'),
      ),
    );

    final image = tester.widget<Image>(find.byType(Image));
    expect(image.image, isNot(isA<ResizeImage>()));
  });
}
