import 'package:flutter/widgets.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers/card_builder.dart';
import 'test_helpers/gestures.dart';
import 'test_helpers/pump_app.dart';

void main() {
  testWidgets('非循环且卡片用尽时渲染 emptyBuilder', (WidgetTester tester) async {
    final swiperKey = GlobalKey();

    await tester.pumpApp(
      CardSwiper(
        key: swiperKey,
        cardsCount: 2,
        numberOfCardsDisplayed: 1,
        isLoop: false,
        cardBuilder: genericBuilder,
        emptyBuilder: (context) => Container(key: const Key('empty')),
      ),
    );

    await tester.dragRight(swiperKey);
    await tester.pumpAndSettle();

    await tester.dragRight(swiperKey);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('empty')), findsOneWidget);
  });
}

