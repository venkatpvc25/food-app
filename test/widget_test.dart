import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:food_order_app/features/auth/screens.dart';

void main() {
  testWidgets('splash screen renders loading label', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: SplashScreen(),
      ),
    );

    expect(find.text('Preparing your table...'), findsOneWidget);
  });
}
